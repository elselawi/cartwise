import type { Env } from '../../env';
import { first, parseJson } from '../../lib/db';
import type { HouseDb } from '../../domain/types';
import type { PromptContext } from '../prompts';
import { unitSystemFor } from '../prompts';
import { ymUtc, startOfUtcDay } from '../../lib/time';

export async function loadHouse(env: Env, houseId: string): Promise<HouseDb | null> {
  return first<HouseDb>(env.DB, 'SELECT * FROM houses WHERE id=? AND deleted_at IS NULL', houseId);
}

export async function promptContext(env: Env, house: HouseDb): Promise<PromptContext> {
  const country = await first<{ name: string }>(
    env.DB,
    'SELECT name FROM countries WHERE iso2=?',
    house.country_code,
  );
  return {
    country: country?.name ?? house.country_code,
    city: house.city_name,
    currency: house.currency,
    language: house.language,
    unitSystem: unitSystemFor(house.country_code),
    month: ymUtc(),
    diet: parseJson<string[]>(house.diet_json, []),
  };
}

export async function dailyFeatureCount(env: Env, houseId: string, feature: string): Promise<number> {
  const row = await first<{ n: number }>(
    env.DB,
    'SELECT COUNT(*) AS n FROM ai_usage WHERE house_id=? AND feature=? AND created_at>=?',
    houseId,
    feature,
    startOfUtcDay(),
  );
  return row?.n ?? 0;
}

/** Whether a canonical item's aisle makes cheaper-alternative hints unsafe. */
export function isSafetyCriticalAisle(aisleId: string): boolean {
  return aisleId === 'baby' || aisleId === 'health_pharmacy';
}
