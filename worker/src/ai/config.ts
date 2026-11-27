import type { Env } from '../env';
import { all, parseJson, run } from '../lib/db';
import { logger } from '../lib/logger';

export interface JevThresholds {
  aisleAccept: number;
  aisleFlagLow: number;
  catalogWrite: number;
  importanceMust: number;
  importanceShould: number;
  recurring: number;
  vague: number;
  dietConflict: number;
  duplicate: number;
  substitutable: number;
  substituteDietConflict: number;
}

export interface AiConfig {
  version: number;
  promptVersion: string;
  decisions_backend: 'jev' | 'llm';
  kill_switch: boolean;
  jev: {
    enabled: boolean;
    model: string;
    fallbackModel: string;
    endpoints: string[];
    timeoutMs: number;
    retries: number[];
    thresholds: JevThresholds;
    canary: {
      items: number;
      minAccuracy: number;
      maxLatencyMs: number;
      disableAfterFailures: number;
      enableAfterPasses: number;
    };
    consecutiveFailures?: number;
    consecutivePasses?: number;
  };
  llm: {
    chain: string[];
    pricesPerMillion: Record<string, { in: number; out: number }>;
    maxTokens: Record<string, number>;
    timeoutMs: number;
  };
  image: {
    chain: string[];
    pricePerImageUsd: Record<string, number>;
    size: number;
    timeoutMs: number;
    maxAttempts: number;
  };
  budget: {
    defaultMonthlyUsd: number;
    warnPct: number;
    degradePct: number;
    pausePct: number;
    userInitiatedReservePct: number;
  };
  limits: {
    housesPerUser: number;
    membersPerHouse: number;
    listsPerHouse: number;
    storesPerHouse: number;
    activeItemsPerHouse: number;
    autocompletePerDay: number;
    photoRegenPerDay: number;
    mealsPerDay: number;
    substitutesPerDay: number;
    receiptsPerDay: number;
    fridgeMealsPerDay: number;
    mutationsPerSync: number;
    changedRowsPerSync: number;
  };
  cache: {
    priceFreshDays: number;
    autocompleteTtlDays: number;
    aliasTtlDays: number;
    configTtlSeconds: number;
    suggestPrefixMinLength: number;
  };
}

export const DEFAULT_AI_CONFIG: AiConfig = {
  version: 1,
  promptVersion: '2026-11-27.1',
  decisions_backend: 'jev',
  kill_switch: false,
  jev: {
    enabled: true,
    model: 'typesafe/jev-1.14',
    fallbackModel: 'typesafe/jev-1.13',
    endpoints: ['/api/alpha/decisions', '/api/v1/systemone'],
    timeoutMs: 5000,
    retries: [250, 750],
    thresholds: {
      aisleAccept: 0.6,
      aisleFlagLow: 0.4,
      catalogWrite: 0.75,
      importanceMust: 1.35,
      importanceShould: 0.6,
      recurring: 0.7,
      vague: 0.6,
      dietConflict: 0.7,
      duplicate: 0.85,
      substitutable: 0.8,
      substituteDietConflict: 0.2,
    },
    canary: {
      items: 30,
      minAccuracy: 0.85,
      maxLatencyMs: 2000,
      disableAfterFailures: 2,
      enableAfterPasses: 3,
    },
  },
  llm: {
    chain: [
      'deepseek/deepseek-v4.1-flash-20261017',
      'deepseek/deepseek-v4.1-flash',
      'google/gemma-4-26b-a4b-it',
    ],
    pricesPerMillion: {
      'deepseek/deepseek-v4.1-flash-20261017': { in: 0.3, out: 1.2 },
      'deepseek/deepseek-v4.1-flash': { in: 0.3, out: 1.2 },
      'google/gemma-4-26b-a4b-it': { in: 0.07, out: 0.34 },
    },
    maxTokens: { enrich: 900, market: 400, autocomplete: 350, meal: 1200, substitutes: 300 },
    timeoutMs: 20000,
  },
  image: {
    chain: [
      'recraft/recraft-v4.1-flash-v2',
      'black-forest-labs/flux-3-image-klein',
      'bytedance-seed/seedream-5-0-flash',
    ],
    pricePerImageUsd: {
      'recraft/recraft-v4.1-flash-v2': 0.007,
      'black-forest-labs/flux-3-image-klein': 0.008,
      'bytedance-seed/seedream-5-0-flash': 0.018,
    },
    size: 512,
    timeoutMs: 90000,
    maxAttempts: 3,
  },
  budget: {
    defaultMonthlyUsd: 3,
    warnPct: 0.8,
    degradePct: 0.9,
    pausePct: 1,
    userInitiatedReservePct: 0.2,
  },
  limits: {
    housesPerUser: 5,
    membersPerHouse: 10,
    listsPerHouse: 20,
    storesPerHouse: 10,
    activeItemsPerHouse: 1000,
    autocompletePerDay: 600,
    photoRegenPerDay: 10,
    mealsPerDay: 30,
    substitutesPerDay: 60,
    receiptsPerDay: 20,
    fridgeMealsPerDay: 20,
    mutationsPerSync: 200,
    changedRowsPerSync: 500,
  },
  cache: {
    priceFreshDays: 45,
    autocompleteTtlDays: 30,
    aliasTtlDays: 90,
    configTtlSeconds: 300,
    suggestPrefixMinLength: 3,
  },
};

const KV_KEY = 'cfg:ai';

export async function loadAiConfig(env: Env): Promise<AiConfig> {
  try {
    const cached = await env.CACHE.get(KV_KEY, 'json');
    if (cached) return mergeConfig(DEFAULT_AI_CONFIG, cached as Record<string, unknown>);
  } catch {
    // KV is an optimisation only.
  }
  const rows = await all<{ key: string; value_json: string }>(
    env.DB,
    'SELECT key, value_json FROM ai_config',
  );
  const stored: Record<string, unknown> = {};
  for (const row of rows) stored[row.key] = parseJson(row.value_json, null);
  const merged = mergeConfig(DEFAULT_AI_CONFIG, stored);
  try {
    await env.CACHE.put(KV_KEY, JSON.stringify(stored), {
      expirationTtl: DEFAULT_AI_CONFIG.cache.configTtlSeconds,
    });
  } catch {
    // ignore
  }
  return merged;
}

function mergeConfig(base: AiConfig, stored: Record<string, unknown>): AiConfig {
  const out = structuredClone(base) as unknown as Record<string, unknown>;
  for (const [key, value] of Object.entries(stored)) {
    if (value === null || value === undefined) continue;
    const current = out[key];
    if (
      current &&
      typeof current === 'object' &&
      !Array.isArray(current) &&
      value &&
      typeof value === 'object' &&
      !Array.isArray(value)
    ) {
      out[key] = { ...(current as object), ...(value as object) };
    } else {
      out[key] = value;
    }
  }
  return out as unknown as AiConfig;
}

/** Writes one top-level section and invalidates the KV cache. */
export async function saveConfigSection(
  env: Env,
  key: keyof AiConfig,
  value: unknown,
): Promise<void> {
  await run(
    env.DB,
    `INSERT INTO ai_config (key, value_json, updated_at) VALUES (?, ?, ?)
     ON CONFLICT(key) DO UPDATE SET value_json=excluded.value_json, updated_at=excluded.updated_at`,
    key,
    JSON.stringify(value),
    Date.now(),
  );
  try {
    await env.CACHE.delete(KV_KEY);
  } catch {
    // ignore
  }
  logger.info('ai.config_updated', { key });
}

export async function invalidateConfig(env: Env): Promise<void> {
  try {
    await env.CACHE.delete(KV_KEY);
  } catch {
    // ignore
  }
}
