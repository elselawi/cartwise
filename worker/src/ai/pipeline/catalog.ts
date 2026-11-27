import type { Env } from '../../env';
import { all, first, parseJson, run } from '../../lib/db';
import { ulid } from '../../lib/ids';
import { canonicalKeyFor, aliasKeyFor, normalizeText } from '../../domain/normalize';
import { parseQuantityPrefix } from '../../domain/quantity';
import { isSafetyCriticalAisle } from './common';
import { itemLineTyp } from './line';
import type { ItemDb } from '../../domain/types';

export interface CatalogSnapshot {
  canonicalKey: string;
  nameEn: string;
  aisleId: string;
  aisleConf: number | null;
  aisleSource: string;
  recurring: number | null;
  photoStatus: 'none' | 'pending' | 'ready' | 'failed' | 'blocked_safe';
  photoSubject: string | null;
  displayName: string;
  photoSafe: boolean;
}

interface CatalogLookupRow {
  canonical_key: string;
  display_name: string;
  name_en: string;
  aisle_id: string;
  aisle_conf: number | null;
  aisle_source: string;
  recurring: number | null;
  photo_status: CatalogSnapshot['photoStatus'];
  photo_subject: string | null;
  photo_safe: number;
}

function singularCandidates(text: string): string[] {
  if (text.endsWith('ies') && text.length > 3) return [`${text.slice(0, -3)}y`];
  if (text.endsWith('oes') && text.length > 3) return [text.slice(0, -2)];
  if (/(?:ses|xes|zes|ches|shes)$/.test(text) && text.length > 2) return [text.slice(0, -2)];
  if (text.endsWith('s') && !text.endsWith('ss') && text.length > 1) return [text.slice(0, -1)];
  return [];
}

export async function aliasLookup(
  env: Env,
  rawText: string,
  language: string,
): Promise<CatalogSnapshot | null> {
  const text = parseQuantityPrefix(rawText).text;
  const aliasKey = aliasKeyFor(text, language);
  let row = await first<CatalogLookupRow>(
    env.DB,
    `SELECT a.canonical_key, a.display_name, a.photo_safe, c.name_en, c.aisle_id, c.aisle_conf, c.aisle_source,
            c.recurring, c.photo_status, c.photo_subject
     FROM catalog_aliases a JOIN catalog_items c ON c.canonical_key = a.canonical_key
     WHERE a.alias_key=?`,
    aliasKey,
  );
  if (!row) {
    const names = [normalizeText(text), ...singularCandidates(normalizeText(text))];
    for (const name of names) {
      if (!name) continue;
      row = await first<CatalogLookupRow>(
        env.DB,
        `SELECT canonical_key, name_en AS display_name, 1 AS photo_safe, name_en, aisle_id, aisle_conf,
                aisle_source, recurring, photo_status, photo_subject
         FROM catalog_items WHERE name_en=? COLLATE NOCASE`,
        name,
      );
      if (row) break;
    }
  }
  if (!row) return null;
  return {
    canonicalKey: row.canonical_key,
    nameEn: row.name_en,
    aisleId: row.aisle_id,
    aisleConf: row.aisle_conf,
    aisleSource: row.aisle_source,
    recurring: row.recurring,
    photoStatus: row.photo_status,
    photoSubject: row.photo_subject,
    displayName: row.display_name,
    photoSafe: row.photo_safe === 1,
  };
}

export async function upsertCatalogItem(
  env: Env,
  args: {
    canonicalKey: string;
    nameEn: string;
    aisleId: string;
    aisleConf: number | null;
    aisleSource: 'llm' | 'jev' | 'crowd';
    photoStatus: CatalogSnapshot['photoStatus'];
    photoSubject: string | null;
  },
): Promise<void> {
  const now = Date.now();
  await run(
    env.DB,
    `INSERT INTO catalog_items (canonical_key, name_en, aisle_id, aisle_conf, aisle_source, photo_status,
       photo_subject, created_at, last_used_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
     ON CONFLICT(canonical_key) DO UPDATE SET
       aisle_id=CASE WHEN excluded.aisle_conf IS NOT NULL AND (catalog_items.aisle_conf IS NULL OR excluded.aisle_conf > catalog_items.aisle_conf)
         THEN excluded.aisle_id ELSE catalog_items.aisle_id END,
       aisle_conf=MAX(COALESCE(catalog_items.aisle_conf, 0), COALESCE(excluded.aisle_conf, 0)),
       photo_subject=COALESCE(catalog_items.photo_subject, excluded.photo_subject),
       last_used_at=excluded.last_used_at,
       use_count=use_count+1`,
    args.canonicalKey,
    args.nameEn,
    args.aisleId,
    args.aisleConf,
    args.aisleSource,
    args.photoStatus,
    args.photoSubject,
    now,
    now,
  );
  const existing = await first<{ n: number }>(
    env.DB,
    'SELECT COUNT(*) AS n FROM catalog_fts WHERE canonical_key=?',
    args.canonicalKey,
  );
  if ((existing?.n ?? 0) === 0) {
    await run(
      env.DB,
      'INSERT INTO catalog_fts (name_en, canonical_key) VALUES (?, ?)',
      args.nameEn,
      args.canonicalKey,
    );
  }
}

export async function upsertAlias(
  env: Env,
  aliasText: string,
  language: string,
  canonicalKey: string,
  displayName: string,
  photoSafe: boolean,
): Promise<void> {
  await run(
    env.DB,
    `INSERT INTO catalog_aliases (alias_key, canonical_key, display_name, language, photo_safe, created_at)
     VALUES (?, ?, ?, ?, ?, ?)
     ON CONFLICT(alias_key) DO UPDATE SET canonical_key=excluded.canonical_key, display_name=excluded.display_name`,
    aliasKeyFor(aliasText, language),
    canonicalKey,
    displayName,
    language,
    photoSafe ? 1 : 0,
    Date.now(),
  );
}

export async function createSiblingItem(
  env: Env,
  houseId: string,
  source: ItemDb,
  name: string,
  displayName: string,
  quantity: number | null,
  unit: string | null,
  aisleId: string,
): Promise<string> {
  const now = Date.now();
  const id = ulid(now);
  const house = await first<{ seq: number }>(env.DB, 'SELECT seq FROM houses WHERE id=?', houseId);
  const seq = (house?.seq ?? 0) + 1;
  await env.DB.batch([
    env.DB.prepare(
      `INSERT INTO items (id, house_id, list_id, raw_text, name, name_source, quantity, unit, aisle_id,
         aisle_source, status, enrich_state, created_by, clocks, seq, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, 'raw', ?, ?, ?, 'local', 'open', 'pending', ?, '{}', ?, ?, ?)`,
    ).bind(
      id,
      houseId,
      source.list_id,
      displayName.slice(0, 160),
      name.slice(0, 80),
      quantity,
      unit,
      aisleId,
      source.created_by,
      seq,
      now,
      now,
    ),
    env.DB.prepare('UPDATE houses SET seq=?, updated_at=? WHERE id=?').bind(seq, now, houseId),
  ]);
  return id;
}

export async function findDuplicate(
  env: Env,
  houseId: string,
  listId: string,
  item: ItemDb,
  canonicalKey: string | null,
  nameEn: string,
  thresholdCheck: (a: string, b: string) => Promise<number>,
): Promise<string | null> {
  if (canonicalKey) {
    const exact = await first<{ id: string }>(
      env.DB,
      `SELECT id FROM items WHERE house_id=? AND list_id=? AND canonical_key=? AND id<>? AND status='open'
         AND deleted_at IS NULL ORDER BY created_at LIMIT 1`,
      houseId,
      listId,
      canonicalKey,
      item.id,
    );
    if (exact) return exact.id;
  }
  const candidates = await all<{ id: string; name_en: string | null; name: string }>(
    env.DB,
    `SELECT f.canonical_key, i.id, i.name_en, i.name FROM catalog_fts f
     JOIN catalog_items c ON c.canonical_key=f.canonical_key
     JOIN items i ON i.canonical_key=f.canonical_key AND i.house_id=? AND i.list_id=?
       AND i.id<>? AND i.status='open' AND i.deleted_at IS NULL
     WHERE catalog_fts MATCH ? LIMIT 3`,
    houseId,
    listId,
    item.id,
    ftsQuery(nameEn),
  ).catch(() => [] as Array<{ id: string; name_en: string | null; name: string }>);
  for (const candidate of candidates) {
    const left = nameEn;
    const right = candidate.name_en ?? candidate.name;
    if (!right) continue;
    const probability = await thresholdCheck(left, right);
    if (probability >= 0.85) return candidate.id;
  }
  return null;
}

export function ftsQuery(text: string): string {
  const words = text
    .toLowerCase()
    .replace(/[^\p{L}\p{N}\s]/gu, ' ')
    .split(/\s+/)
    .filter(Boolean)
    .slice(0, 4);
  if (words.length === 0) return '""';
  return words.map((w) => `${w}*`).join(' ');
}

export async function altSuppressed(
  env: Env,
  houseId: string,
  canonicalKey: string,
  country: string,
): Promise<boolean> {
  const pref = await first<{ alt_dismissed_at: number | null }>(
    env.DB,
    'SELECT alt_dismissed_at FROM house_item_prefs WHERE house_id=? AND canonical_key=?',
    houseId,
    canonicalKey,
  );
  if (pref?.alt_dismissed_at) return true;
  const cache = await first<{ votes_up: number; votes_down: number }>(
    env.DB,
    'SELECT votes_up, votes_down FROM alt_cache WHERE canonical_key=? AND country=?',
    canonicalKey,
    country,
  );
  if (cache && cache.votes_down >= 3 && cache.votes_down > 2 * cache.votes_up) return true;
  return false;
}

export function safetyGate(aisleId: string, dietConflict: boolean): boolean {
  return isSafetyCriticalAisle(aisleId) || dietConflict;
}

export function itemHousehold(profileJson: string, dietJson: string) {
  const profile = parseJson<{ adults?: number; children?: number; babies?: number; pets?: number }>(
    profileJson,
    {},
  );
  return {
    adults: profile.adults ?? 2,
    children: profile.children ?? 0,
    babies: profile.babies ?? 0,
    pets: profile.pets ?? 0,
    diet: parseJson<string[]>(dietJson, []),
  };
}

export { itemLineTyp };
