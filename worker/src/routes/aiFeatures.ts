import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { all, first, parseJson, run } from '../lib/db';
import { nowMs } from '../lib/time';
import { randomBytes } from '../lib/ids';
import { serverHlc } from '../domain/hlc';
import { loadAiConfig } from '../ai/config';
import { assertFeatureAllowed, effectiveAiState } from '../ai/budget';
import { BudgetError } from '../ai/errors';
import { chat } from '../ai/openrouter';
import { AutocompleteOut, MealOut, SubstitutesOut } from '../ai/schemas';
import { AUTOCOMPLETE_SYSTEM, MEAL_SYSTEM, SUBSTITUTES_SYSTEM, userMessage } from '../ai/prompts';
import { getHouseKey } from './ai';
import { dailyFeatureCount, isSafetyCriticalAisle, loadHouse, promptContext } from '../ai/pipeline/common';
import { restockSuggestions } from '../domain/restock';
import { aiUnavailable } from '../lib/errors';
import { notifyHouse } from '../lib/realtime';
import type { ItemDb } from '../domain/types';
import { logger } from '../lib/logger';
import { rateLimit } from '../middleware/rateLimit';

export const aiFeatureRoutes = new Hono<AppEnv>();

const SuggestBody = z.object({
  q: z.string().min(1).max(80),
  limit: z.number().int().min(1).max(6).optional(),
  recent: z.array(z.string().max(80)).max(10).optional(),
});

aiFeatureRoutes.post('/:hid/suggest', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const body = await readJson(c, SuggestBody);
  const house = c.get('house');
  const prefix = body.q
    .normalize('NFKC')
    .toLowerCase()
    .replace(/[^\p{L}\p{N}\s'-]/gu, '')
    .trim()
    .slice(0, 40);
  if (!prefix) return c.json({ suggestions: [] });
  const cacheKey = `ac:${house.country_code}:${house.language}:${prefix}`;
  try {
    const cached = await c.env.CACHE.get(cacheKey, 'json');
    if (cached) return c.json({ suggestions: cached, cached: true });
  } catch {
    // cache is optional
  }

  const suggestions = new Map<
    string,
    { displayName: string; nameEn: string; aisleId: string; localSpecialty: boolean; source: 'local' | 'ai' }
  >();
  const like = `${prefix.replace(/[%_]/g, '')}%`;
  const catalog = await all<{ name_en: string; aisle_id: string }>(
    c.env.DB,
    `SELECT name_en, aisle_id FROM catalog_items WHERE name_en LIKE ? ORDER BY use_count DESC LIMIT 5`,
    like,
  );
  for (const row of catalog) {
    suggestions.set(row.name_en, {
      displayName: row.name_en,
      nameEn: row.name_en,
      aisleId: row.aisle_id,
      localSpecialty: false,
      source: 'local',
    });
  }
  const aliases = await all<{ display_name: string; name_en: string; aisle_id: string }>(
    c.env.DB,
    `SELECT a.display_name, c.name_en, c.aisle_id FROM catalog_aliases a
     JOIN catalog_items c ON c.canonical_key=a.canonical_key
     WHERE a.language=? AND a.display_name LIKE ? LIMIT 5`,
    house.language,
    like,
  );
  for (const row of aliases) {
    if (!suggestions.has(row.name_en)) {
      suggestions.set(row.name_en, {
        displayName: row.display_name,
        nameEn: row.name_en,
        aisleId: row.aisle_id,
        localSpecialty: false,
        source: 'local',
      });
    }
  }

  const config = await loadAiConfig(c.env);
  const settings = parseJson<{ aiAutocomplete: boolean }>(house.settings_json, { aiAutocomplete: true });
  let usedAi = false;
  if (
    suggestions.size < 4 &&
    prefix.length >= 2 &&
    settings.aiAutocomplete &&
    house.ai_state === 'ok' &&
    !config.kill_switch
  ) {
    try {
      await assertFeatureAllowed(c.env, house, 'autocomplete', config);
      const used = await dailyFeatureCount(c.env, house.id, 'autocomplete');
      if (used < config.limits.autocompletePerDay) {
        const apiKey = await getHouseKey(c.env, house.id);
        const context = await promptContext(c.env, house);
        const { data } = await chat(
          c.env,
          { houseId: house.id, userId: c.get('userId'), feature: 'autocomplete', apiKey },
          {
            system: AUTOCOMPLETE_SYSTEM,
            user: userMessage(context, { prefix: body.q, recent: body.recent ?? [] }),
            schema: AutocompleteOut,
            schemaName: 'autocomplete',
            maxTokens: config.llm.maxTokens.autocomplete ?? 350,
            timeoutMs: 15000,
            retries: 0,
          },
          config,
        );
        usedAi = true;
        for (const s of data.suggestions) {
          const key = s.name_en.toLowerCase();
          if (!suggestions.has(key)) {
            suggestions.set(key, {
              displayName: s.display_name,
              nameEn: s.name_en,
              aisleId: s.aisle_guess,
              localSpecialty: s.local_specialty,
              source: 'ai',
            });
          }
        }
      }
    } catch (e) {
      logger.info('suggest.ai_skipped', { houseId: house.id, error: (e as Error).message });
    }
  }

  const sorted = [...suggestions.values()]
    .sort((a, b) => {
      const ap = a.displayName.toLowerCase().startsWith(prefix) ? 0 : 1;
      const bp = b.displayName.toLowerCase().startsWith(prefix) ? 0 : 1;
      return ap - bp || a.displayName.localeCompare(b.displayName);
    })
    .slice(0, body.limit ?? 6);
  if (prefix.length >= config.cache.suggestPrefixMinLength) {
    try {
      await c.env.CACHE.put(cacheKey, JSON.stringify(sorted), {
        expirationTtl: config.cache.autocompleteTtlDays * 86_400,
      });
    } catch {
      // ignore
    }
  }
  return c.json({ suggestions: sorted, ai: usedAi });
});

const MealBody = z.object({
  prompt: z.string().trim().min(1).max(300),
  servings: z.number().int().min(1).max(50).optional(),
});

aiFeatureRoutes.post('/:hid/meals', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const body = await readJson(c, MealBody);
  const house = c.get('house');
  const config = await loadAiConfig(c.env);
  try {
    await assertFeatureAllowed(c.env, house, 'meal', config);
  } catch (e) {
    if (e instanceof BudgetError) throw aiUnavailable('paused_budget');
    throw e;
  }
  const used = await dailyFeatureCount(c.env, house.id, 'meal');
  if (used >= config.limits.mealsPerDay) {
    return c.json({ error: { code: 'rate_limited', message: 'Daily meal-plan limit reached' } }, 429);
  }
  const apiKey = await getHouseKey(c.env, house.id);
  const context = await promptContext(c.env, house);
  const { data } = await chat(
    c.env,
    { houseId: house.id, userId: c.get('userId'), feature: 'meal', apiKey },
    {
      system: MEAL_SYSTEM,
      user: userMessage(context, { prompt: body.prompt, servings: body.servings ?? null }),
      schema: MealOut,
      schemaName: 'meal',
      maxTokens: config.llm.maxTokens.meal ?? 1200,
      timeoutMs: 15000,
      retries: 0,
    },
    config,
  );
  return c.json({
    title: data.title,
    servings: data.servings,
    ingredients: data.ingredients.map((i) => ({
      displayName: i.display_name,
      nameEn: i.name_en,
      quantity: i.quantity,
      unit: i.unit,
      aisleId: i.aisle_guess,
      pantryStaple: i.pantry_staple,
    })),
  });
});

aiFeatureRoutes.post('/:hid/items/:iid/substitutes', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const house = c.get('house');
  const item = await first<ItemDb>(
    c.env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    c.req.param('iid'),
    house.id,
  );
  if (!item) return c.json({ error: { code: 'not_found', message: 'Item not found' } }, 404);
  if (isSafetyCriticalAisle(item.aisle_id)) {
    return c.json({ options: [], reason: 'safety' });
  }
  const config = await loadAiConfig(c.env);
  try {
    await assertFeatureAllowed(c.env, house, 'substitutes', config);
  } catch (e) {
    if (e instanceof BudgetError) throw aiUnavailable('paused_budget');
    throw e;
  }
  const used = await dailyFeatureCount(c.env, house.id, 'substitutes');
  if (used >= config.limits.substitutesPerDay) {
    return c.json({ error: { code: 'rate_limited', message: 'Daily substitutes limit reached' } }, 429);
  }
  const apiKey = await getHouseKey(c.env, house.id);
  const context = await promptContext(c.env, house);
  const { data } = await chat(
    c.env,
    { houseId: house.id, userId: c.get('userId'), feature: 'substitutes', apiKey },
    {
      system: SUBSTITUTES_SYSTEM,
      user: userMessage(context, {
        item_name_en: item.name_en ?? item.name,
        aisle: item.aisle_id,
      }),
      schema: SubstitutesOut,
      schemaName: 'substitutes',
      maxTokens: config.llm.maxTokens.substitutes ?? 300,
      timeoutMs: 15000,
      retries: 0,
    },
    config,
  );
  return c.json({
    options: data.options.map((o) => ({
      displayName: o.display_name,
      nameEn: o.name_en,
      reason: o.reason,
      priceRelation: o.price_relation,
    })),
  });
});

aiFeatureRoutes.post('/:hid/items/:iid/reenrich', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const house = c.get('house');
  const item = await first<ItemDb>(
    c.env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    c.req.param('iid'),
    house.id,
  );
  if (!item) return c.json({ error: { code: 'not_found', message: 'Item not found' } }, 404);
  if (house.ai_state !== 'ok') throw aiUnavailable(await effectiveAiState(c.env, house) === 'paused_budget' ? 'paused_budget' : 'no_key');
  await run(c.env.DB, `UPDATE items SET enrich_state='pending' WHERE id=? AND house_id=?`, item.id, house.id);
  await c.env.ENRICH_Q.send({ kind: 'enrich', houseId: house.id, itemId: item.id, reason: 'reenrich' });
  return c.json({ status: 'queued' }, 202);
});

aiFeatureRoutes.post('/:hid/items/:iid/regenerate-photo', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const house = c.get('house');
  const item = await first<ItemDb>(
    c.env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    c.req.param('iid'),
    house.id,
  );
  if (!item) return c.json({ error: { code: 'not_found', message: 'Item not found' } }, 404);
  if (isSafetyCriticalAisle(item.aisle_id)) {
    return c.json({ error: { code: 'validation', message: 'Photos are not regenerated for this section' } }, 422);
  }
  if (!item.canonical_key) {
    return c.json({ error: { code: 'not_found', message: 'Item not enriched yet' } }, 404);
  }
  const config = await loadAiConfig(c.env);
  try {
    await assertFeatureAllowed(c.env, house, 'photo', config);
  } catch (e) {
    if (e instanceof BudgetError) throw aiUnavailable('paused_budget');
    throw e;
  }
  const used = await dailyFeatureCount(c.env, house.id, 'photo');
  if (used >= config.limits.photoRegenPerDay) {
    return c.json({ error: { code: 'rate_limited', message: 'Daily photo limit reached' } }, 429);
  }
  await run(
    c.env.DB,
    `UPDATE catalog_items SET photo_status='pending' WHERE canonical_key=?`,
    item.canonical_key,
  );
  await c.env.PHOTO_Q.send({ kind: 'photo', canonicalKey: item.canonical_key, houseId: house.id });
  return c.json({ status: 'queued' }, 202);
});

aiFeatureRoutes.post('/:hid/items/:iid/photo', async (c) => {
  const house = c.get('house');
  const item = await first<ItemDb>(
    c.env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    c.req.param('iid'),
    house.id,
  );
  if (!item) return c.json({ error: { code: 'not_found', message: 'Item not found' } }, 404);
  const contentType = c.req.header('content-type') ?? '';
  if (!contentType.includes('multipart/form-data')) {
    return c.json({ error: { code: 'validation', message: 'Expected a multipart upload' } }, 422);
  }
  const body = await c.req.parseBody();
  const file = body['file'];
  if (!(file instanceof File)) {
    return c.json({ error: { code: 'validation', message: 'Missing image file' } }, 422);
  }
  if (file.size > 5 * 1024 * 1024) {
    return c.json({ error: { code: 'validation', message: 'Images must be 5 MB or smaller' } }, 413);
  }
  const allowed = ['image/jpeg', 'image/png', 'image/webp'];
  if (!allowed.includes(file.type)) {
    return c.json({ error: { code: 'validation', message: 'Upload a JPEG, PNG or WebP image' } }, 422);
  }
  let bytes = new Uint8Array(await file.arrayBuffer());
  try {
    if (c.env.IMAGES) {
      const output = await c.env.IMAGES.input(new Blob([bytes]).stream())
        .transform({ width: 768, height: 768, fit: 'contain' })
        .output({ format: 'image/webp', quality: 82 });
      bytes = new Uint8Array(await output.response().arrayBuffer());
    }
  } catch (e) {
    logger.warn('photo.upload_resize_failed', { error: (e as Error).message });
  }
  const key = `img/u/${Array.from(randomBytes(16), (b) => b.toString(16).padStart(2, '0')).join('')}.webp`;
  await c.env.MEDIA.put(key, bytes, {
    httpMetadata: { contentType: 'image/webp', cacheControl: 'public, max-age=31536000, immutable' },
  });
  const houseRow = await first<{ seq: number; clocks: string }>(c.env.DB, 'SELECT seq, clocks FROM houses WHERE id=?', house.id);
  const clocks = parseJson<Record<string, string>>(item.clocks, {});
  clocks.photo = serverHlc();
  const seq = (houseRow?.seq ?? 0) + 1;
  await c.env.DB.batch([
    c.env.DB.prepare(
      `UPDATE items SET photo_key=?, photo_source='user', clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?`,
    ).bind(key, JSON.stringify(clocks), seq, nowMs(), item.id, house.id),
    c.env.DB.prepare('UPDATE houses SET seq=?, updated_at=? WHERE id=?').bind(seq, nowMs(), house.id),
  ]);
  await notifyHouse(c.env, house.id, { seq });
  return c.json({ photoKey: key });
});

aiFeatureRoutes.post('/:hid/alt-feedback', async (c) => {
  const body = await readJson(
    c,
    z.object({ canonicalKey: z.string().min(1).max(40), vote: z.enum(['up', 'down']) }),
  );
  const house = c.get('house');
  const now = nowMs();
  await run(
    c.env.DB,
    `INSERT INTO alt_cache (canonical_key, country, alt_json, votes_up, votes_down, checked_at)
     VALUES (?, ?, '{}', ?, ?, ?)
     ON CONFLICT(canonical_key, country) DO UPDATE SET
       votes_up=votes_up+excluded.votes_up, votes_down=votes_down+excluded.votes_down, checked_at=excluded.checked_at`,
    body.canonicalKey,
    house.country_code,
    body.vote === 'up' ? 1 : 0,
    body.vote === 'down' ? 1 : 0,
    now,
  );
  const seq = house.seq + 1;
  if (body.vote === 'down') {
    await run(
      c.env.DB,
      `INSERT INTO house_item_prefs (house_id, canonical_key, alt_dismissed_at, clocks, seq, updated_at)
       VALUES (?, ?, ?, '{}', ?, ?)
       ON CONFLICT(house_id, canonical_key) DO UPDATE SET alt_dismissed_at=excluded.alt_dismissed_at, seq=excluded.seq, updated_at=excluded.updated_at`,
      house.id,
      body.canonicalKey,
      now,
      seq,
      now,
    );
    await run(
      c.env.DB,
      `UPDATE items SET alt_json=NULL WHERE house_id=? AND canonical_key=? AND deleted_at IS NULL`,
      house.id,
      body.canonicalKey,
    );
  }
  await run(c.env.DB, 'UPDATE houses SET seq=?, updated_at=? WHERE id=?', seq, now, house.id);
  await notifyHouse(c.env, house.id, { seq });
  return c.body(null, 204);
});

aiFeatureRoutes.get('/:hid/restock', async (c) => {
  const house = c.get('house');
  const since = nowMs() - 365 * 86_400_000;
  const rows = await all<{
    canonical_key: string;
    name: string;
    aisle_id: string;
    bought_at: number;
  }>(
    c.env.DB,
    `SELECT canonical_key, name, aisle_id, bought_at FROM purchase_history
     WHERE house_id=? AND bought_at>=? ORDER BY bought_at DESC LIMIT 5000`,
    house.id,
    since,
  );
  const open = await all<{ canonical_key: string }>(
    c.env.DB,
    `SELECT DISTINCT canonical_key FROM items WHERE house_id=? AND deleted_at IS NULL AND status='open' AND canonical_key IS NOT NULL`,
    house.id,
  );
  const prefs = await all<{ canonical_key: string; restock_snoozed_until: number | null }>(
    c.env.DB,
    'SELECT canonical_key, restock_snoozed_until FROM house_item_prefs WHERE house_id=?',
    house.id,
  );
  const snoozed = new Set(
    prefs
      .filter((p) => p.restock_snoozed_until != null && p.restock_snoozed_until > nowMs())
      .map((p) => p.canonical_key),
  );
  const keys = [...new Set(rows.map((r) => r.canonical_key))];
  const recurring = new Map<string, number | null>();
  for (const key of keys) {
    const row = await first<{ recurring: number | null }>(
      c.env.DB,
      'SELECT recurring FROM catalog_items WHERE canonical_key=?',
      key,
    );
    recurring.set(key, row?.recurring ?? null);
  }
  const suggestions = restockSuggestions(
    rows.map((r) => ({
      canonicalKey: r.canonical_key,
      name: r.name,
      aisleId: r.aisle_id,
      boughtAt: r.bought_at,
    })),
    {
      now: nowMs(),
      openCanonicalKeys: new Set(open.map((o) => o.canonical_key).filter((k): k is string => Boolean(k))),
      recurring,
      limit: 5,
    },
  ).filter((s) => !snoozed.has(s.canonicalKey));
  return c.json({ suggestions });
});

aiFeatureRoutes.post('/:hid/restock/snooze', async (c) => {
  const body = await readJson(
    c,
    z.object({ canonicalKey: z.string().min(1).max(40), until: z.number().int().optional() }),
  );
  const house = c.get('house');
  const now = nowMs();
  const until = body.until ?? now + 14 * 86_400_000;
  const seq = house.seq + 1;
  await run(
    c.env.DB,
    `INSERT INTO house_item_prefs (house_id, canonical_key, restock_snoozed_until, clocks, seq, updated_at)
     VALUES (?, ?, ?, '{}', ?, ?)
     ON CONFLICT(house_id, canonical_key) DO UPDATE SET restock_snoozed_until=excluded.restock_snoozed_until,
       seq=excluded.seq, updated_at=excluded.updated_at`,
    house.id,
    body.canonicalKey,
    until,
    seq,
    now,
  );
  await run(c.env.DB, 'UPDATE houses SET seq=?, updated_at=? WHERE id=?', seq, now, house.id);
  await notifyHouse(c.env, house.id, { seq });
  return c.body(null, 204);
});

aiFeatureRoutes.get('/:hid/insights', async (c) => {
  const house = c.get('house');
  const monthStart = (() => {
    const now = new Date();
    return Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1);
  })();
  const sections = await all<{ aisle_id: string; spend: number; n: number }>(
    c.env.DB,
    `SELECT aisle_id, SUM(COALESCE(price_paid_minor,0)) AS spend, COUNT(*) AS n
     FROM purchase_history WHERE house_id=? AND bought_at>=? GROUP BY aisle_id ORDER BY spend DESC`,
    house.id,
    monthStart,
  );
  const trips = await all<{
    id: string;
    store_id: string | null;
    started_at: number;
    ended_at: number | null;
    est_total_minor: number | null;
    actual_total_minor: number | null;
    items_bought: number | null;
    items_missing: number | null;
  }>(
    c.env.DB,
    `SELECT id, store_id, started_at, ended_at, est_total_minor, actual_total_minor, items_bought, items_missing
     FROM trips WHERE house_id=? AND status='finished' AND deleted_at IS NULL ORDER BY started_at DESC LIMIT 10`,
    house.id,
  );
  let errors = 0;
  let samples = 0;
  for (const trip of trips) {
    if (trip.est_total_minor && trip.actual_total_minor && trip.actual_total_minor > 0) {
      errors += Math.abs(trip.est_total_minor - trip.actual_total_minor) / trip.actual_total_minor;
      samples++;
    }
  }
  const top = await all<{ canonical_key: string; name: string; n: number; spend: number }>(
    c.env.DB,
    `SELECT canonical_key, MAX(name) AS name, COUNT(*) AS n, SUM(COALESCE(price_paid_minor,0)) AS spend
     FROM purchase_history WHERE house_id=? GROUP BY canonical_key ORDER BY n DESC LIMIT 10`,
    house.id,
  );
  const byFeature =
    c.get('role') === 'owner'
      ? await all<{ feature: string; calls: number; cost: number }>(
          c.env.DB,
          `SELECT feature, COUNT(*) AS calls, COALESCE(SUM(cost_usd_micros),0) AS cost
           FROM ai_usage WHERE house_id=? AND created_at>=? GROUP BY feature ORDER BY cost DESC`,
          house.id,
          monthStart,
        )
      : [];
  return c.json({
    period: 'month',
    currency: house.currency,
    currencyExp: house.currency_exp,
    bySection: sections.map((s) => ({ aisleId: s.aisle_id, spendMinor: s.spend, items: s.n })),
    trips: trips.map((t) => ({
      id: t.id,
      storeId: t.store_id,
      startedAt: t.started_at,
      endedAt: t.ended_at,
      estTotalMinor: t.est_total_minor,
      actualTotalMinor: t.actual_total_minor,
      itemsBought: t.items_bought,
      itemsMissing: t.items_missing,
    })),
    estimateErrorPct: samples > 0 ? Math.round((errors / samples) * 1000) / 10 : null,
    topItems: top.map((t) => ({
      canonicalKey: t.canonical_key,
      name: t.name,
      purchases: t.n,
      spendMinor: t.spend,
    })),
    aiUsage:
      c.get('role') === 'owner'
        ? byFeature.map((f) => ({ feature: f.feature, calls: f.calls, costUsd: f.cost / 1_000_000 }))
        : undefined,
  });
});
