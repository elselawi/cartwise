import type { Env } from '../env';
import { all, parseJson } from '../lib/db';
import { AISLE_IDS } from './aisles.g';
import type {
  HistoryDb,
  HouseDb,
  ItemDb,
  ListDb,
  MemberDb,
  PrefDb,
  StoreDb,
  TripDb,
} from './types';

export interface SyncChanges {
  cursor: string;
  hasMore: boolean;
  changes: {
    house: unknown | null;
    members: unknown[];
    lists: unknown[];
    stores: unknown[];
    items: unknown[];
    trips: unknown[];
    history: unknown[];
    prefs: unknown[];
  };
}

interface SeqRow {
  seq: number;
  kind: 'house' | 'member' | 'list' | 'store' | 'item' | 'trip' | 'history' | 'pref';
  payload: unknown;
}

export async function collectChanges(
  env: Env,
  house: HouseDb,
  fromSeq: number,
  toSeq: number,
  limit: number,
  full: boolean,
): Promise<SyncChanges> {
  const rows: SeqRow[] = [];
  const deletedFilter = full ? ' AND deleted_at IS NULL' : '';

  if (house.seq > fromSeq && house.seq <= toSeq) {
    rows.push({ seq: house.seq, kind: 'house', payload: serializeHouse(house) });
  }

  const members = await all<MemberDb & { display_name: string; color: string }>(
    env.DB,
    `SELECT hm.*, u.display_name, u.color
     FROM house_members hm JOIN users u ON u.id = hm.user_id
     WHERE hm.house_id=? AND hm.seq>? AND hm.seq<=?${full ? ' AND hm.removed_at IS NULL' : ''}`,
    house.id,
    fromSeq,
    toSeq,
  );
  for (const m of members) {
    rows.push({
      seq: m.seq,
      kind: 'member',
      payload: {
        userId: m.user_id,
        role: m.role,
        joinedAt: m.joined_at,
        displayName: m.display_name,
        color: m.color,
        removedAt: m.removed_at,
        seq: m.seq,
      },
    });
  }

  const lists = await all<ListDb>(
    env.DB,
    `SELECT * FROM lists WHERE house_id=? AND seq>? AND seq<=?${deletedFilter}`,
    house.id,
    fromSeq,
    toSeq,
  );
  for (const l of lists) rows.push({ seq: l.seq, kind: 'list', payload: serializeList(l) });

  const stores = await all<StoreDb>(
    env.DB,
    `SELECT * FROM stores WHERE house_id=? AND seq>? AND seq<=?${deletedFilter}`,
    house.id,
    fromSeq,
    toSeq,
  );
  for (const s of stores) rows.push({ seq: s.seq, kind: 'store', payload: serializeStore(s) });

  const items = await all<ItemDb>(
    env.DB,
    `SELECT * FROM items WHERE house_id=? AND seq>? AND seq<=?${deletedFilter}`,
    house.id,
    fromSeq,
    toSeq,
  );
  for (const i of items) rows.push({ seq: i.seq, kind: 'item', payload: serializeItem(i) });

  const trips = await all<TripDb>(
    env.DB,
    `SELECT * FROM trips WHERE house_id=? AND seq>? AND seq<=?${deletedFilter}`,
    house.id,
    fromSeq,
    toSeq,
  );
  for (const t of trips) rows.push({ seq: t.seq, kind: 'trip', payload: serializeTrip(t) });

  const history = await all<HistoryDb>(
    env.DB,
    'SELECT * FROM purchase_history WHERE house_id=? AND seq>? AND seq<=?',
    house.id,
    fromSeq,
    toSeq,
  );
  for (const h of history) rows.push({ seq: h.seq, kind: 'history', payload: serializeHistory(h) });

  const prefs = await all<PrefDb>(
    env.DB,
    'SELECT * FROM house_item_prefs WHERE house_id=? AND seq>? AND seq<=?',
    house.id,
    fromSeq,
    toSeq,
  );
  for (const p of prefs) rows.push({ seq: p.seq, kind: 'pref', payload: serializePref(p) });

  rows.sort((a, b) => a.seq - b.seq);
  const page = rows.slice(0, limit);
  const hasMore = rows.length > limit;
  const cursor = hasMore && page.length > 0 ? page[page.length - 1]!.seq : toSeq;

  const changes: SyncChanges['changes'] = {
    house: null,
    members: [],
    lists: [],
    stores: [],
    items: [],
    trips: [],
    history: [],
    prefs: [],
  };
  for (const row of page) {
    switch (row.kind) {
      case 'house':
        changes.house = row.payload;
        break;
      case 'member':
        changes.members.push(row.payload);
        break;
      case 'list':
        changes.lists.push(row.payload);
        break;
      case 'store':
        changes.stores.push(row.payload);
        break;
      case 'item':
        changes.items.push(row.payload);
        break;
      case 'trip':
        changes.trips.push(row.payload);
        break;
      case 'history':
        changes.history.push(row.payload);
        break;
      case 'pref':
        changes.prefs.push(row.payload);
        break;
    }
  }
  return { cursor: String(cursor), hasMore, changes };
}

export function serializeHouse(h: HouseDb) {
  return {
    id: h.id,
    name: h.name,
    ownerId: h.owner_id,
    countryCode: h.country_code,
    cityGeonameId: h.city_geoname_id,
    cityName: h.city_name,
    currency: h.currency,
    currencyExp: h.currency_exp,
    language: h.language,
    timezone: h.timezone,
    profile: parseJson(h.profile_json, { adults: 2, children: 0, babies: 0, pets: 0 }),
    diet: parseJson<string[]>(h.diet_json, []),
    settings: parseJson(h.settings_json, {}),
    aiBudgetUsdMicros: h.ai_budget_usd_micros,
    aiState: h.ai_state,
    seq: h.seq,
    createdAt: h.created_at,
    updatedAt: h.updated_at,
    deletedAt: h.deleted_at,
  };
}

function serializeList(l: ListDb) {
  return {
    id: l.id,
    name: l.name,
    emoji: l.emoji,
    sort: l.sort,
    seq: l.seq,
    createdAt: l.created_at,
    updatedAt: l.updated_at,
    deletedAt: l.deleted_at,
  };
}

function serializeStore(s: StoreDb) {
  return {
    id: s.id,
    name: s.name,
    sectionOrder: (() => {
      const stored = parseJson<string[]>(s.section_order, []);
      const isValid =
        stored.length === AISLE_IDS.length &&
        [...stored].sort().join(',') === [...AISLE_IDS].sort().join(',');
      return isValid ? stored : [...AISLE_IDS];
    })(),
    tripsLearned: s.trips_learned,
    lastUsedAt: s.last_used_at,
    seq: s.seq,
    createdAt: s.created_at,
    updatedAt: s.updated_at,
    deletedAt: s.deleted_at,
  };
}

export function serializeItem(i: ItemDb) {
  return {
    id: i.id,
    listId: i.list_id,
    rawText: i.raw_text,
    name: i.name,
    nameSource: i.name_source,
    nameEn: i.name_en,
    canonicalKey: i.canonical_key,
    quantity: i.quantity,
    unit: i.unit,
    note: i.note,
    aisleId: i.aisle_id,
    aisleSource: i.aisle_source,
    aisleConf: i.aisle_conf,
    importance: i.importance,
    importanceLevel: i.importance_level,
    importanceSource: i.importance_source,
    priceTypMinor: i.price_typ_minor,
    priceLowMinor: i.price_low_minor,
    priceHighMinor: i.price_high_minor,
    priceBasisValue: i.price_basis_value,
    priceBasisUnit: i.price_basis_unit,
    pricePieceG: i.price_piece_g,
    priceSource: i.price_source,
    priceConf: i.price_conf,
    alt: parseJson<unknown>(i.alt_json, null),
    dupOf: i.dup_of,
    photoKey: i.photo_key,
    photoSource: i.photo_source,
    status: i.status,
    checkedBy: i.checked_by,
    checkedAt: i.checked_at,
    pricePaidMinor: i.price_paid_minor,
    tripId: i.trip_id,
    enrichState: i.enrich_state,
    enrichAttempts: i.enrich_attempts,
    needsClarification: Boolean(i.needs_clarification),
    dietConflict: Boolean(i.diet_conflict),
    createdBy: i.created_by,
    seq: i.seq,
    createdAt: i.created_at,
    updatedAt: i.updated_at,
    deletedAt: i.deleted_at,
  };
}

function serializeTrip(t: TripDb) {
  return {
    id: t.id,
    storeId: t.store_id,
    listId: t.list_id,
    status: t.status,
    startedBy: t.started_by,
    startedAt: t.started_at,
    endedAt: t.ended_at,
    budgetMinor: t.budget_minor,
    estTotalMinor: t.est_total_minor,
    actualTotalMinor: t.actual_total_minor,
    itemsBought: t.items_bought,
    itemsMissing: t.items_missing,
    claims: parseJson<Record<string, string>>(t.claims, {}),
    checkOrder: parseJson<Array<{ aisle: string; at: number }>>(t.check_order, []),
    seq: t.seq,
    createdAt: t.created_at,
    updatedAt: t.updated_at,
    deletedAt: t.deleted_at,
  };
}

function serializeHistory(h: HistoryDb) {
  return {
    id: h.id,
    canonicalKey: h.canonical_key,
    name: h.name,
    aisleId: h.aisle_id,
    quantity: h.quantity,
    unit: h.unit,
    pricePaidMinor: h.price_paid_minor,
    priceBasisValue: h.price_basis_value,
    priceBasisUnit: h.price_basis_unit,
    currency: h.currency,
    currencyExp: h.currency_exp,
    boughtAt: h.bought_at,
    tripId: h.trip_id,
    seq: h.seq,
  };
}

function serializePref(p: PrefDb) {
  return {
    canonicalKey: p.canonical_key,
    preferredBrand: p.preferred_brand,
    altDismissedAt: p.alt_dismissed_at,
    restockSnoozedUntil: p.restock_snoozed_until,
    seq: p.seq,
    updatedAt: p.updated_at,
  };
}
