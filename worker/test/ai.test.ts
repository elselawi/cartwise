import { afterEach, describe, expect, it, vi } from 'vitest';
import { env } from 'cloudflare:test';
import type { Env } from '../src/env';
import {
  chat,
  decisions,
  providerSchema,
  type CallCtx,
} from '../src/ai/openrouter';
import { DEFAULT_AI_CONFIG } from '../src/ai/config';
import { CreditsError, KeyError } from '../src/ai/errors';
import { decideItem } from '../src/ai/jev';
import { aliasLookup } from '../src/ai/pipeline/catalog';
import { AutocompleteOut, EnrichOut } from '../src/ai/schemas';
import { z } from 'zod';

const bindings = env as unknown as Env;
const ctx: CallCtx = { houseId: 'house-test', feature: 'enrich', apiKey: 'sk-or-v1-test' };

afterEach(() => vi.unstubAllGlobals());

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json' },
  });
}

function stubFetch(handler: (url: string, init?: RequestInit) => Promise<Response> | Response) {
  vi.stubGlobal('fetch', vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
    return handler(url, init);
  }));
}

describe('catalog lookup', () => {
  it('matches a plural product after stripping its quantity prefix', async () => {
    const snapshot = await aliasLookup(bindings, '2 kg tomatoes', 'en');
    expect(snapshot?.nameEn).toBe('tomato');
    expect(snapshot?.aisleId).toBe('produce');
  });
});

describe('provider schema', () => {
  it('strips unsupported keywords and makes every property required', () => {
    const schema = providerSchema(EnrichOut);
    const text = JSON.stringify(schema);
    expect(text).not.toContain('maxItems');
    expect(text).not.toContain('minimum');
    expect(schema.additionalProperties).toBe(false);
    expect((schema.required as string[]).sort()).toEqual(['items']);
    const item = (schema.properties as Record<string, any>).items;
    expect(item.type).toBe('array');
    expect(item.maxItems).toBeUndefined();
  });

  it('expresses nullable fields as anyOf with null', () => {
    const schema = providerSchema(z.object({ a: z.string().nullable() }));
    const a = (schema.properties as Record<string, any>).a;
    expect(a.anyOf).toEqual([{ type: 'string' }, { type: 'null' }]);
  });
});

describe('chat', () => {
  it('validates structured output and records usage', async () => {
    stubFetch(async () =>
      jsonResponse({
        model: 'deepseek/deepseek-v4.1-flash-20261017',
        choices: [{ message: { content: JSON.stringify({ suggestions: [] }) } }],
        usage: { prompt_tokens: 100, completion_tokens: 20, cost: 0.0005 },
      }),
    );
    const { data, usage } = await chat(
      bindings,
      { ...ctx, feature: 'autocomplete' },
      {
        system: 'test',
        user: { prefix: 'mi' },
        schema: AutocompleteOut,
        schemaName: 'autocomplete',
        maxTokens: 200,
        retries: 0,
      },
      DEFAULT_AI_CONFIG,
    );
    expect(data.suggestions).toEqual([]);
    expect(usage.costUsd).toBe(0.0005);
    const row = await bindings.DB.prepare(
      'SELECT cost_usd_micros, ok FROM ai_usage WHERE house_id=? ORDER BY created_at DESC LIMIT 1',
    ).bind('house-test').first<{ cost_usd_micros: number; ok: number }>();
    expect(row?.cost_usd_micros).toBe(500);
    expect(row?.ok).toBe(1);
    const spend = await bindings.DB.prepare(
      'SELECT usd_micros FROM house_spend WHERE house_id=?',
    ).bind('house-test').first<{ usd_micros: number }>();
    expect(spend?.usd_micros).toBe(500);
  });

  it('repairs one invalid response', async () => {
    let calls = 0;
    stubFetch(async () => {
      calls++;
      const content = calls === 1 ? 'not json' : JSON.stringify({ suggestions: [] });
      return jsonResponse({
        model: 'deepseek/deepseek-v4.1-flash-20261017',
        choices: [{ message: { content } }],
        usage: { prompt_tokens: 10, completion_tokens: 5, cost: 0.0001 },
      });
    });
    const { data } = await chat(
      bindings,
      { ...ctx, feature: 'autocomplete' },
      {
        system: 'test',
        user: { prefix: 'mi' },
        schema: AutocompleteOut,
        schemaName: 'autocomplete',
        maxTokens: 200,
        retries: 0,
      },
      DEFAULT_AI_CONFIG,
    );
    expect(data.suggestions).toEqual([]);
    expect(calls).toBe(2);
  });

  it('maps 401 to KeyError and 402 to CreditsError', async () => {
    stubFetch(async () => jsonResponse({ error: { message: 'nope' } }, 401));
    await expect(
      chat(bindings, ctx, {
        system: 't',
        user: {},
        schema: AutocompleteOut,
        schemaName: 'x',
        maxTokens: 10,
        retries: 0,
      }, DEFAULT_AI_CONFIG),
    ).rejects.toBeInstanceOf(KeyError);
    stubFetch(async () => jsonResponse({ error: { message: 'credit' } }, 402));
    await expect(
      chat(bindings, ctx, {
        system: 't',
        user: {},
        schema: AutocompleteOut,
        schemaName: 'x',
        maxTokens: 10,
        retries: 0,
      }, DEFAULT_AI_CONFIG),
    ).rejects.toBeInstanceOf(CreditsError);
  });
});

describe('Jev adapter', () => {
  it('falls back to the documented alternate endpoint', async () => {
    const urls: string[] = [];
    stubFetch(async (url) => {
      urls.push(url);
      if (url.includes('/api/alpha/decisions')) return new Response('gone', { status: 404 });
      return jsonResponse({
        model: 'typesafe/jev-1.14',
        answers: {
          importance: { type: 'score', score: 1.8 },
          aisle: {
            type: 'choice',
            choice: 'produce',
            probabilities: { produce: 0.93 },
            confidence: 0.93,
          },
        },
        usage: { input_tokens: 900, output_tokens: 0, cost: 0.000038 },
      });
    });
    const { answers, usage } = await decisions(
      bindings,
      { ...ctx, feature: 'jev' },
      { state: { item: 'tomato' }, questions: { aisle: { type: 'choice', instructions: 'x' }, importance: { type: 'score', instructions: 'y' } } },
      DEFAULT_AI_CONFIG,
    );
    expect(urls.some((u) => u.includes('/api/v1/systemone'))).toBe(true);
    expect((answers.importance as { score: number }).score).toBe(1.8);
    expect(usage.costUsd).toBe(0.000038);
  });

  it('uses the LLM fallback adapter when Jev is switched off', async () => {
    stubFetch(async () =>
      jsonResponse({
        model: 'deepseek/deepseek-v4.1-flash-20261017',
        choices: [
          {
            message: {
              content: JSON.stringify({
                aisle: { id: 'baby', confidence: 0.9 },
                importance: { level: 'must', confidence: 0.9 },
                recurring: 0.9,
                vague: 0.05,
                diet_conflict: null,
              }),
            },
          },
        ],
        usage: { prompt_tokens: 200, completion_tokens: 50, cost: 0.0002 },
      }),
    );
    const config = {
      ...DEFAULT_AI_CONFIG,
      jev: { ...DEFAULT_AI_CONFIG.jev, enabled: false },
    };
    const decision = await decideItem(
      bindings,
      { ...ctx, feature: 'jev' },
      {
        nameEn: 'diapers size 3',
        note: null,
        household: { adults: 2, children: 1, babies: 1, pets: 0, diet: [] },
        need: { aisle: true, recurring: true, diet: false },
      },
      config,
    );
    expect(decision.backend).toBe('llm');
    expect(decision.aisle?.id).toBe('baby');
    expect(decision.importance.level).toBe('must');
    expect(decision.recurring).toBe(0.9);
  });
});
