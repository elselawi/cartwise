import { z } from 'zod';
import type { Env } from '../env';
import { first, parseJson, run } from '../lib/db';
import { ulid } from '../lib/ids';
import { HttpError } from '../lib/errors';
import { nowMs } from '../lib/time';
import { AISLE_IDS, isAisleId } from './aisles.g';
import { canonicalKeyFor } from './normalize';
import { lineMultiplier, lineValues } from './price';
import { learnSectionOrder, type Visit } from './layout';
import type { HouseDb, HouseProfile, HouseSettings, ItemDb, TripDb } from './types';
import { DEFAULT_PROFILE, DEFAULT_SETTINGS } from './types';
import { isUnit, UNITS, type Unit } from './units';
import { clampClientHlc, serverHlc } from './hlc';

function isAislePermutation(order: string[]): boolean {
  if (order.length !== AISLE_IDS.length) return false;
  return [...order].sort().join(',') === [...AISLE_IDS].sort().join(',');
}

const Id = z.string().min(8).max(64).regex(/^[A-Za-z0-9_-]+$/);
const Hlc = z.string().regex(/^\d{13}-[0-9a-z]{4}-[0-9a-z]{4}$/);
const ShortText = z.string().trim().min(1).max(120);
const Money = z.number().int().min(0).max(1_000_000_000_000);
const Quantity = z.number().positive().max(1_000_000);

const ItemCreate = z.object({
  type: z.literal('item.create'),
  id: Id,
  hlc: Hlc,
  data: z.object({
    id: Id,
    listId: Id,
    rawText: z.string().min(1).max(160),
    name: z.string().trim().min(1).max(80),
    quantity: Quantity.nullable().optional(),
    unit: z.enum(UNITS).nullable().optional(),
    aisleId: z.string().max(40).optional(),
    aisleSource: z.enum(['local', 'jev', 'llm', 'crowd', 'user']).optional(),
    note: z.string().max(300).nullable().optional(),
  }),
});

const ItemPatchFields = z.object({
  name: z.string().trim().min(1).max(80).optional(),
  quantity: Quantity.nullable().optional(),
  unit: z.enum(UNITS).nullable().optional(),
  note: z.string().max(300).nullable().optional(),
  aisleId: z.string().max(40).optional(),
  importanceLevel: z.enum(['nice', 'should', 'must']).optional(),
  priceTypMinor: Money.nullable().optional(),
  pricePaidMinor: Money.nullable().optional(),
  status: z.enum(['open', 'checked', 'not_found']).optional(),
  listId: Id.optional(),
  photoKey: z.string().max(160).nullable().optional(),
  tripId: Id.nullable().optional(),
});

const ItemPatch = z.object({
  type: z.literal('item.patch'),
  id: Id,
  hlc: Hlc,
  data: z.object({ id: Id, fields: ItemPatchFields }),
});

const ItemDelete = z.object({
  type: z.literal('item.delete'),
  id: Id,
  hlc: Hlc,
  data: z.object({ id: Id }),
});
const ItemRestore = z.object({
  type: z.literal('item.restore'),
  id: Id,
  hlc: Hlc,
  data: z.object({ id: Id }),
});
const ItemMerge = z.object({
  type: z.literal('item.merge'),
  id: Id,
  hlc: Hlc,
  data: z.object({ keepId: Id, dropId: Id }),
});

const ListUpsert = z.object({
  type: z.literal('list.upsert'),
  id: Id,
  hlc: Hlc,
  data: z.object({
    id: Id,
    name: z.string().trim().min(1).max(60),
    emoji: z.string().max(16).optional(),
    sort: z.number().int().min(-1000).max(1000).optional(),
  }),
});
const ListDelete = z.object({
  type: z.literal('list.delete'),
  id: Id,
  hlc: Hlc,
  data: z.object({ id: Id }),
});

const StoreUpsert = z.object({
  type: z.literal('store.upsert'),
  id: Id,
  hlc: Hlc,
  data: z.object({
    id: Id,
    name: z.string().trim().min(1).max(60),
    sectionOrder: z.array(z.string()).length(24),
  }),
});
const StoreDelete = z.object({
  type: z.literal('store.delete'),
  id: Id,
  hlc: Hlc,
  data: z.object({ id: Id }),
});

const TripStart = z.object({
  type: z.literal('trip.start'),
  id: Id,
  hlc: Hlc,
  data: z.object({
    id: Id,
    storeId: Id.nullable().optional(),
    listId: Id.nullable().optional(),
    budgetMinor: Money.nullable().optional(),
  }),
});
const TripClaim = z.object({
  type: z.literal('trip.claim'),
  id: Id,
  hlc: Hlc,
  data: z.object({ tripId: Id, aisleId: z.string().max(40), userId: Id.nullable() }),
});
const TripFinish = z.object({
  type: z.literal('trip.finish'),
  id: Id,
  hlc: Hlc,
  data: z.object({ tripId: Id, carryMissing: z.boolean().optional() }),
});
const TripCancel = z.object({
  type: z.literal('trip.cancel'),
  id: Id,
  hlc: Hlc,
  data: z.object({ tripId: Id }),
});

const Profile = z.object({
  adults: z.number().int().min(0).max(20),
  children: z.number().int().min(0).max(20),
  babies: z.number().int().min(0).max(20),
  pets: z.number().int().min(0).max(20),
});
const Settings = z.object({
  photos: z.boolean(),
  prices: z.boolean(),
  altHints: z.boolean(),
  aiAutocomplete: z.boolean(),
  tripBudgetMinor: Money.nullable(),
});
const HousePatch = z.object({
  type: z.literal('house.patch'),
  id: Id,
  hlc: Hlc,
  data: z.object({
    name: ShortText.optional(),
    language: z.enum(['en', 'ar']).optional(),
    profile: Profile.optional(),
    diet: z.array(z.string().max(40)).max(20).optional(),
    settings: Settings.partial().optional(),
  }),
});

export const MutationSchema = z.discriminatedUnion('type', [
  ItemCreate,
  ItemPatch,
  ItemDelete,
  ItemRestore,
  ItemMerge,
  ListUpsert,
  ListDelete,
  StoreUpsert,
  StoreDelete,
  TripStart,
  TripClaim,
  TripFinish,
  TripCancel,
  HousePatch,
]);

export type Mutation = z.infer<typeof MutationSchema>;

export interface Rejected {
  id: string;
  code: string;
  message: string;
}

export interface ApplyResult {
  applied: string[];
  rejected: Rejected[];
  enrichIds: string[];
  seq: number;
}

interface ClockMap {
  [field: string]: string;
}

export async function applyMutations(
  env: Env,
  house: HouseDb,
  actor: { userId: string; role: 'owner' | 'member' },
  mutations: Mutation[],
): Promise<ApplyResult> {
  const applied: string[] = [];
  const rejected: Rejected[] = [];
  const enrichIds: string[] = [];
  const now = nowMs();
  let seq = house.seq;
  const next = () => ++seq;
  let activeTrip: TripDb | null | undefined;
  const getActiveTrip = async (): Promise<TripDb | null> => {
    if (activeTrip === undefined) {
      activeTrip = await first<TripDb>(
        env.DB,
        `SELECT * FROM trips WHERE house_id=? AND status='active' AND deleted_at IS NULL ORDER BY started_at DESC LIMIT 1`,
        house.id,
      );
    }
    return activeTrip;
  };

  for (const mutation of mutations) {
    try {
      const hlc = clampClientHlc(mutation.hlc, now)!;
      switch (mutation.type) {
        case 'item.create': {
          const data = mutation.data;
          const existing = await first<{ id: string }>(
            env.DB,
            'SELECT id FROM items WHERE id=? AND house_id=?',
            data.id,
            house.id,
          );
          if (existing) {
            applied.push(mutation.id);
            break;
          }
          const list = await first<{ id: string }>(
            env.DB,
            'SELECT id FROM lists WHERE id=? AND house_id=? AND deleted_at IS NULL',
            data.listId,
            house.id,
          );
          if (!list) throw new HttpError(422, 'validation', 'List not found in this house');
          const count = await first<{ n: number }>(
            env.DB,
            'SELECT COUNT(*) AS n FROM items WHERE house_id=? AND deleted_at IS NULL',
            house.id,
          );
          if ((count?.n ?? 0) >= 1000) {
            rejected.push({
              id: mutation.id,
              code: 'limit_items',
              message: 'House already has 1000 active items',
            });
            break;
          }
          const aisleId = isAisleId(data.aisleId) ? data.aisleId : 'other';
          const source =
            data.aisleSource === 'jev' || data.aisleSource === 'llm' || data.aisleSource === 'crowd'
              ? data.aisleSource
              : 'local';
          const enrichState =
            house.ai_state === 'ok'
              ? 'pending'
              : house.ai_state === 'paused_budget'
                ? 'paused_budget'
                : 'blocked';
          const clocks: ClockMap = {
            name: hlc,
            quantity: hlc,
            unit: hlc,
            note: hlc,
            aisle: hlc,
            status: hlc,
            deleted: hlc,
          };
          const rowSeq = next();
          await run(
            env.DB,
            `INSERT INTO items (id, house_id, list_id, raw_text, name, name_source, quantity, unit, note,
               aisle_id, aisle_source, status, enrich_state, created_by, clocks, seq, created_at, updated_at)
             VALUES (?, ?, ?, ?, ?, 'raw', ?, ?, ?, ?, ?, 'open', ?, ?, ?, ?, ?, ?)`,
            data.id,
            house.id,
            data.listId,
            data.rawText.slice(0, 160),
            data.name.slice(0, 80),
            data.quantity ?? null,
            data.unit ?? null,
            data.note ?? null,
            aisleId,
            source,
            enrichState,
            actor.userId,
            JSON.stringify(clocks),
            rowSeq,
            now,
            now,
          );
          if (enrichState === 'pending') enrichIds.push(data.id);
          applied.push(mutation.id);
          break;
        }
        case 'item.patch': {
          const item = await loadItem(env, house.id, mutation.data.id, false);
          if (!item) throw new HttpError(422, 'validation', 'Item not found');
          const clocks = parseJson<ClockMap>(item.clocks, {});
          const sets: Array<[string, string | number | null]> = [];
          const fields = mutation.data.fields;
          const apply = (apiField: string, column: string, value: string | number | null) => {
            if (!(hlc > (clocks[apiField] ?? ''))) return false;
            clocks[apiField] = hlc;
            sets.push([column, value]);
            return true;
          };

          if (fields.name !== undefined && apply('name', 'name', fields.name)) {
            sets.push(['name_source', 'user']);
          }
          if (fields.quantity !== undefined) apply('quantity', 'quantity', fields.quantity);
          if (fields.unit !== undefined) apply('unit', 'unit', fields.unit);
          if (fields.note !== undefined) apply('note', 'note', fields.note);
          if (fields.aisleId !== undefined) {
            const aisle = isAisleId(fields.aisleId) ? fields.aisleId : 'other';
            if (apply('aisle', 'aisle_id', aisle)) {
              sets.push(['aisle_source', 'user']);
              if (item.canonical_key) {
                await run(
                  env.DB,
                  `INSERT INTO aisle_feedback (canonical_key, house_id, aisle_id, created_at) VALUES (?, ?, ?, ?)
                   ON CONFLICT(canonical_key, house_id) DO UPDATE SET aisle_id=excluded.aisle_id, created_at=excluded.created_at`,
                  item.canonical_key,
                  house.id,
                  aisle,
                  now,
                );
              }
            }
          }
          if (fields.importanceLevel !== undefined) {
            if (apply('importance', 'importance_level', fields.importanceLevel)) {
              sets.push(['importance_source', 'user']);
              sets.push([
                'importance',
                fields.importanceLevel === 'must' ? 2 : fields.importanceLevel === 'should' ? 1 : 0,
              ]);
            }
          }
          if (fields.priceTypMinor !== undefined) {
            if (apply('price', 'price_typ_minor', fields.priceTypMinor)) {
              sets.push(['price_source', 'user']);
              if (fields.priceTypMinor === null) {
                sets.push(['price_low_minor', null]);
                sets.push(['price_high_minor', null]);
              }
            }
          }
          if (fields.pricePaidMinor !== undefined) {
            apply('pricePaid', 'price_paid_minor', fields.pricePaidMinor);
          }
          if (fields.photoKey !== undefined) {
            if (apply('photo', 'photo_key', fields.photoKey)) {
              sets.push(['photo_source', fields.photoKey ? 'user' : null]);
            }
          }
          if (fields.listId !== undefined) {
            const list = await first<{ id: string }>(
              env.DB,
              'SELECT id FROM lists WHERE id=? AND house_id=? AND deleted_at IS NULL',
              fields.listId,
              house.id,
            );
            if (!list) throw new HttpError(422, 'validation', 'List not found in this house');
            apply('listId', 'list_id', fields.listId);
          }
          if (fields.tripId !== undefined) {
            apply('tripId', 'trip_id', fields.tripId);
          }
          if (fields.status !== undefined) {
            if (apply('status', 'status', fields.status)) {
              if (fields.status === 'checked') {
                const trip = await getActiveTrip();
                sets.push(['checked_by', actor.userId]);
                sets.push(['checked_at', now]);
                sets.push(['trip_id', trip?.id ?? null]);
                if (trip) await recordAisleVisit(env, trip, item.aisle_id, now, next);
              } else if (fields.status === 'not_found') {
                const trip = await getActiveTrip();
                sets.push(['checked_by', null]);
                sets.push(['checked_at', now]);
                sets.push(['trip_id', trip?.id ?? null]);
              } else {
                sets.push(['checked_by', null]);
                sets.push(['checked_at', null]);
                sets.push(['trip_id', null]);
              }
            }
          }

          if (sets.length > 0) {
            const rowSeq = next();
            sets.push(['clocks', JSON.stringify(clocks)]);
            sets.push(['seq', rowSeq]);
            sets.push(['updated_at', now]);
            await run(
              env.DB,
              `UPDATE items SET ${sets.map(([col]) => `${col}=?`).join(', ')} WHERE id=? AND house_id=?`,
              ...sets.map(([, value]) => value),
              item.id,
              house.id,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'item.delete': {
          const item = await loadItem(env, house.id, mutation.data.id, true);
          if (!item) throw new HttpError(422, 'validation', 'Item not found');
          const clocks = parseJson<ClockMap>(item.clocks, {});
          if (hlc > (clocks.deleted ?? '')) {
            clocks.deleted = hlc;
            await run(
              env.DB,
              'UPDATE items SET deleted_at=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
              now,
              JSON.stringify(clocks),
              next(),
              now,
              item.id,
              house.id,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'item.restore': {
          const item = await loadItem(env, house.id, mutation.data.id, true);
          if (!item) throw new HttpError(422, 'validation', 'Item not found');
          const clocks = parseJson<ClockMap>(item.clocks, {});
          if (hlc > (clocks.deleted ?? '')) {
            clocks.deleted = hlc;
            await run(
              env.DB,
              'UPDATE items SET deleted_at=NULL, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
              JSON.stringify(clocks),
              next(),
              now,
              item.id,
              house.id,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'item.merge': {
          const keep = await loadItem(env, house.id, mutation.data.keepId, false);
          const drop = await loadItem(env, house.id, mutation.data.dropId, false);
          if (!keep || !drop) throw new HttpError(422, 'validation', 'Item not found');
          if (keep.id !== drop.id) {
            const sameUnit = (keep.unit ?? null) === (drop.unit ?? null);
            const addQty =
              sameUnit && keep.quantity != null && drop.quantity != null
                ? keep.quantity + drop.quantity
                : keep.quantity;
            const keepClocks = parseJson<ClockMap>(keep.clocks, {});
            keepClocks.quantity = hlc;
            keepClocks.deleted = hlc;
            await run(
              env.DB,
              'UPDATE items SET quantity=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
              addQty,
              JSON.stringify(keepClocks),
              next(),
              now,
              keep.id,
              house.id,
            );
            const dropClocks = parseJson<ClockMap>(drop.clocks, {});
            dropClocks.deleted = hlc;
            await run(
              env.DB,
              'UPDATE items SET deleted_at=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
              now,
              JSON.stringify(dropClocks),
              next(),
              now,
              drop.id,
              house.id,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'list.upsert': {
          const data = mutation.data;
          const existing = await first<{ id: string; clocks: string }>(
            env.DB,
            'SELECT id, clocks FROM lists WHERE id=? AND house_id=?',
            data.id,
            house.id,
          );
          if (existing) {
            const clocks = parseJson<ClockMap>(existing.clocks, {});
            const sets: Array<[string, string | number | null]> = [];
            if (hlc > (clocks.name ?? '')) {
              clocks.name = hlc;
              sets.push(['name', data.name]);
            }
            if (data.emoji !== undefined && hlc > (clocks.emoji ?? '')) {
              clocks.emoji = hlc;
              sets.push(['emoji', data.emoji]);
            }
            if (data.sort !== undefined && hlc > (clocks.sort ?? '')) {
              clocks.sort = hlc;
              sets.push(['sort', data.sort]);
            }
            if (sets.length > 0) {
              sets.push(['clocks', JSON.stringify(clocks)]);
              sets.push(['seq', next()]);
              sets.push(['updated_at', now]);
              sets.push(['deleted_at', null]);
              await run(
                env.DB,
                `UPDATE lists SET ${sets.map(([c]) => `${c}=?`).join(', ')} WHERE id=? AND house_id=?`,
                ...sets.map(([, v]) => v),
                data.id,
                house.id,
              );
            }
          } else {
            const count = await first<{ n: number }>(
              env.DB,
              'SELECT COUNT(*) AS n FROM lists WHERE house_id=? AND deleted_at IS NULL',
              house.id,
            );
            if ((count?.n ?? 0) >= 20) throw new HttpError(422, 'limit_lists', '20 lists per house');
            const clocks: ClockMap = { name: hlc, emoji: hlc, sort: hlc, deleted: hlc };
            await run(
              env.DB,
              `INSERT INTO lists (id, house_id, name, emoji, sort, clocks, seq, created_at, updated_at)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
              data.id,
              house.id,
              data.name,
              data.emoji ?? '🛒',
              data.sort ?? 0,
              JSON.stringify(clocks),
              next(),
              now,
              now,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'list.delete': {
          const list = await first<{ id: string; clocks: string }>(
            env.DB,
            'SELECT id, clocks FROM lists WHERE id=? AND house_id=? AND deleted_at IS NULL',
            mutation.data.id,
            house.id,
          );
          if (!list) throw new HttpError(422, 'validation', 'List not found');
          const open = await first<{ n: number }>(
            env.DB,
            `SELECT COUNT(*) AS n FROM items WHERE house_id=? AND list_id=? AND deleted_at IS NULL AND status='open'`,
            house.id,
            list.id,
          );
          if ((open?.n ?? 0) > 0) throw new HttpError(422, 'conflict', 'Move open items before deleting this list');
          const clocks = parseJson<ClockMap>(list.clocks, {});
          clocks.deleted = hlc;
          await run(
            env.DB,
            'UPDATE lists SET deleted_at=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
            now,
            JSON.stringify(clocks),
            next(),
            now,
            list.id,
            house.id,
          );
          applied.push(mutation.id);
          break;
        }
        case 'store.upsert': {
          const data = mutation.data;
          const permutation = [...data.sectionOrder].sort().join(',');
          const expected = [...AISLE_IDS].sort().join(',');
          if (permutation !== expected) {
            throw new HttpError(422, 'validation', 'sectionOrder must contain each of the 24 aisles exactly once');
          }
          const existing = await first<{ id: string; clocks: string }>(
            env.DB,
            'SELECT id, clocks FROM stores WHERE id=? AND house_id=?',
            data.id,
            house.id,
          );
          if (existing) {
            const clocks = parseJson<ClockMap>(existing.clocks, {});
            const sets: Array<[string, string | number | null]> = [];
            if (hlc > (clocks.name ?? '')) {
              clocks.name = hlc;
              sets.push(['name', data.name]);
            }
            if (hlc > (clocks.sectionOrder ?? '')) {
              clocks.sectionOrder = hlc;
              sets.push(['section_order', JSON.stringify(data.sectionOrder)]);
            }
            if (sets.length > 0) {
              sets.push(['clocks', JSON.stringify(clocks)]);
              sets.push(['seq', next()]);
              sets.push(['updated_at', now]);
              sets.push(['deleted_at', null]);
              await run(
                env.DB,
                `UPDATE stores SET ${sets.map(([c]) => `${c}=?`).join(', ')} WHERE id=? AND house_id=?`,
                ...sets.map(([, v]) => v),
                data.id,
                house.id,
              );
            }
          } else {
            const count = await first<{ n: number }>(
              env.DB,
              'SELECT COUNT(*) AS n FROM stores WHERE house_id=? AND deleted_at IS NULL',
              house.id,
            );
            if ((count?.n ?? 0) >= 10) throw new HttpError(422, 'limit_stores', '10 stores per house');
            const clocks: ClockMap = { name: hlc, sectionOrder: hlc, deleted: hlc };
            await run(
              env.DB,
              `INSERT INTO stores (id, house_id, name, section_order, clocks, seq, created_at, updated_at)
               VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
              data.id,
              house.id,
              data.name,
              JSON.stringify(data.sectionOrder),
              JSON.stringify(clocks),
              next(),
              now,
              now,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'store.delete': {
          const store = await first<{ id: string; clocks: string }>(
            env.DB,
            'SELECT id, clocks FROM stores WHERE id=? AND house_id=? AND deleted_at IS NULL',
            mutation.data.id,
            house.id,
          );
          if (!store) throw new HttpError(422, 'validation', 'Store not found');
          const clocks = parseJson<ClockMap>(store.clocks, {});
          clocks.deleted = hlc;
          await run(
            env.DB,
            'UPDATE stores SET deleted_at=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
            now,
            JSON.stringify(clocks),
            next(),
            now,
            store.id,
            house.id,
          );
          applied.push(mutation.id);
          break;
        }
        case 'trip.start': {
          const existing = await getActiveTrip();
          if (existing) {
            applied.push(mutation.id);
            break;
          }
          const listId =
            mutation.data.listId ??
            (
              await first<{ id: string }>(
                env.DB,
                'SELECT id FROM lists WHERE house_id=? AND deleted_at IS NULL ORDER BY sort, created_at LIMIT 1',
                house.id,
              )
            )?.id;
          if (!listId) throw new HttpError(422, 'validation', 'Create a list first');
          const clocks: ClockMap = { status: hlc, claims: hlc, deleted: hlc };
          await run(
            env.DB,
            `INSERT INTO trips (id, house_id, store_id, list_id, status, started_by, started_at, budget_minor,
               claims, check_order, clocks, seq, created_at, updated_at)
             VALUES (?, ?, ?, ?, 'active', ?, ?, ?, '{}', '[]', ?, ?, ?, ?)`,
            mutation.data.id,
            house.id,
            mutation.data.storeId ?? null,
            listId,
            actor.userId,
            now,
            mutation.data.budgetMinor ?? null,
            JSON.stringify(clocks),
            next(),
            now,
            now,
          );
          activeTrip = undefined;
          applied.push(mutation.id);
          break;
        }
        case 'trip.claim': {
          const trip = await loadTrip(env, house.id, mutation.data.tripId);
          if (!trip || trip.status !== 'active') throw new HttpError(422, 'validation', 'Active trip not found');
          if (!isAisleId(mutation.data.aisleId)) throw new HttpError(422, 'validation', 'Unknown aisle');
          if (mutation.data.userId) {
            const member = await first<{ user_id: string }>(
              env.DB,
              'SELECT user_id FROM house_members WHERE house_id=? AND user_id=? AND removed_at IS NULL',
              house.id,
              mutation.data.userId,
            );
            if (!member) throw new HttpError(422, 'validation', 'Member not found');
          }
          const clocks = parseJson<ClockMap>(trip.clocks, {});
          const key = `claim:${mutation.data.aisleId}`;
          if (hlc > (clocks[key] ?? '')) {
            clocks[key] = hlc;
            const claims = parseJson<Record<string, string | null>>(trip.claims, {});
            if (mutation.data.userId) claims[mutation.data.aisleId] = mutation.data.userId;
            else delete claims[mutation.data.aisleId];
            await run(
              env.DB,
              'UPDATE trips SET claims=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
              JSON.stringify(claims),
              JSON.stringify(clocks),
              next(),
              now,
              trip.id,
              house.id,
            );
          }
          applied.push(mutation.id);
          break;
        }
        case 'trip.finish': {
          const trip = await loadTrip(env, house.id, mutation.data.tripId);
          if (!trip || trip.status !== 'active') throw new HttpError(422, 'validation', 'Active trip not found');
          await finishTrip(env, house, trip, actor, mutation.data.carryMissing ?? true, hlc, next, now);
          activeTrip = undefined;
          applied.push(mutation.id);
          break;
        }
        case 'trip.cancel': {
          const trip = await loadTrip(env, house.id, mutation.data.tripId);
          if (!trip || trip.status !== 'active') throw new HttpError(422, 'validation', 'Active trip not found');
          const items = await env.DB.prepare(
            'SELECT * FROM items WHERE house_id=? AND trip_id=? AND deleted_at IS NULL',
          )
            .bind(house.id, trip.id)
            .all<ItemDb>();
          for (const item of items.results ?? []) {
            await run(
              env.DB,
              `UPDATE items SET status='open', checked_by=NULL, checked_at=NULL, trip_id=NULL, seq=?, updated_at=?
               WHERE id=? AND house_id=?`,
              next(),
              now,
              item.id,
              house.id,
            );
          }
          const clocks = parseJson<ClockMap>(trip.clocks, {});
          clocks.status = hlc;
          await run(
            env.DB,
            `UPDATE trips SET status='cancelled', ended_at=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?`,
            now,
            JSON.stringify(clocks),
            next(),
            now,
            trip.id,
            house.id,
          );
          activeTrip = undefined;
          applied.push(mutation.id);
          break;
        }
        case 'house.patch': {
          if (actor.role !== 'owner') throw new HttpError(403, 'forbidden', 'Only the owner can change house settings');
          await applyHousePatch(env, house, mutation.data, hlc, next, now);
          applied.push(mutation.id);
          break;
        }
        default:
          throw new HttpError(422, 'validation', 'Unknown mutation type');
      }
    } catch (e) {
      if (e instanceof HttpError) {
        rejected.push({ id: mutation.id, code: e.code, message: e.message });
      } else {
        rejected.push({
          id: mutation.id,
          code: 'server_error',
          message: (e as Error).message.slice(0, 200),
        });
      }
    }
  }

  if (seq !== house.seq) {
    await run(
      env.DB,
      'UPDATE houses SET seq=?, updated_at=?, last_active_at=? WHERE id=?',
      seq,
      now,
      now,
      house.id,
    );
  } else {
    await run(env.DB, 'UPDATE houses SET last_active_at=? WHERE id=?', now, house.id);
  }
  return { applied, rejected, enrichIds, seq };
}

async function recordAisleVisit(
  env: Env,
  trip: TripDb,
  aisleId: string,
  now: number,
  next: () => number,
): Promise<void> {
  const order = parseJson<Visit[]>(trip.check_order, []);
  if (order.some((v) => v.aisle === aisleId)) return;
  order.push({ aisle: aisleId, at: now });
  await run(
    env.DB,
    'UPDATE trips SET check_order=?, seq=?, updated_at=? WHERE id=? AND house_id=?',
    JSON.stringify(order),
    next(),
    now,
    trip.id,
    trip.house_id,
  );
  trip.check_order = JSON.stringify(order);
}

async function loadItem(env: Env, houseId: string, itemId: string, includeDeleted: boolean): Promise<ItemDb | null> {
  return first<ItemDb>(
    env.DB,
    `SELECT * FROM items WHERE id=? AND house_id=?${includeDeleted ? '' : ' AND deleted_at IS NULL'}`,
    itemId,
    houseId,
  );
}

async function loadTrip(env: Env, houseId: string, tripId: string): Promise<TripDb | null> {
  return first<TripDb>(
    env.DB,
    'SELECT * FROM trips WHERE id=? AND house_id=? AND deleted_at IS NULL',
    tripId,
    houseId,
  );
}

function itemLineTyp(item: ItemDb): number {
  if (item.price_typ_minor == null) return 0;
  const basisValue = item.price_basis_value ?? 1;
  const basisUnit = (isUnit(item.price_basis_unit) ? item.price_basis_unit : 'pcs') as Unit;
  const unit = isUnit(item.unit) ? item.unit : null;
  const multiplier = lineMultiplier(
    item.quantity,
    unit,
    { value: basisValue, unit: basisUnit },
    item.price_piece_g,
  );
  return lineValues(item.price_typ_minor, item.price_low_minor, item.price_high_minor, multiplier)?.typ ?? 0;
}

async function finishTrip(
  env: Env,
  house: HouseDb,
  trip: TripDb,
  actor: { userId: string; role: 'owner' | 'member' },
  carryMissing: boolean,
  hlc: string,
  next: () => number,
  now: number,
): Promise<void> {
  const itemsResult = await env.DB.prepare(
    'SELECT * FROM items WHERE house_id=? AND trip_id=? AND deleted_at IS NULL',
  )
    .bind(house.id, trip.id)
    .all<ItemDb>();
  const items = itemsResult.results ?? [];
  let est = 0;
  let actual = 0;
  let bought = 0;
  let missing = 0;
  for (const item of items) {
    const lineTyp = itemLineTyp(item);
    est += lineTyp;
    if (item.status === 'checked') {
      bought++;
      actual += item.price_paid_minor ?? lineTyp;
      const canonical = item.canonical_key ?? canonicalKeyFor(item.name_en ?? item.name);
      await run(
        env.DB,
        `INSERT INTO purchase_history (id, house_id, canonical_key, name, aisle_id, quantity, unit,
           price_paid_minor, price_basis_value, price_basis_unit, currency, currency_exp, bought_at, trip_id, seq)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        ulid(now),
        house.id,
        canonical,
        item.name,
        item.aisle_id,
        item.quantity,
        item.unit,
        item.price_paid_minor,
        item.price_basis_value,
        item.price_basis_unit,
        house.currency,
        house.currency_exp,
        now,
        trip.id,
        next(),
      );
    } else if (item.status === 'not_found') {
      missing++;
      if (carryMissing) {
        await run(
          env.DB,
          `UPDATE items SET status='open', checked_by=NULL, checked_at=NULL, trip_id=NULL, seq=?, updated_at=?
           WHERE id=? AND house_id=?`,
          next(),
          now,
          item.id,
          house.id,
        );
      }
    }
  }

  // F13: learn the store's aisle order from the first check per aisle.
  // Stores created before the layout existed may still hold []; treat that as
  // the default supermarket order instead of silently never learning.
  if (trip.store_id) {
    const store = await first<{ id: string; section_order: string; trips_learned: number; clocks: string }>(
      env.DB,
      'SELECT id, section_order, trips_learned, clocks FROM stores WHERE id=? AND house_id=?',
      trip.store_id,
      house.id,
    );
    if (store) {
      const stored = parseJson<string[]>(store.section_order, []);
      const order = isAislePermutation(stored) ? stored : [...AISLE_IDS];
      const visits = parseJson<Visit[]>(trip.check_order, []);
      const learned = learnSectionOrder(order, visits, store.trips_learned);
      const clocks = parseJson<ClockMap>(store.clocks, {});
      clocks.sectionOrder = hlc;
      await run(
        env.DB,
        `UPDATE stores SET section_order=?, trips_learned=trips_learned+1, last_used_at=?, clocks=?, seq=?, updated_at=?
         WHERE id=? AND house_id=?`,
        JSON.stringify(learned),
        now,
        JSON.stringify(clocks),
        next(),
        now,
        store.id,
        house.id,
      );
    }
  }

  const clocks = parseJson<ClockMap>(trip.clocks, {});
  clocks.status = hlc;
  await run(
    env.DB,
    `UPDATE trips SET status='finished', ended_at=?, est_total_minor=?, actual_total_minor=?,
       items_bought=?, items_missing=?, clocks=?, seq=?, updated_at=? WHERE id=? AND house_id=?`,
    now,
    est,
    actual,
    bought,
    missing,
    JSON.stringify(clocks),
    next(),
    now,
    trip.id,
    house.id,
  );
  void actor;
}

async function applyHousePatch(
  env: Env,
  house: HouseDb,
  data: z.infer<typeof HousePatch>['data'],
  hlc: string,
  next: () => number,
  now: number,
): Promise<void> {
  const clocks = parseJson<ClockMap>(house.clocks, {});
  const sets: Array<[string, string | number | null]> = [];
  const apply = (field: string, column: string, value: string | number | null) => {
    if (!(hlc > (clocks[field] ?? ''))) return;
    clocks[field] = hlc;
    sets.push([column, value]);
  };
  if (data.name !== undefined) apply('name', 'name', data.name);
  if (data.language !== undefined) apply('language', 'language', data.language);
  if (data.profile !== undefined) {
    const merged: HouseProfile = { ...DEFAULT_PROFILE, ...data.profile };
    apply('profile', 'profile_json', JSON.stringify(merged));
  }
  if (data.diet !== undefined) apply('diet', 'diet_json', JSON.stringify(data.diet));
  if (data.settings !== undefined) {
    const merged: HouseSettings = { ...DEFAULT_SETTINGS, ...data.settings };
    apply('settings', 'settings_json', JSON.stringify(merged));
  }
  if (sets.length === 0) return;
  sets.push(['clocks', JSON.stringify(clocks)]);
  sets.push(['seq', next()]);
  sets.push(['updated_at', now]);
  await run(
    env.DB,
    `UPDATE houses SET ${sets.map(([c]) => `${c}=?`).join(', ')} WHERE id=?`,
    ...sets.map(([, v]) => v),
    house.id,
  );
}

/** Applies an AI-produced patch, never overriding a user-set field. */
export async function applyAiPatch(
  env: Env,
  houseId: string,
  item: ItemDb,
  patch: {
    name?: string;
    nameEn?: string;
    canonicalKey?: string;
    quantity?: number | null;
    unit?: string | null;
    note?: string | null;
    aisleId?: string;
    aisleSource?: ItemDb['aisle_source'];
    aisleConf?: number | null;
    importance?: number;
    importanceLevel?: ItemDb['importance_level'];
    importanceSource?: ItemDb['importance_source'];
    priceTypMinor?: number | null;
    priceLowMinor?: number | null;
    priceHighMinor?: number | null;
    priceBasisValue?: number | null;
    priceBasisUnit?: string | null;
    pricePieceG?: number | null;
    priceSource?: ItemDb['price_source'];
    priceConf?: number | null;
    altJson?: string | null;
    dupOf?: string | null;
    photoKey?: string | null;
    photoSource?: ItemDb['photo_source'];
    needsClarification?: boolean;
    dietConflict?: boolean;
    enrichState?: ItemDb['enrich_state'];
    enrichAttempts?: number;
  },
): Promise<number | null> {
  const current = await first<ItemDb>(
    env.DB,
    'SELECT * FROM items WHERE id=? AND house_id=? AND deleted_at IS NULL',
    item.id,
    houseId,
  );
  if (!current) return null;
  const sets: Array<[string, string | number | null]> = [];
  const hlc = serverHlc();
  const clocks = parseJson<ClockMap>(current.clocks, {});
  const aiApply = (field: string, column: string, value: string | number | null) => {
    clocks[field] = hlc;
    sets.push([column, value]);
  };
  if (patch.name !== undefined && current.name_source !== 'user') {
    aiApply('name', 'name', patch.name);
    sets.push(['name_source', 'ai']);
  }
  if (patch.nameEn !== undefined) sets.push(['name_en', patch.nameEn]);
  if (patch.canonicalKey !== undefined) sets.push(['canonical_key', patch.canonicalKey]);
  if (patch.quantity !== undefined && current.quantity == null) {
    aiApply('quantity', 'quantity', patch.quantity);
  }
  if (patch.unit !== undefined && current.unit == null) aiApply('unit', 'unit', patch.unit);
  if (patch.note !== undefined && current.note == null) aiApply('note', 'note', patch.note);
  if (patch.aisleId !== undefined) {
    const overridden = await first<{ aisle_id: string }>(
      env.DB,
      'SELECT aisle_id FROM aisle_feedback WHERE canonical_key=? AND house_id=?',
      patch.canonicalKey ?? current.canonical_key ?? '',
      houseId,
    );
    const chosen = overridden?.aisle_id ?? patch.aisleId;
    if (current.aisle_source !== 'user') {
      aiApply('aisle', 'aisle_id', chosen);
      sets.push(['aisle_source', overridden ? 'crowd' : (patch.aisleSource ?? 'jev')]);
      sets.push(['aisle_conf', patch.aisleConf ?? null]);
    }
  }
  if (patch.importanceLevel !== undefined && current.importance_source !== 'user') {
    aiApply('importance', 'importance_level', patch.importanceLevel);
    sets.push(['importance', patch.importance ?? null]);
    sets.push(['importance_source', patch.importanceSource ?? 'jev']);
  } else if (patch.importance !== undefined && current.importance_source !== 'user') {
    sets.push(['importance', patch.importance]);
  }
  if (patch.priceTypMinor !== undefined && current.price_source !== 'user') {
    aiApply('price', 'price_typ_minor', patch.priceTypMinor);
    sets.push(['price_low_minor', patch.priceLowMinor ?? null]);
    sets.push(['price_high_minor', patch.priceHighMinor ?? null]);
    sets.push(['price_basis_value', patch.priceBasisValue ?? null]);
    sets.push(['price_basis_unit', patch.priceBasisUnit ?? null]);
    sets.push(['price_piece_g', patch.pricePieceG ?? null]);
    sets.push(['price_source', patch.priceSource ?? 'ai']);
    sets.push(['price_conf', patch.priceConf ?? null]);
  }
  if (patch.altJson !== undefined) sets.push(['alt_json', patch.altJson]);
  if (patch.dupOf !== undefined) sets.push(['dup_of', patch.dupOf]);
  if (patch.photoKey !== undefined && current.photo_source !== 'user') {
    aiApply('photo', 'photo_key', patch.photoKey);
    sets.push(['photo_source', patch.photoSource ?? 'catalog']);
  }
  if (patch.needsClarification !== undefined) sets.push(['needs_clarification', patch.needsClarification ? 1 : 0]);
  if (patch.dietConflict !== undefined) sets.push(['diet_conflict', patch.dietConflict ? 1 : 0]);
  if (patch.enrichState !== undefined) sets.push(['enrich_state', patch.enrichState]);
  if (patch.enrichAttempts !== undefined) sets.push(['enrich_attempts', patch.enrichAttempts]);
  const rowSeq = (
    await first<{ seq: number }>(env.DB, 'SELECT seq FROM houses WHERE id=?', houseId)
  )?.seq;
  if (rowSeq == null) return null;
  const newSeq = rowSeq + 1;
  sets.push(['clocks', JSON.stringify(clocks)]);
  sets.push(['seq', newSeq]);
  sets.push(['updated_at', nowMs()]);
  await env.DB.batch([
    env.DB.prepare(
      `UPDATE items SET ${sets.map(([c]) => `${c}=?`).join(', ')} WHERE id=? AND house_id=?`,
    ).bind(...sets.map(([, v]) => v), item.id, houseId),
    env.DB.prepare('UPDATE houses SET seq=?, updated_at=? WHERE id=?').bind(newSeq, nowMs(), houseId),
  ]);
  return newSeq;
}

export function defaultSectionOrder(): string[] {
  return [...AISLE_IDS];
}
