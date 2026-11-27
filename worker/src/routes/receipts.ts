import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { all, first, run } from '../lib/db';
import { ulid } from '../lib/ids';
import { nowMs } from '../lib/time';
import { canonicalKeyFor } from '../domain/normalize';
import { isUnit, type Unit } from '../domain/units';
import { assertFeatureAllowed } from '../ai/budget';
import { BudgetError } from '../ai/errors';
import { chat } from '../ai/openrouter';
import { loadAiConfig } from '../ai/config';
import { dailyFeatureCount, promptContext } from '../ai/pipeline/common';
import { upsertCatalogItem } from '../ai/pipeline/catalog';
import { ReceiptOut } from '../ai/schemas';
import { RECEIPT_SYSTEM, userMessage } from '../ai/prompts';
import { getHouseKey } from './ai';
import { aiUnavailable } from '../lib/errors';
import { notifyHouse } from '../lib/realtime';
import { audit } from '../lib/audit';
import { rateLimit } from '../middleware/rateLimit';
import type { HouseDb } from '../domain/types';

export const receiptRoutes = new Hono<AppEnv>();

const ReceiptBody = z.object({
  images: z
    .array(z.string().startsWith('data:image/').max(4_000_000))
    .min(1)
    .max(3),
});

interface PriceCacheRow {
  currency: string;
  currency_exp: number;
  basis_value: number;
  basis_unit: string;
  typ_minor: number;
}

function receiptBasis(
  quantity: number | null,
  unit: string | null,
  totalMinor: number,
): { value: number; unit: Unit; typMinor: number } {
  const qty = quantity != null && quantity > 0 ? quantity : 1;
  let basisUnit: Unit = 'pcs';
  let amount = totalMinor / qty;
  if (unit === 'g') {
    basisUnit = 'kg';
    amount = totalMinor / (qty / 1000);
  } else if (unit === 'kg') {
    basisUnit = 'kg';
    amount = totalMinor / qty;
  } else if (unit === 'ml') {
    basisUnit = 'l';
    amount = totalMinor / (qty / 1000);
  } else if (unit === 'l') {
    basisUnit = 'l';
    amount = totalMinor / qty;
  } else if (unit && isUnit(unit)) {
    basisUnit = unit;
    amount = totalMinor / qty;
  }
  return { value: 1, unit: basisUnit, typMinor: Math.max(1, Math.round(amount)) };
}

function parsedDate(value: string | null): number {
  if (!value) return nowMs();
  const parsed = Date.parse(value);
  return Number.isFinite(parsed) && parsed > 0 ? parsed : nowMs();
}

receiptRoutes.post('/:hid/receipts', async (c) => {
  await rateLimit(c, 'ai', c.get('houseId'));
  const body = await readJson(c, ReceiptBody);
  const house = c.get('house') as HouseDb;
  const config = await loadAiConfig(c.env);
  try {
    await assertFeatureAllowed(c.env, house, 'receipt', config);
  } catch (e) {
    if (e instanceof BudgetError) throw aiUnavailable('paused_budget');
    throw e;
  }
  const used = await dailyFeatureCount(c.env, house.id, 'receipt');
  if (used >= config.limits.receiptsPerDay) {
    return c.json({ error: { code: 'rate_limited', message: 'Daily receipt scan limit reached' } }, 429);
  }

  const apiKey = await getHouseKey(c.env, house.id);
  const context = await promptContext(c.env, house);
  const { data } = await chat(
    c.env,
    { houseId: house.id, userId: c.get('userId'), feature: 'receipt', apiKey },
    {
      system: RECEIPT_SYSTEM,
      user: userMessage(context, { task: 'receipt' }),
      schema: ReceiptOut,
      schemaName: 'receipt',
      maxTokens: 2200,
      timeoutMs: 30000,
      retries: 0,
      images: body.images,
      temperature: 0.1,
    },
    config,
  );

  if (data.currency && data.currency.toUpperCase() !== house.currency.toUpperCase()) {
    return c.json(
      {
        error: {
          code: 'validation',
          message: `Receipt currency ${data.currency} does not match the house currency ${house.currency}`,
        },
      },
      422,
    );
  }
  const currency = house.currency;
  const storeName = data.store_name?.trim().slice(0, 80) || null;
  const purchasedAt = parsedDate(data.purchased_at);
  const receiptId = ulid();
  const now = nowMs();
  const cached = await all<PriceCacheRow & { canonical_key: string }>(
    c.env.DB,
    'SELECT * FROM price_cache WHERE country=?',
    house.country_code,
  );
  const oldPrices = new Map(
    cached
      .filter((r) => r.currency === house.currency && r.currency_exp === house.currency_exp)
      .map((r) => [r.canonical_key, r.typ_minor]),
  );
  const priceChanges: Array<{
    name: string;
    canonicalKey: string;
    oldTypMinor: number | null;
    newTypMinor: number;
    pct: number | null;
    storeName: string | null;
  }> = [];
  const itemRows: Array<{
    name: string;
    nameEn: string;
    canonicalKey: string;
    aisleId: string;
    quantity: number | null;
    unit: string | null;
    totalMinor: number;
    basisValue: number;
    basisUnit: Unit;
    basisTypMinor: number;
    confidence: number;
  }> = [];

  for (const item of data.items) {
    const unit = item.unit && isUnit(item.unit) ? item.unit : null;
    const totalMinor = Math.round(item.total_price * 10 ** house.currency_exp);
    if (totalMinor <= 0) continue;
    const canonicalKey = canonicalKeyFor(item.name_en);
    const basis = receiptBasis(item.quantity, unit, totalMinor);
    const old = oldPrices.get(canonicalKey) ?? null;
    const pct = old && old > 0 ? Math.round(((basis.typMinor - old) / old) * 1000) / 10 : null;
    itemRows.push({
      name: item.display_name,
      nameEn: item.name_en,
      canonicalKey,
      aisleId: 'other',
      quantity: item.quantity,
      unit,
      totalMinor,
      basisValue: basis.value,
      basisUnit: basis.unit,
      basisTypMinor: basis.typMinor,
      confidence: item.confidence,
    });

    await upsertCatalogItem(c.env, {
      canonicalKey,
      nameEn: item.name_en,
      aisleId: 'other',
      aisleConf: null,
      aisleSource: 'llm',
      photoStatus: 'none',
      photoSubject: item.name_en,
    });
    const low = Math.max(1, Math.round(basis.typMinor * 0.95));
    const high = Math.max(low, Math.round(basis.typMinor * 1.05));
    await run(
      c.env.DB,
      `INSERT INTO price_cache (canonical_key, country, currency, currency_exp, basis_value, basis_unit, piece_g,
         low_minor, typ_minor, high_minor, confidence, model, prompt_version, checked_at)
       VALUES (?, ?, ?, ?, ?, ?, NULL, ?, ?, ?, 1, 'receipt', ?, ?)
       ON CONFLICT(canonical_key, country) DO UPDATE SET currency=excluded.currency,
         currency_exp=excluded.currency_exp, basis_value=excluded.basis_value, basis_unit=excluded.basis_unit,
         low_minor=excluded.low_minor, typ_minor=excluded.typ_minor, high_minor=excluded.high_minor,
         confidence=1, model='receipt', prompt_version=excluded.prompt_version, checked_at=excluded.checked_at`,
      canonicalKey,
      house.country_code,
      currency,
      house.currency_exp,
      basis.value,
      basis.unit,
      low,
      basis.typMinor,
      high,
      config.promptVersion,
      now,
    );
    if (pct != null && Math.abs(pct) >= 5) {
      priceChanges.push({
        name: item.display_name,
        canonicalKey,
        oldTypMinor: old,
        newTypMinor: basis.typMinor,
        pct,
        storeName,
      });
      await run(
        c.env.DB,
        `INSERT INTO price_alerts (id, house_id, canonical_key, name, old_typ_minor, new_typ_minor,
           currency, currency_exp, store_name, pct, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        ulid(),
        house.id,
        canonicalKey,
        item.display_name,
        old,
        basis.typMinor,
        currency,
        house.currency_exp,
        storeName,
        pct,
        now,
      );
    }
  }

  if (itemRows.length === 0) {
    return c.json({ error: { code: 'validation', message: 'No product lines found on that receipt' } }, 422);
  }

  // Persist the receipt and each line; history rows make the prices available
  // to the next enrichment and to item history.
  await run(
    c.env.DB,
    `INSERT INTO receipts (id, house_id, store_name, currency, total_minor, purchased_at, item_count,
       image_count, raw_json, created_by, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    receiptId,
    house.id,
    storeName,
    currency,
    data.total != null ? Math.round(data.total * 10 ** house.currency_exp) : itemRows.reduce((s, i) => s + i.totalMinor, 0),
    purchasedAt,
    itemRows.length,
    body.images.length,
    JSON.stringify({ ...data, items: data.items }),
    c.get('userId'),
    now,
  );

  const houseRow = await first<{ seq: number }>(c.env.DB, 'SELECT seq FROM houses WHERE id=?', house.id);
  const nextSeq = (houseRow?.seq ?? house.seq) + 1;
  for (const row of itemRows) {
    const catalog = await first<{ aisle_id: string }>(
      c.env.DB,
      'SELECT aisle_id FROM catalog_items WHERE canonical_key=?',
      row.canonicalKey,
    );
    const aisleId = catalog?.aisle_id ?? 'other';
    row.aisleId = aisleId;
    const historyId = ulid();
    await run(
      c.env.DB,
      `INSERT INTO purchase_history (id, house_id, canonical_key, name, aisle_id, quantity, unit,
         price_paid_minor, price_basis_value, price_basis_unit, currency, currency_exp, bought_at, trip_id, seq, store_name)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NULL, ?, ?)`,
      historyId,
      house.id,
      row.canonicalKey,
      row.name,
      aisleId,
      row.quantity,
      row.unit,
      row.totalMinor,
      row.basisValue,
      row.basisUnit,
      currency,
      house.currency_exp,
      purchasedAt,
      nextSeq,
      storeName,
    );
    await run(
      c.env.DB,
      `INSERT INTO receipt_items (id, receipt_id, house_id, name, name_en, canonical_key, aisle_id,
         quantity, unit, total_minor, basis_value, basis_unit, confidence, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      ulid(),
      receiptId,
      house.id,
      row.name,
      row.nameEn,
      row.canonicalKey,
      aisleId,
      row.quantity,
      row.unit,
      row.totalMinor,
      row.basisValue,
      row.basisUnit,
      row.confidence,
      now,
    );
    await run(
      c.env.DB,
      `UPDATE items SET price_typ_minor=?, price_low_minor=?, price_high_minor=?,
         price_basis_value=?, price_basis_unit=?, price_source='history', price_conf=1,
         seq=?, updated_at=? WHERE house_id=? AND canonical_key=? AND deleted_at IS NULL
         AND (price_source IS NULL OR price_source <> 'user')`,
      row.basisTypMinor,
      Math.max(1, Math.round(row.basisTypMinor * 0.95)),
      Math.max(1, Math.round(row.basisTypMinor * 1.05)),
      row.basisValue,
      row.basisUnit,
      nextSeq,
      now,
      house.id,
      row.canonicalKey,
    );
  }
  await run(c.env.DB, 'UPDATE houses SET seq=?, updated_at=? WHERE id=?', nextSeq, now, house.id);
  await audit(c.env, house.id, c.get('userId'), 'receipt_scanned', {
    receiptId,
    storeName,
    items: itemRows.length,
  });
  await notifyHouse(c.env, house.id, { seq: nextSeq });

  return c.json({
    receiptId,
    storeName,
    purchasedAt,
    currency,
    currencyExp: house.currency_exp,
    totalMinor: data.total != null ? Math.round(data.total * 10 ** house.currency_exp) : null,
    items: itemRows,
    priceChanges,
  });
});

receiptRoutes.get('/:hid/price-alerts', async (c) => {
  const house = c.get('house');
  const rows = await all<{
    id: string;
    name: string;
    old_typ_minor: number | null;
    new_typ_minor: number;
    currency: string;
    currency_exp: number;
    store_name: string | null;
    pct: number | null;
    created_at: number;
  }>(
    c.env.DB,
    `SELECT id, name, old_typ_minor, new_typ_minor, currency, currency_exp, store_name, pct, created_at
     FROM price_alerts WHERE house_id=? AND seen_at IS NULL ORDER BY created_at DESC LIMIT 20`,
    house.id,
  );
  if (c.req.query('markSeen') === '1' && rows.length > 0) {
    await run(
      c.env.DB,
      `UPDATE price_alerts SET seen_at=? WHERE house_id=? AND seen_at IS NULL`,
      nowMs(),
      house.id,
    );
  }
  return c.json({ alerts: rows });
});
