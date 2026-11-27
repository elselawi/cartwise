import { z } from 'zod';
import type { Env } from '../env';
import { logger } from '../lib/logger';
import { roundSig } from '../lib/money';
import type { AiConfig } from './config';
import { DEFAULT_AI_CONFIG } from './config';
import {
  CreditsError,
  InvalidOutputError,
  KeyError,
  TransientError,
} from './errors';
import { recordAiUsage, usageCostMicros, type Feature, type Usage } from './usage';

const OPENROUTER = 'https://openrouter.ai';

export interface CallCtx {
  houseId: string;
  userId?: string;
  feature: Feature;
  apiKey: string;
}

export interface ChatOptions<T> {
  system: string;
  user: unknown;
  schema: z.ZodType<T>;
  schemaName: string;
  maxTokens: number;
  timeoutMs?: number;
  images?: string[];
  retries?: number;
  temperature?: number;
}

interface ChatResponse {
  model?: string;
  provider?: string;
  choices?: Array<{ message?: { content?: string | null } }>;
  usage?: {
    prompt_tokens?: number;
    completion_tokens?: number;
    total_tokens?: number;
    cost?: number;
  };
  error?: { message?: string; code?: number | string };
}

let forceMinimalReasoning = false;

export async function chat<T>(
  env: Env,
  ctx: CallCtx,
  opts: ChatOptions<T>,
  config: AiConfig = DEFAULT_AI_CONFIG,
): Promise<{ data: T; usage: Usage }> {
  const retries = opts.retries ?? 2;
  const timeoutMs = opts.timeoutMs ?? config.llm.timeoutMs;
  const userContent =
    typeof opts.user === 'string' ? opts.user : JSON.stringify(opts.user);
  const schemaJson = providerSchema(opts.schema);
  const messages: Array<Record<string, unknown>> = [
    { role: 'system', content: opts.system },
    {
      role: 'user',
      content: opts.images?.length
        ? [
            { type: 'text', text: userContent },
            ...opts.images.map((url) => ({ type: 'image_url', image_url: { url } })),
          ]
        : userContent,
    },
  ];

  let lastError: Error = new TransientError('AI request failed');
  for (let attempt = 0; attempt <= retries; attempt++) {
    if (attempt > 0) await sleep(attempt === 1 ? 400 : 1200);
    const started = Date.now();
    try {
      const { response, rawText } = await postChat(env, ctx, {
        config,
        messages,
        schemaJson,
        schemaName: opts.schemaName,
        maxTokens: opts.maxTokens,
        timeoutMs,
        temperature: opts.temperature ?? 0.2,
      });
      const latency = Date.now() - started;
      const usage = usageFrom(response, config);
      const content = response.choices?.[0]?.message?.content ?? '';
      const parsed = parseStructured(content, opts.schema);
      if (parsed.ok) {
        await recordAiUsage(env, { ...ctx, cacheHit: false }, usage, true, latency, config);
        return { data: parsed.value, usage };
      }
      await recordAiUsage(env, { ...ctx, cacheHit: false }, usage, false, latency, config);
      // One repair attempt with the validation errors.
      const repairUser = `Your previous output failed validation: ${parsed.error}. Return corrected JSON only.`;
      const repairMessages = [
        ...messages,
        { role: 'assistant', content: rawText },
        { role: 'user', content: repairUser },
      ];
      const repairStarted = Date.now();
      const repaired = await postChat(env, ctx, {
        config,
        messages: repairMessages,
        schemaJson,
        schemaName: opts.schemaName,
        maxTokens: opts.maxTokens,
        timeoutMs,
        temperature: opts.temperature ?? 0.2,
      });
      const repairUsage = usageFrom(repaired.response, config);
      const repairParsed = parseStructured(repaired.rawText, opts.schema);
      await recordAiUsage(
        env,
        ctx,
        repairUsage,
        repairParsed.ok,
        Date.now() - repairStarted,
        config,
      );
      if (repairParsed.ok) return { data: repairParsed.value, usage: repairUsage };
      throw new InvalidOutputError(repairParsed.error);
    } catch (e) {
      lastError = e as Error;
      if (e instanceof KeyError || e instanceof InvalidOutputError) throw e;
      if (!isTransient(e)) throw e;
    }
  }
  throw lastError;
}

async function postChat(
  env: Env,
  ctx: CallCtx,
  args: {
    config: AiConfig;
    messages: Array<Record<string, unknown>>;
    schemaJson: Record<string, unknown>;
    schemaName: string;
    maxTokens: number;
    timeoutMs: number;
    temperature: number;
  },
): Promise<{ response: ChatResponse; rawText: string }> {
  const body: Record<string, unknown> = {
    model: args.config.llm.chain[0],
    models: args.config.llm.chain,
    messages: args.messages,
    response_format: {
      type: 'json_schema',
      json_schema: { name: args.schemaName, strict: true, schema: args.schemaJson },
    },
    reasoning: forceMinimalReasoning ? { effort: 'minimal' } : { enabled: false },
    temperature: args.temperature,
    max_tokens: args.maxTokens,
    provider: { sort: 'price', require_parameters: true, allow_fallbacks: true },
    usage: { include: true },
    user: `h_${ctx.houseId}`,
  };
  const res = await fetchWithTimeout(`${OPENROUTER}/api/v1/chat/completions`, {
    method: 'POST',
    headers: headers(ctx.apiKey, env),
    body: JSON.stringify(body),
    timeoutMs: args.timeoutMs,
  });
  if (res.status === 400 && !forceMinimalReasoning) {
    const text = await safeText(res);
    if (/reasoning/i.test(text)) {
      forceMinimalReasoning = true;
      throw new TransientError('retry with minimal reasoning');
    }
    throw mapHttpError(res.status, text);
  }
  if (!res.ok) throw mapHttpError(res.status, await safeText(res));
  const json = (await res.json()) as ChatResponse;
  if (json.error) throw new TransientError(json.error.message ?? 'AI provider error');
  const rawText = json.choices?.[0]?.message?.content ?? '';
  return { response: json, rawText };
}

export interface JevQuestion {
  type: 'choice' | 'score' | 'noul';
  instructions: string;
  criteria?: string[] | Record<string, string>;
}

export interface JevAnswers {
  [key: string]: unknown;
}

interface JevResponse {
  model?: string;
  answers?: Record<string, unknown>;
  usage?: { input_tokens?: number; output_tokens?: number; cost?: number };
  error?: { message?: string };
}

/** Calls the Decisions API with endpoint and model fallbacks. */
export async function decisions(
  env: Env,
  ctx: CallCtx,
  opts: { state: unknown; questions: Record<string, JevQuestion> },
  config: AiConfig = DEFAULT_AI_CONFIG,
): Promise<{ answers: JevAnswers; usage: Usage }> {
  let lastError: Error = new TransientError('Jev request failed');
  const models = [config.jev.model, config.jev.fallbackModel];
  for (const model of models) {
    for (const path of config.jev.endpoints) {
      for (let attempt = 0; attempt <= config.jev.retries.length; attempt++) {
        if (attempt > 0) await sleep(config.jev.retries[attempt - 1] ?? 750);
        const started = Date.now();
        try {
          const res = await fetchWithTimeout(`${OPENROUTER}${path}`, {
            method: 'POST',
            headers: headers(ctx.apiKey, env),
            body: JSON.stringify({ model, state: opts.state, questions: opts.questions }),
            timeoutMs: config.jev.timeoutMs,
          });
          if (res.status === 404 || res.status === 410) {
            lastError = new TransientError(`Jev endpoint ${path} unavailable`);
            break; // try the next endpoint
          }
          if (!res.ok) throw mapHttpError(res.status, await safeText(res));
          const json = (await res.json()) as JevResponse;
          if (json.error) throw new TransientError(json.error.message ?? 'Jev error');
          const answers = json.answers;
          if (!answers || typeof answers !== 'object') {
            throw new InvalidOutputError('Jev returned no answers');
          }
          const usage: Usage = {
            model: json.model ?? model,
            inputTokens: json.usage?.input_tokens,
            outputTokens: json.usage?.output_tokens,
            costUsd: json.usage?.cost,
          };
          await recordAiUsage(env, ctx, usage, true, Date.now() - started, config);
          return { answers, usage };
        } catch (e) {
          lastError = e as Error;
          if (e instanceof KeyError || e instanceof InvalidOutputError) throw e;
          if (!isTransient(e)) throw e;
        }
      }
    }
  }
  throw lastError;
}

export interface KeyInfo {
  label: string | null;
  limit: number | null;
  limitRemaining: number | null;
  usageMonthly: number | null;
  isManagementKey: boolean;
  isProvisioningKey: boolean;
  isFreeTier: boolean;
}

export async function keyInfo(apiKey: string): Promise<KeyInfo> {
  const res = await fetchWithTimeout(`${OPENROUTER}/api/v1/key`, {
    method: 'GET',
    headers: { authorization: `Bearer ${apiKey}`, 'x-title': 'Cartwise' },
    timeoutMs: 15000,
  });
  if (res.status === 401 || res.status === 403) throw new KeyError();
  if (!res.ok) throw new TransientError(`Key check failed (${res.status})`);
  const body = (await res.json()) as Record<string, unknown>;
  const d = (body.data ?? body) as Record<string, unknown>;
  return {
    label: stringOrNull(d.label),
    limit: numberOrNull(d.limit),
    limitRemaining: numberOrNull(d.limit_remaining),
    usageMonthly: numberOrNull(d.usage_monthly ?? d.usage),
    isManagementKey: Boolean(d.is_management_key),
    isProvisioningKey: Boolean(d.is_provisioning_key),
    isFreeTier: Boolean(d.is_free_tier),
  };
}

export interface ImageResult {
  bytes: Uint8Array;
  mime: string;
  model: string;
  usage: Usage;
}

export async function image(
  env: Env,
  ctx: CallCtx,
  opts: { prompt: string },
  config: AiConfig = DEFAULT_AI_CONFIG,
): Promise<ImageResult> {
  let lastError: Error = new TransientError('Image generation failed');
  for (const model of config.image.chain) {
    const started = Date.now();
    try {
      const res = await fetchWithTimeout(`${OPENROUTER}/api/v1/images`, {
        method: 'POST',
        headers: headers(ctx.apiKey, env),
        body: JSON.stringify({ model, prompt: opts.prompt, aspect_ratio: '1:1', n: 1 }),
        timeoutMs: config.image.timeoutMs,
      });
      if (!res.ok) throw mapHttpError(res.status, await safeText(res));
      const body = (await res.json()) as {
        data?: Array<{ b64_json?: string; url?: string; media_type?: string }>;
        usage?: { cost?: number };
      };
      const item = body.data?.[0];
      if (!item) throw new InvalidOutputError('Image response had no data');
      let bytes: Uint8Array;
      let mime = item.media_type ?? 'image/png';
      if (item.b64_json) {
        bytes = base64ToBytes(item.b64_json);
      } else if (item.url) {
        const img = await fetchWithTimeout(item.url, { method: 'GET', timeoutMs: 30000 });
        if (!img.ok) throw new TransientError('Image download failed');
        mime = img.headers.get('content-type') ?? mime;
        bytes = new Uint8Array(await img.arrayBuffer());
      } else {
        throw new InvalidOutputError('Image response had neither b64_json nor url');
      }
      const usage: Usage = {
        model,
        costUsd: body.usage?.cost ?? config.image.pricePerImageUsd[model] ?? 0,
      };
      await recordAiUsage(env, ctx, usage, true, Date.now() - started, config);
      return { bytes, mime, model, usage };
    } catch (e) {
      lastError = e as Error;
      if (e instanceof KeyError) throw e;
      if (!isTransient(e) && !(e instanceof InvalidOutputError)) throw e;
    }
  }
  throw lastError;
}

/** Nightly slug check. Returns the ids that are missing. */
export async function missingModelSlugs(slugs: string[]): Promise<string[]> {
  const res = await fetchWithTimeout(`${OPENROUTER}/api/v1/models`, { method: 'GET', timeoutMs: 20000 });
  if (!res.ok) return [];
  const body = (await res.json()) as { data?: Array<{ id?: string }> };
  const available = new Set((body.data ?? []).map((m) => m.id));
  return slugs.filter((s) => !available.has(s));
}

export function providerSchema(schema: z.ZodType): Record<string, unknown> {
  const json = z.toJSONSchema(schema, { io: 'output', unrepresentable: 'any' }) as Record<string, unknown>;
  const cleaned = cleanSchema(json) as Record<string, unknown>;
  delete cleaned.$schema;
  delete cleaned.$defs;
  return cleaned;
}

const STRIP_KEYS = new Set([
  'maxItems',
  'minItems',
  'minimum',
  'maximum',
  'exclusiveMinimum',
  'exclusiveMaximum',
  'minLength',
  'maxLength',
  'pattern',
  'format',
  'default',
  '$schema',
]);

function cleanSchema(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(cleanSchema);
  if (!value || typeof value !== 'object') return value;
  const obj = value as Record<string, unknown>;
  const out: Record<string, unknown> = {};
  for (const [key, child] of Object.entries(obj)) {
    if (STRIP_KEYS.has(key)) continue;
    if (key === 'type' && Array.isArray(child)) {
      const types = child.filter((t) => t !== 'null');
      if (types.length === 1) {
        out.anyOf = [
          { type: types[0] },
          ...(child.includes('null') ? [{ type: 'null' }] : []),
        ];
      } else {
        out.type = child;
      }
      continue;
    }
    out[key] = cleanSchema(child);
  }
  if (out.type === 'object' && out.properties) {
    out.additionalProperties = false;
    const props = out.properties as Record<string, unknown>;
    out.required = Object.keys(props);
  }
  return out;
}

function parseStructured<T>(
  content: string,
  schema: z.ZodType<T>,
): { ok: true; value: T } | { ok: false; error: string } {
  let text = content.trim();
  if (text.startsWith('```')) {
    text = text.replace(/^```(?:json)?\s*/i, '').replace(/```$/, '').trim();
  }
  if (!text) return { ok: false, error: 'empty response' };
  let json: unknown;
  try {
    json = JSON.parse(text);
  } catch {
    return { ok: false, error: 'response was not valid JSON' };
  }
  const result = schema.safeParse(json);
  if (!result.success) {
    return {
      ok: false,
      error: result.error.issues
        .slice(0, 5)
        .map((i) => `${i.path.join('.')}: ${i.message}`)
        .join('; '),
    };
  }
  return { ok: true, value: result.data };
}

function usageFrom(response: ChatResponse, config: AiConfig): Usage {
  const model = response.model ?? config.llm.chain[0]!;
  return {
    model,
    provider: response.provider,
    inputTokens: response.usage?.prompt_tokens,
    outputTokens: response.usage?.completion_tokens,
    costUsd: response.usage?.cost,
  };
}

function headers(apiKey: string, env: Env): HeadersInit {
  return {
    authorization: `Bearer ${apiKey}`,
    'content-type': 'application/json',
    'HTTP-Referer': env.PUBLIC_ORIGIN,
    'X-Title': 'Cartwise',
  };
}

function mapHttpError(status: number, text: string): Error {
  if (status === 401 || status === 403) return new KeyError();
  if (status === 402) return new CreditsError();
  if (status === 429 || status === 524 || status === 529 || status >= 500 || status === 408) {
    return new TransientError(`AI provider transient error ${status}`);
  }
  return new TransientError(`AI provider error ${status}: ${text.slice(0, 200)}`);
}

function isTransient(e: unknown): boolean {
  return e instanceof TransientError;
}

async function fetchWithTimeout(
  url: string,
  init: RequestInit & { timeoutMs: number },
): Promise<Response> {
  const { timeoutMs, ...rest } = init;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    return await fetch(url, { ...rest, signal: controller.signal });
  } catch (e) {
    if ((e as Error).name === 'AbortError') throw new TransientError(`AI request timed out after ${timeoutMs}ms`);
    throw new TransientError(`AI network error: ${(e as Error).message}`);
  } finally {
    clearTimeout(timer);
  }
}

async function safeText(res: Response): Promise<string> {
  try {
    return (await res.text()).slice(0, 2000);
  } catch {
    return '';
  }
}

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function numberOrNull(value: unknown): number | null {
  return typeof value === 'number' && Number.isFinite(value) ? value : null;
}

function stringOrNull(value: unknown): string | null {
  return typeof value === 'string' ? value : null;
}

function base64ToBytes(value: string): Uint8Array {
  const binary = atob(value);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) out[i] = binary.charCodeAt(i);
  return out;
}

export { roundSig };
