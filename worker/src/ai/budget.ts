import type { Env } from '../env';
import { first } from '../lib/db';
import { ymUtc } from '../lib/time';
import { budgetGate, featureAllowed, type BudgetGate } from '../domain/budget';
import type { AiConfig } from './config';
import { BudgetError } from './errors';
import type { Feature } from './usage';

export interface HouseRow {
  id: string;
  ai_state: 'no_key' | 'ok' | 'key_error' | 'paused_budget';
  ai_budget_usd_micros: number;
  country_code: string;
  city_name: string;
  currency: string;
  currency_exp: number;
  language: string;
  timezone: string;
  diet_json: string;
  profile_json: string;
  settings_json: string;
}

export async function spendThisMonth(env: Env, houseId: string): Promise<number> {
  const row = await first<{ usd_micros: number }>(
    env.DB,
    'SELECT usd_micros FROM house_spend WHERE house_id=? AND ym=?',
    houseId,
    ymUtc(),
  );
  return row?.usd_micros ?? 0;
}

export async function gateForHouse(env: Env, house: HouseRow): Promise<BudgetGate & { spendMicros: number }> {
  const spend = await spendThisMonth(env, house.id);
  return budgetGate(spend, house.ai_budget_usd_micros);
}

export type GatedFeature =
  | 'enrich'
  | 'market'
  | 'jev'
  | 'photo'
  | 'autocomplete'
  | 'alt'
  | 'meal'
  | 'substitutes'
  | 'receipt'
  | 'fridge';

export async function assertFeatureAllowed(
  env: Env,
  house: HouseRow,
  feature: GatedFeature,
  config: AiConfig,
): Promise<BudgetGate> {
  const gate = await gateForHouse(env, house);
  if (config.kill_switch) throw new BudgetError('AI is temporarily disabled');
  if (house.ai_state === 'no_key') throw new BudgetError('No key');
  if (house.ai_state === 'key_error') throw new BudgetError('Key error');
  if (house.ai_state === 'paused_budget' || gate.state === 'paused') {
    throw new BudgetError('Budget exhausted');
  }
  if (!featureAllowed(gate, feature)) throw new BudgetError('Feature paused at the degrade threshold');
  return gate;
}

/** Non-throwing variant used by the UI status endpoint. */
export async function effectiveAiState(
  env: Env,
  house: HouseRow,
): Promise<'no_key' | 'ok' | 'key_error' | 'paused_budget'> {
  if (house.ai_state !== 'ok') return house.ai_state;
  const gate = await gateForHouse(env, house);
  return gate.state === 'paused' ? 'paused_budget' : 'ok';
}
