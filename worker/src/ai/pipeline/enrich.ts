import type { Env } from '../../env';
import { all, first, parseJson, run } from '../../lib/db';
import { logger } from '../../lib/logger';
import { nowMs } from '../../lib/time';
import { isAisleId } from '../../domain/aisles.g';
import { parseQuantityPrefix } from '../../domain/quantity';
import { canonicalKeyFor, sanitizeRawText } from '../../domain/normalize';
import { normalizePaidToBasis, saneMarket, marketToMinor } from '../../domain/price';
import { median } from '../../lib/money';
import { applyAiPatch } from '../../domain/mutations';
import type { HouseDb, ItemDb } from '../../domain/types';
import { loadAiConfig } from '../config';
import type { AiConfig } from '../config';
import { assertFeatureAllowed } from '../budget';
import { BudgetError, CreditsError, InvalidOutputError, KeyError, TransientError } from '../errors';
import { chat, type CallCtx } from '../openrouter';
import { decideItem, sameProduct, alternativeGate } from '../jev';
import { EnrichOut, MarketOut, type EnrichOutT } from '../schemas';
import { ENRICH_SYSTEM, MARKET_SYSTEM, userMessage } from '../prompts';
import { getHouseKey } from '../../routes/ai';
import { notifyHouse } from '../../lib/realtime';
import {
  aliasLookup,
  altSuppressed,
  createSiblingItem,
  findDuplicate,
  itemHousehold,
  safetyGate,
  upsertAlias,
  upsertCatalogItem,
} from './catalog';
import { isSafetyCriticalAisle, loadHouse, promptContext } from './common';
import type { Unit } from '../../domain/units';
import { isUnit } from '../../domain/units';

export type EnrichOutcome = 'done' | 'retry' | 'blocked' | 'paused' | 'failed' | 'skip';

export async function enrichItem(env: Env, houseId: string, itemId: string): Promise<EnrichOutcome> {
  const house = await loadHouse(env, houseId);
  if (!house) return 'skip';
  const item = await first<ItemDb>(
    env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    itemId,
    houseId,
  );
  if (!item) return 'skip';
  if (!['pending', 'blocked', 'paused_budget'].includes(item.enrich_state)) return 'skip';

  if (house.ai_state === 'no_key' || house.ai_state === 'key_error') {
    await setState(env, house, item, 'blocked');
    return 'blocked';
  }
  if (house.ai_state === 'paused_budget') {
    await setState(env, house, item, 'paused_budget');
    return 'paused';
  }

  const config = await loadAiConfig(env);
  if (config.kill_switch) {
    await setState(env, house, item, 'paused_budget');
    return 'paused';
  }
  try {
    await assertFeatureAllowed(env, house, 'enrich', config);
  } catch (e) {
    if (e instanceof BudgetError) {
      await setState(env, house, item, 'paused_budget');
      return 'paused';
    }
    throw e;
  }

  const apiKey = await getHouseKey(env, houseId);
  const ctx: CallCtx = { houseId, feature: 'enrich', apiKey };
  const context = await promptContext(env, house);
  const household = itemHousehold(house.profile_json, house.diet_json);
  const settings = parseJson<{ photos: boolean; altHints: boolean; prices: boolean }>(house.settings_json, {
    photos: true,
    altHints: true,
    prices: true,
  });

  try {
    const rawText = sanitizeRawText(item.raw_text);
    let enriched: EnrichOutT['items'][number] | null = null;
    let canonicalKey: string | null = null;
    let snapshot = await aliasLookup(env, rawText, house.language);
    let catalogRecurring = snapshot?.recurring ?? null;
    let catalogAisle = snapshot?.aisleId ?? 'other';
    let catalogAisleConf = snapshot?.aisleConf ?? null;
    let catalogAisleSource = snapshot?.aisleSource ?? 'llm';
    let photoSafe = snapshot?.photoSafe ?? true;
    let photoSubject = snapshot?.photoSubject ?? '';
    let siblings: Array<{ id: string }> = [];

    if (!snapshot) {
      const { data } = await chat(
        env,
        ctx,
        {
          system: ENRICH_SYSTEM,
          user: userMessage(context, { raw_text: rawText }),
          schema: EnrichOut,
          schemaName: 'enrich',
          maxTokens: config.llm.maxTokens.enrich ?? 900,
          retries: 1,
        },
        config,
      );
      enriched = data.items[0]!;
      photoSafe = enriched.photo_safe;
      photoSubject = enriched.photo_subject;
      canonicalKey = canonicalKeyFor(enriched.name_en);
      const duplicateCandidates = new Set<string>();
      for (const [index, entry] of data.items.entries()) {
        const key = canonicalKeyFor(entry.name_en);
        if (index === 0) {
          await upsertCatalogItem(env, {
            canonicalKey: key,
            nameEn: entry.name_en,
            aisleId: entry.aisle_guess,
            aisleConf: null,
            aisleSource: 'llm',
            photoStatus: entry.photo_safe ? 'none' : 'blocked_safe',
            photoSubject: entry.photo_subject,
          });
          await upsertAlias(
            env,
            parseQuantityPrefix(rawText).text || rawText,
            house.language,
            key,
            entry.display_name,
            entry.photo_safe,
          );
        } else if (!duplicateCandidates.has(key)) {
          duplicateCandidates.add(key);
          await upsertCatalogItem(env, {
            canonicalKey: key,
            nameEn: entry.name_en,
            aisleId: entry.aisle_guess,
            aisleConf: null,
            aisleSource: 'llm',
            photoStatus: entry.photo_safe ? 'none' : 'blocked_safe',
            photoSubject: entry.photo_subject,
          });
          await upsertAlias(env, entry.display_name, house.language, key, entry.display_name, entry.photo_safe);
          const siblingId = await createSiblingItem(
            env,
            houseId,
            item,
            entry.display_name,
            entry.display_name,
            entry.quantity,
            entry.unit,
            entry.aisle_guess,
          );
          siblings.push({ id: siblingId });
        }
        const market = marketSafe(entry.market);
        if (market) await writePriceCache(env, key, house, entry.market, market, config);
      }
      catalogAisle = enriched.aisle_guess;
      catalogAisleSource = 'llm';
      snapshot = null;
    } else {
      canonicalKey = snapshot.canonicalKey;
    }

    const nameEn = enriched?.name_en ?? snapshot?.nameEn ?? item.name;
    const displayName = enriched?.display_name ?? snapshot?.displayName ?? item.name;

    // Decision bundle: Jev first, LLM adapter as fallback.
    const needAisle = catalogAisleConf == null || catalogAisleConf < config.jev.thresholds.catalogWrite;
    const decision = await decideItem(
      env,
      { ...ctx, feature: 'jev' },
      { nameEn, note: item.note, household, need: { aisle: needAisle, recurring: catalogRecurring == null, diet: household.diet.length > 0 } },
      config,
    );

    let aisleId = catalogAisle;
    let aisleSource: ItemDb['aisle_source'] = catalogAisleSource === 'jev' || catalogAisleSource === 'crowd' ? catalogAisleSource : 'llm';
    let aisleConf = catalogAisleConf;
    if (decision.aisle && decision.aisle.confidence >= config.jev.thresholds.aisleAccept) {
      aisleId = decision.aisle.id;
      aisleSource = 'jev';
      aisleConf = decision.aisle.confidence;
    } else if (enriched && isAisleId(enriched.aisle_guess)) {
      aisleId = enriched.aisle_guess;
      aisleSource = 'llm';
      aisleConf = decision.aisle?.confidence ?? 0.5;
    } else if (decision.aisle) {
      aisleId = decision.aisle.id;
      aisleSource = decision.backend === 'jev' ? 'jev' : 'llm';
      aisleConf = decision.aisle.confidence;
    }
    const needsClarification =
      decision.vague >= config.jev.thresholds.vague &&
      (catalogAisleConf == null || catalogAisleConf < config.jev.thresholds.aisleAccept);
    if (needsClarification) aisleId = 'other';

    if (catalogRecurring == null && decision.recurring != null) {
      catalogRecurring = decision.recurring;
      await run(env.DB, 'UPDATE catalog_items SET recurring=? WHERE canonical_key=?', catalogRecurring, canonicalKey);
    }
    if (decision.aisle && decision.aisle.confidence >= config.jev.thresholds.catalogWrite && canonicalKey) {
      await run(
        env.DB,
        `UPDATE catalog_items SET aisle_id=?, aisle_conf=?, aisle_source='jev' WHERE canonical_key=?`,
        decision.aisle.id,
        decision.aisle.confidence,
        canonicalKey,
      );
    }

    // Market/price with cache, sanity, outlier and house-history precedence.
    const price = canonicalKey
      ? await resolvePrice(env, house, item, canonicalKey, enriched, config, context)
      : null;

    // Alternative hint (never for baby/pharmacy or a conflicted item).
    let altJson: string | null = null;
    if (
      enriched &&
      settings.altHints &&
      canonicalKey &&
      !isSafetyCriticalAisle(aisleId) &&
      (decision.dietConflict ?? 0) < config.jev.thresholds.dietConflict &&
      !(await altSuppressed(env, houseId, canonicalKey, house.country_code))
    ) {
      try {
        altJson = await chooseAlternative(env, ctx, house, enriched, aisleId, canonicalKey, config);
      } catch (e) {
        logger.warn('enrich.alt_failed', { houseId, itemId, error: (e as Error).message });
      }
    }

    const dupOf = canonicalKey
      ? await findDuplicate(env, houseId, item.list_id, item, canonicalKey, nameEn, async (a, b) => {
          const { probability } = await sameProduct(env, { ...ctx, feature: 'jev' }, a, b, config);
          return probability;
        })
      : null;

    // Photo wiring (CAS ensures one generation per canonical item).
    let photoKey: string | null = null;
    let photoSource: ItemDb['photo_source'] = null;
    if (settings.photos && canonicalKey && photoSafe && enriched?.is_shoppable !== false) {
      const row = await first<{ photo_status: string }>(
        env.DB,
        'SELECT photo_status FROM catalog_items WHERE canonical_key=?',
        canonicalKey,
      );
      if (row?.photo_status === 'ready') {
        photoKey = canonicalKey;
        photoSource = 'catalog';
      } else if (row?.photo_status === 'none') {
        const cas = await run(
          env.DB,
          `UPDATE catalog_items SET photo_status='pending' WHERE canonical_key=? AND photo_status='none'`,
          canonicalKey,
        );
        if ((cas.meta.changes ?? 0) > 0 && context) {
          try {
            await env.PHOTO_Q.send({ kind: 'photo', canonicalKey, houseId });
          } catch (e) {
            logger.warn('enrich.photo_enqueue_failed', { houseId, error: (e as Error).message });
          }
        }
      }
    }

    const newSeq = await applyAiPatch(env, houseId, item, {
      name: displayName,
      nameEn,
      canonicalKey: canonicalKey ?? undefined,
      aisleId,
      aisleSource,
      aisleConf,
      importanceLevel: decision.importance.level,
      importanceSource: decision.backend === 'jev' ? 'jev' : 'llm',
      importance: decision.importance.score,
      priceTypMinor: price?.typ ?? null,
      priceLowMinor: price?.low ?? null,
      priceHighMinor: price?.high ?? null,
      priceBasisValue: price?.basisValue ?? null,
      priceBasisUnit: price?.basisUnit ?? null,
      pricePieceG: price?.pieceG ?? null,
      priceSource: price?.source ?? null,
      priceConf: price?.confidence ?? null,
      altJson,
      dupOf,
      photoKey: photoKey ?? undefined,
      photoSource: photoSource ?? undefined,
      needsClarification,
      dietConflict:
        decision.dietConflict !== undefined && decision.dietConflict >= config.jev.thresholds.dietConflict,
      enrichState: enriched?.is_shoppable === false ? 'done' : 'done',
      enrichAttempts: item.enrich_attempts,
    });
    if (newSeq != null) await signalHouse(env, house.id);
    for (const sibling of siblings) {
      try {
        await env.ENRICH_Q.send({ kind: 'enrich', houseId, itemId: sibling.id, reason: 'create' });
      } catch {
        // cron picks it up
      }
    }
    return 'done';
  } catch (e) {
    return handleEnrichError(env, house, item, e);
  }
}

async function handleEnrichError(
  env: Env,
  house: HouseDb,
  item: ItemDb,
  error: unknown,
): Promise<EnrichOutcome> {
  const attempts = item.enrich_attempts + 1;
  if (error instanceof KeyError && !(error instanceof CreditsError)) {
    await run(env.DB, `UPDATE houses SET ai_state='key_error', updated_at=? WHERE id=?`, nowMs(), house.id);
    await run(
      env.DB,
      `UPDATE items SET enrich_state='blocked' WHERE house_id=? AND enrich_state='pending' AND deleted_at IS NULL`,
      house.id,
    );
    await signalHouse(env, house.id);
    logger.warn('enrich.key_error', { houseId: house.id, itemId: item.id });
    return 'blocked';
  }
  if (error instanceof CreditsError) {
    await run(env.DB, `UPDATE houses SET ai_state='key_error', updated_at=? WHERE id=?`, nowMs(), house.id);
    await run(
      env.DB,
      `UPDATE items SET enrich_state='blocked' WHERE house_id=? AND enrich_state='pending' AND deleted_at IS NULL`,
      house.id,
    );
    await signalHouse(env, house.id);
    return 'blocked';
  }
  if (error instanceof BudgetError) {
    await setState(env, house, item, 'paused_budget');
    return 'paused';
  }
  if (error instanceof InvalidOutputError || error instanceof TransientError) {
    const state: ItemDb['enrich_state'] = attempts >= 5 ? 'failed' : 'pending';
    await applyAiPatch(env, house.id, item, { enrichAttempts: attempts, enrichState: state });
    logger.warn('enrich.retry', {
      houseId: house.id,
      itemId: item.id,
      attempts,
      error: (error as Error).message,
    });
    return attempts >= 5 ? 'failed' : 'retry';
  }
  logger.error('enrich.unexpected', {
    houseId: house.id,
    itemId: item.id,
    error: (error as Error).message,
  });
  const state: ItemDb['enrich_state'] = attempts >= 5 ? 'failed' : 'pending';
  await applyAiPatch(env, house.id, item, { enrichAttempts: attempts, enrichState: state });
  return attempts >= 5 ? 'failed' : 'retry';
}

async function setState(env: Env, house: HouseDb, item: ItemDb, state: ItemDb['enrich_state']): Promise<void> {
  if (item.enrich_state === state) return;
  await applyAiPatch(env, house.id, item, { enrichState: state });
}

async function signalHouse(env: Env, houseId: string): Promise<void> {
  const row = await first<{ seq: number }>(env.DB, 'SELECT seq FROM houses WHERE id=?', houseId);
  if (row) await notifyHouse(env, houseId, { seq: row.seq });
}

function marketSafe(market: EnrichOutT['items'][number]['market'] | null) {
  if (!market) return null;
  return saneMarket({ low: market.low, typical: market.typical, high: market.high });
}

async function writePriceCache(
  env: Env,
  canonicalKey: string,
  house: HouseDb,
  raw: EnrichOutT['items'][number]['market'],
  market: { low: number; typical: number; high: number },
  config: AiConfig,
): Promise<void> {
  const minor = marketToMinor(market, house.currency_exp);
  const now = nowMs();
  await run(
    env.DB,
    `INSERT INTO price_cache (canonical_key, country, currency, currency_exp, basis_value, basis_unit, piece_g,
       low_minor, typ_minor, high_minor, confidence, model, prompt_version, checked_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(canonical_key, country) DO UPDATE SET currency=excluded.currency, currency_exp=excluded.currency_exp,
       basis_value=excluded.basis_value, basis_unit=excluded.basis_unit, piece_g=excluded.piece_g,
       low_minor=excluded.low_minor, typ_minor=excluded.typ_minor, high_minor=excluded.high_minor,
       confidence=excluded.confidence, model=excluded.model, prompt_version=excluded.prompt_version, checked_at=excluded.checked_at`,
    canonicalKey,
    house.country_code,
    house.currency,
    house.currency_exp,
    raw.basis_value,
    raw.basis_unit,
    raw.piece_g,
    minor.lowMinor,
    minor.typMinor,
    minor.highMinor,
    0.5,
    'enrich',
    config.promptVersion,
    now,
  );
}

interface ResolvedPrice {
  typ: number;
  low: number;
  high: number;
  basisValue: number;
  basisUnit: Unit;
  pieceG: number | null;
  source: 'ai' | 'history';
  confidence: number;
}

async function resolvePrice(
  env: Env,
  house: HouseDb,
  item: ItemDb,
  canonicalKey: string,
  enriched: EnrichOutT['items'][number] | null,
  config: AiConfig,
  context: Awaited<ReturnType<typeof promptContext>>,
): Promise<ResolvedPrice | null> {
  const freshMs = config.cache.priceFreshDays * 86_400_000;
  let cache = await first<{
    currency: string;
    currency_exp: number;
    basis_value: number;
    basis_unit: string;
    piece_g: number | null;
    low_minor: number;
    typ_minor: number;
    high_minor: number;
    confidence: number;
    prompt_version: string;
    checked_at: number;
  }>(
    env.DB,
    'SELECT * FROM price_cache WHERE canonical_key=? AND country=?',
    canonicalKey,
    house.country_code,
  );
  let market = enriched ? marketSafe(enriched.market) : null;
  let basisValue = enriched?.market.basis_value ?? cache?.basis_value ?? 1;
  let basisUnit: Unit = (enriched?.market.basis_unit ?? cache?.basis_unit ?? 'pcs') as Unit;
  let pieceG = enriched?.market.piece_g ?? cache?.piece_g ?? null;
  let confidence = enriched?.market.confidence ?? cache?.confidence ?? 0.4;

  const cacheFresh = cache && nowMs() - cache.checked_at <= freshMs && cache.prompt_version === config.promptVersion;
  if (!cacheFresh && !market) {
    try {
      const { data } = await chat(
        env,
        { houseId: house.id, feature: 'market', apiKey: (await getHouseKey(env, house.id)) },
        {
          system: MARKET_SYSTEM,
          user: userMessage(context, { name_en: enriched?.name_en ?? item.name_en ?? item.name }),
          schema: MarketOut,
          schemaName: 'market',
          maxTokens: config.llm.maxTokens.market ?? 400,
          retries: 1,
        },
        config,
      );
      market = marketSafe(data.market);
      if (market) {
        basisValue = data.market.basis_value;
        basisUnit = data.market.basis_unit;
        pieceG = data.market.piece_g;
        confidence = data.market.confidence;
      }
    } catch (e) {
      logger.warn('enrich.market_failed', { houseId: house.id, error: (e as Error).message });
    }
  }

  if (market) {
    const newTyp = market.typical;
    if (cache && (newTyp > cache.typ_minor / 10 ** (cache.currency_exp) * 5 || newTyp * 5 < cache.typ_minor / 10 ** (cache.currency_exp))) {
      logger.warn('price_outlier', { canonicalKey, country: house.country_code });
    } else {
      const minor = marketToMinor(market, house.currency_exp);
      await run(
        env.DB,
        `INSERT INTO price_cache (canonical_key, country, currency, currency_exp, basis_value, basis_unit, piece_g,
           low_minor, typ_minor, high_minor, confidence, model, prompt_version, checked_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'enrich', ?, ?)
         ON CONFLICT(canonical_key, country) DO UPDATE SET currency=excluded.currency, currency_exp=excluded.currency_exp,
           basis_value=excluded.basis_value, basis_unit=excluded.basis_unit, piece_g=excluded.piece_g,
           low_minor=excluded.low_minor, typ_minor=excluded.typ_minor, high_minor=excluded.high_minor,
           confidence=excluded.confidence, prompt_version=excluded.prompt_version, checked_at=excluded.checked_at`,
        canonicalKey,
        house.country_code,
        house.currency,
        house.currency_exp,
        basisValue,
        basisUnit,
        pieceG,
        minor.lowMinor,
        minor.typMinor,
        minor.highMinor,
        confidence,
        config.promptVersion,
        nowMs(),
      );
      cache = {
        currency: house.currency,
        currency_exp: house.currency_exp,
        basis_value: basisValue,
        basis_unit: basisUnit,
        piece_g: pieceG,
        low_minor: minor.lowMinor,
        typ_minor: minor.typMinor,
        high_minor: minor.highMinor,
        confidence,
        prompt_version: config.promptVersion,
        checked_at: nowMs(),
      };
    }
  }

  if (!cache) return null;
  if (cache.currency !== house.currency) return null;
  const basis = { value: cache.basis_value, unit: cache.basis_unit as Unit };

  // House receipts beat model guesses.
  const history = await all<{
    price_paid_minor: number | null;
    quantity: number | null;
    unit: string | null;
    bought_at: number;
  }>(
    env.DB,
    `SELECT price_paid_minor, quantity, unit, bought_at FROM purchase_history
     WHERE house_id=? AND canonical_key=? AND price_paid_minor IS NOT NULL ORDER BY bought_at DESC LIMIT 20`,
    house.id,
    canonicalKey,
  );
  const normalized: number[] = [];
  for (const h of history) {
    if (h.price_paid_minor == null) continue;
    const value = normalizePaidToBasis(
      h.price_paid_minor,
      h.quantity,
      isUnit(h.unit) ? h.unit : null,
      basis,
      cache.piece_g,
    );
    if (value != null && value > 0) normalized.push(value);
    if (normalized.length >= 5) break;
  }
  if (normalized.length >= 2) {
    const typical = Math.round(median(normalized));
    const min = Math.round(Math.min(...normalized) * 0.95);
    const max = Math.round(Math.max(...normalized) * 1.05);
    return {
      typ: typical,
      low: Math.min(min, typical),
      high: Math.max(max, typical),
      basisValue: cache.basis_value,
      basisUnit: cache.basis_unit as Unit,
      pieceG: cache.piece_g,
      source: 'history',
      confidence: 0.95,
    };
  }
  return {
    typ: cache.typ_minor,
    low: cache.low_minor,
    high: cache.high_minor,
    basisValue: cache.basis_value,
    basisUnit: cache.basis_unit as Unit,
    pieceG: cache.piece_g,
    source: 'ai',
    confidence: cache.confidence,
  };
}

async function chooseAlternative(
  env: Env,
  ctx: CallCtx,
  house: HouseDb,
  enriched: EnrichOutT['items'][number],
  aisleId: string,
  canonicalKey: string,
  config: AiConfig,
): Promise<string | null> {
  if (safetyGate(aisleId, false)) return null;
  const diet = parseJson<string[]>(house.diet_json, []);
  const candidates = enriched.market.alternatives
    .filter((a) => a.confidence >= 0.6 && a.saving_pct_low >= 8)
    .sort((a, b) => b.saving_pct_low - a.saving_pct_low);
  for (const candidate of candidates) {
    const gate = await alternativeGate(env, ctx, enriched.name_en, candidate.name_en, diet, config);
    if (
      gate.substitutable >= config.jev.thresholds.substitutable &&
      gate.dietConflict <= config.jev.thresholds.substituteDietConflict
    ) {
      const payload = {
        name: candidate.name,
        nameEn: candidate.name_en,
        savingPctLow: candidate.saving_pct_low,
        savingPctHigh: candidate.saving_pct_high,
        reason: candidate.reason,
        confidence: candidate.confidence,
      };
      await run(
        env.DB,
        `INSERT INTO alt_cache (canonical_key, country, alt_json, checked_at) VALUES (?, ?, ?, ?)
         ON CONFLICT(canonical_key, country) DO UPDATE SET alt_json=excluded.alt_json, checked_at=excluded.checked_at`,
        canonicalKey,
        house.country_code,
        JSON.stringify(payload),
        nowMs(),
      );
      return JSON.stringify(payload);
    }
  }
  return null;
}
