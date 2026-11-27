import type { Env } from '../env';
import { run } from '../lib/db';
import { logger } from '../lib/logger';
import { nowMs, ymUtc } from '../lib/time';
import { ulid } from '../lib/ids';
import { notifyHouse } from '../lib/realtime';
import type { AiConfig } from './config';
import { DEFAULT_AI_CONFIG } from './config';

export type Feature =
  | 'enrich'
  | 'market'
  | 'jev'
  | 'autocomplete'
  | 'photo'
  | 'meal'
  | 'substitutes'
  | 'fridge'
  | 'assistant'
  | 'receipt'
  | 'photo_add'
  | 'shelf_tag';

export interface Usage {
  inputTokens?: number;
  outputTokens?: number;
  /** OpenRouter-reported cost in US dollars. */
  costUsd?: number;
  model: string;
  provider?: string;
}

export interface UsageCtx {
  houseId: string;
  userId?: string;
  feature: Feature;
  cacheHit?: boolean;
}

/** Prices in USD micros, from the response or computed from ai_config. */
export function usageCostMicros(usage: Usage, config: AiConfig = DEFAULT_AI_CONFIG): number {
  if (typeof usage.costUsd === 'number' && Number.isFinite(usage.costUsd) && usage.costUsd >= 0) {
    return Math.round(usage.costUsd * 1_000_000);
  }
  const prices = config.llm.pricesPerMillion[usage.model];
  if (!prices) return 0;
  const input = ((usage.inputTokens ?? 0) / 1_000_000) * prices.in;
  const output = ((usage.outputTokens ?? 0) / 1_000_000) * prices.out;
  return Math.round((input + output) * 1_000_000);
}

export async function recordAiUsage(
  env: Env,
  ctx: UsageCtx,
  usage: Usage,
  ok: boolean,
  latencyMs: number,
  config: AiConfig = DEFAULT_AI_CONFIG,
): Promise<void> {
  const costMicros = usageCostMicros(usage, config);
  const createdAt = nowMs();
  const ym = ymUtc(createdAt);
  try {
    await run(
      env.DB,
      `INSERT INTO ai_usage (id, house_id, user_id, feature, model, provider, input_tokens, output_tokens,
         cost_usd_micros, latency_ms, ok, cache_hit, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ulid(),
      ctx.houseId,
      ctx.userId ?? null,
      ctx.feature,
      usage.model,
      usage.provider ?? null,
      usage.inputTokens ?? null,
      usage.outputTokens ?? null,
      costMicros,
      Math.round(latencyMs),
      ok ? 1 : 0,
      ctx.cacheHit ? 1 : 0,
      createdAt,
    );
    if (costMicros > 0) {
      await run(
        env.DB,
        `INSERT INTO house_spend (house_id, ym, usd_micros) VALUES (?, ?, ?)
         ON CONFLICT(house_id, ym) DO UPDATE SET usd_micros = usd_micros + excluded.usd_micros`,
        ctx.houseId,
        ym,
        costMicros,
      );
    }
  } catch (e) {
    logger.error('ai.usage_record_failed', { houseId: ctx.houseId, error: (e as Error).message });
  }
  try {
    env.METRICS?.writeDataPoint({
      blobs: [ctx.feature, usage.model, usage.provider ?? '', ok ? 'ok' : 'error', ctx.cacheHit ? 'hit' : 'miss'],
      doubles: [costMicros / 1_000_000, latencyMs],
      indexes: [ctx.houseId.slice(0, 32)],
    });
  } catch {
    // Analytics is best-effort.
  }
  if (costMicros > 0) await maybePause(env, ctx.houseId, config);
}

export async function maybePause(env: Env, houseId: string, config: AiConfig): Promise<void> {
  try {
    const row = await env.DB.prepare(
      `SELECT h.ai_state, h.ai_budget_usd_micros, COALESCE(s.usd_micros, 0) AS spend
       FROM houses h LEFT JOIN house_spend s ON s.house_id = h.id AND s.ym = ?
       WHERE h.id = ?`,
    )
      .bind(ymUtc(), houseId)
      .first<{ ai_state: string; ai_budget_usd_micros: number; spend: number }>();
    if (!row) return;
    if (row.ai_state !== 'paused_budget' && row.spend >= row.ai_budget_usd_micros) {
      await run(env.DB, `UPDATE houses SET ai_state='paused_budget', updated_at=? WHERE id=?`, nowMs(), houseId);
      logger.warn('ai.budget_paused', { houseId, spend: row.spend, budget: row.ai_budget_usd_micros });
      await notifyHouse(env, houseId, { aiState: 'paused_budget' });
    }
  } catch (e) {
    logger.error('ai.budget_check_failed', { houseId, error: (e as Error).message });
  }
}
