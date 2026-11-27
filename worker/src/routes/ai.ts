import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { all, first, parseJson, run } from '../lib/db';
import { requireOwner } from '../middleware/houseAccess';
import { keyInfo } from '../ai/openrouter';
import { decryptHouseKey, encryptHouseKey } from '../lib/crypto';
import { nowMs, ymUtc } from '../lib/time';
import { audit } from '../lib/audit';
import { notifyHouse } from '../lib/realtime';
import { logger } from '../lib/logger';
import { loadAiConfig } from '../ai/config';
import { budgetGate } from '../domain/budget';
import { spendThisMonth } from '../ai/budget';
import type { HouseDb, HouseSettings } from '../domain/types';
import { DEFAULT_SETTINGS } from '../domain/types';
import { HttpError } from '../lib/errors';

export const aiRoutes = new Hono<AppEnv>();

const KeyBody = z.object({ apiKey: z.string().min(20).max(400) });
const SettingsBody = z.object({
  monthlyBudgetUsd: z.number().min(0).max(50).optional(),
  photos: z.boolean().optional(),
  prices: z.boolean().optional(),
  altHints: z.boolean().optional(),
  aiAutocomplete: z.boolean().optional(),
});

interface SecretRow {
  key_ciphertext: ArrayBuffer;
  key_version: number;
  key_last4: string;
  key_label: string | null;
  status: 'valid' | 'invalid' | 'out_of_credit';
  limit_remaining_usd_micros: number | null;
  validated_at: number;
}

aiRoutes.put('/:hid/ai-key', async (c) => {
  requireOwner(c);
  const body = await readJson(c, KeyBody);
  const house = c.get('house');
  let info;
  try {
    info = await keyInfo(body.apiKey.trim());
  } catch (e) {
    logger.info('ai.key_check_failed', { houseId: house.id, error: (e as Error).message });
    return c.json(
      { error: { code: 'validation', message: 'That key was not accepted by OpenRouter' } },
      422,
    );
  }
  if (info.isManagementKey || info.isProvisioningKey) {
    return c.json(
      {
        error: {
          code: 'validation',
          message: 'Use a normal OpenRouter API key, not a management or provisioning key',
        },
      },
      422,
    );
  }
  if (info.limitRemaining !== null && info.limitRemaining <= 0) {
    return c.json({ error: { code: 'validation', message: 'This key has no credit left' } }, 422);
  }
  const ciphertext = await encryptHouseKey(c.env.KEY_ENC_SECRET, house.id, body.apiKey.trim());
  const now = nowMs();
  await run(
    c.env.DB,
    `INSERT INTO house_secrets (house_id, key_ciphertext, key_version, key_last4, key_label, status,
       limit_remaining_usd_micros, validated_at)
     VALUES (?, ?, 1, ?, ?, 'valid', ?, ?)
     ON CONFLICT(house_id) DO UPDATE SET key_ciphertext=excluded.key_ciphertext,
       key_version=house_secrets.key_version+1, key_last4=excluded.key_last4, key_label=excluded.key_label,
       status='valid', limit_remaining_usd_micros=excluded.limit_remaining_usd_micros,
       validated_at=excluded.validated_at`,
    house.id,
    ciphertext,
    body.apiKey.slice(-4),
    info.label,
    info.limitRemaining !== null ? Math.round(info.limitRemaining * 1_000_000) : null,
    now,
  );
  const spend = await spendThisMonth(c.env, house.id);
  const state = spend >= house.ai_budget_usd_micros ? 'paused_budget' : 'ok';
  await run(
    c.env.DB,
    'UPDATE houses SET ai_state=?, seq=seq+1, updated_at=? WHERE id=?',
    state,
    now,
    house.id,
  );
  if (state === 'ok') await requeueBlocked(c, house, 100);
  await audit(c.env, house.id, c.get('userId'), 'key_set', { last4: body.apiKey.slice(-4) });
  await notifyHouse(c.env, house.id, { seq: house.seq + 1, aiState: state });
  return c.json({
    hasKey: true,
    last4: body.apiKey.slice(-4),
    label: info.label,
    limitRemainingUsd: info.limitRemaining,
  });
});

aiRoutes.delete('/:hid/ai-key', async (c) => {
  requireOwner(c);
  const house = c.get('house');
  await run(c.env.DB, 'DELETE FROM house_secrets WHERE house_id=?', house.id);
  await run(
    c.env.DB,
    `UPDATE houses SET ai_state='no_key', seq=seq+1, updated_at=? WHERE id=?`,
    nowMs(),
    house.id,
  );
  await run(
    c.env.DB,
    `UPDATE items SET enrich_state='blocked' WHERE house_id=? AND deleted_at IS NULL AND enrich_state IN ('pending','paused_budget')`,
    house.id,
  );
  await audit(c.env, house.id, c.get('userId'), 'key_removed', {});
  await notifyHouse(c.env, house.id, { seq: house.seq + 1, aiState: 'no_key' });
  return c.body(null, 204);
});

aiRoutes.get('/:hid/ai-status', async (c) => {
  const house = c.get('house');
  const spend = await spendThisMonth(c.env, house.id);
  const gate = budgetGate(spend, house.ai_budget_usd_micros);
  const state = house.ai_state === 'ok' && gate.state === 'paused' ? 'paused_budget' : house.ai_state;
  if (c.get('role') !== 'owner') {
    return c.json({ state });
  }
  const secret = await first<SecretRow>(c.env.DB, 'SELECT * FROM house_secrets WHERE house_id=?', house.id);
  const byFeature = await all<{ feature: string; calls: number; cost: number }>(
    c.env.DB,
    `SELECT feature, COUNT(*) AS calls, COALESCE(SUM(cost_usd_micros), 0) AS cost
     FROM ai_usage WHERE house_id=? AND created_at>=? GROUP BY feature ORDER BY cost DESC`,
    house.id,
    monthStart(),
  );
  return c.json({
    hasKey: Boolean(secret),
    last4: secret?.key_last4 ?? null,
    label: secret?.key_label ?? null,
    limitRemainingUsd:
      secret?.limit_remaining_usd_micros != null ? secret.limit_remaining_usd_micros / 1_000_000 : null,
    spendMonthUsd: spend / 1_000_000,
    budgetUsd: house.ai_budget_usd_micros / 1_000_000,
    pct: gate.pct,
    state,
    byFeature: byFeature.map((f) => ({
      feature: f.feature,
      calls: f.calls,
      costUsd: f.cost / 1_000_000,
    })),
  });
});

aiRoutes.patch('/:hid/ai-settings', async (c) => {
  requireOwner(c);
  const body = await readJson(c, SettingsBody);
  const house = c.get('house');
  const now = nowMs();
  const settings = parseJson<HouseSettings>(house.settings_json, DEFAULT_SETTINGS);
  if (body.photos !== undefined) settings.photos = body.photos;
  if (body.prices !== undefined) settings.prices = body.prices;
  if (body.altHints !== undefined) settings.altHints = body.altHints;
  if (body.aiAutocomplete !== undefined) settings.aiAutocomplete = body.aiAutocomplete;
  const budgetMicros =
    body.monthlyBudgetUsd !== undefined
      ? Math.round(body.monthlyBudgetUsd * 1_000_000)
      : house.ai_budget_usd_micros;
  const spend = await spendThisMonth(c.env, house.id);
  let aiState = house.ai_state;
  if (house.ai_state === 'ok' || house.ai_state === 'paused_budget') {
    aiState = spend >= budgetMicros ? 'paused_budget' : 'ok';
  }
  await run(
    c.env.DB,
    `UPDATE houses SET ai_budget_usd_micros=?, settings_json=?, ai_state=?, seq=seq+1, updated_at=? WHERE id=?`,
    budgetMicros,
    JSON.stringify(settings),
    aiState,
    now,
    house.id,
  );
  if (aiState === 'ok') await requeueBlocked(c, house, 100);
  await audit(c.env, house.id, c.get('userId'), 'ai_settings_changed', {
    monthlyBudgetUsd: budgetMicros / 1_000_000,
  });
  await notifyHouse(c.env, house.id, { seq: house.seq + 1, aiState });
  return c.json({
    budgetUsd: budgetMicros / 1_000_000,
    state: aiState,
    settings,
  });
});

async function requeueBlocked(
  c: { env: AppEnv['Bindings']; get: (key: 'userId') => string },
  house: HouseDb,
  limit: number,
): Promise<void> {
  const items = await all<{ id: string }>(
    c.env.DB,
    `SELECT id FROM items WHERE house_id=? AND deleted_at IS NULL AND enrich_state IN ('blocked','paused_budget')
     ORDER BY updated_at LIMIT ?`,
    house.id,
    limit,
  );
  for (const item of items) {
    await run(c.env.DB, `UPDATE items SET enrich_state='pending' WHERE id=? AND house_id=?`, item.id, house.id);
    try {
      await c.env.ENRICH_Q.send({ kind: 'enrich', houseId: house.id, itemId: item.id, reason: 'key' });
    } catch (e) {
      logger.warn('ai.requeue_failed', { houseId: house.id, error: (e as Error).message });
    }
  }
}

function monthStart(): number {
  const now = new Date();
  return Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1);
}

export async function getHouseKey(env: AppEnv['Bindings'], houseId: string): Promise<string> {
  const secret = await first<SecretRow>(env.DB, 'SELECT * FROM house_secrets WHERE house_id=?', houseId);
  if (!secret) throw new HttpError(409, 'ai_unavailable', 'No AI key', { reason: 'no_key' });
  try {
    return await decryptHouseKey(env.KEY_ENC_SECRET, houseId, secret.key_ciphertext);
  } catch (e) {
    logger.error('ai.key_decrypt_failed', { houseId, error: (e as Error).message });
    throw new HttpError(409, 'ai_unavailable', 'The AI key could not be read', { reason: 'key_error' });
  }
}

export async function loadConfigSafe(env: AppEnv['Bindings']) {
  return loadAiConfig(env);
}

export function currentYm(): string {
  return ymUtc();
}
