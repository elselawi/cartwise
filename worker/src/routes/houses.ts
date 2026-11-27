import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson, IdSchema } from '../lib/validate';
import { all, first, parseJson, run } from '../lib/db';
import { ulid, newInviteCode, inviteHash, formatInviteCode, normalizeInviteCode } from '../lib/ids';
import { badRequest, conflict, forbidden, notFound } from '../lib/errors';
import { serverHlc } from '../domain/hlc';
import { nowMs } from '../lib/time';
import { DEFAULT_PROFILE, DEFAULT_SETTINGS, type HouseDb, type HouseProfile, type HouseSettings, type UserRow } from '../domain/types';
import { DEFAULT_SECTION_ORDER } from '../domain/aisles.g';
import { serializeHouse } from '../domain/sync';
import { requireOwner } from '../middleware/houseAccess';
import { rateLimit, clientIp } from '../middleware/rateLimit';
import { audit } from '../lib/audit';
import { notifyHouse } from '../lib/realtime';
import { inviteEmail, sendMail } from '../lib/mailer';
import { background } from '../lib/background';
import { logger } from '../lib/logger';

export const houseRoutes = new Hono<AppEnv>();

const CreateHouse = z.object({
  name: z.string().trim().min(1).max(60),
  countryCode: z.string().length(2).transform((s) => s.toUpperCase()),
  cityGeonameId: z.number().int().positive(),
  language: z.enum(['en', 'ar']).optional(),
  profile: z
    .object({
      adults: z.number().int().min(0).max(20),
      children: z.number().int().min(0).max(20),
      babies: z.number().int().min(0).max(20),
      pets: z.number().int().min(0).max(20),
    })
    .optional(),
  diet: z.array(z.string().max(40)).max(20).optional(),
});

const JoinBody = z.object({ code: z.string().min(1).max(20) });

const PatchHouse = z.object({
  name: z.string().trim().min(1).max(60).optional(),
  language: z.enum(['en', 'ar']).optional(),
  profile: z
    .object({
      adults: z.number().int().min(0).max(20),
      children: z.number().int().min(0).max(20),
      babies: z.number().int().min(0).max(20),
      pets: z.number().int().min(0).max(20),
    })
    .optional(),
  diet: z.array(z.string().max(40)).max(20).optional(),
  settings: z
    .object({
      photos: z.boolean().optional(),
      prices: z.boolean().optional(),
      altHints: z.boolean().optional(),
      aiAutocomplete: z.boolean().optional(),
      tripBudgetMinor: z.number().int().min(0).max(1_000_000_000_000).nullable().optional(),
    })
    .optional(),
});

const LocationBody = z.object({
  countryCode: z.string().length(2).transform((s) => s.toUpperCase()),
  cityGeonameId: z.number().int().positive(),
});

const DeleteHouse = z.object({ confirmName: z.string().max(80) });

const TransferBody = z.object({ toUserId: IdSchema });

async function inviteLink(env: AppEnv['Bindings'], code: string): Promise<string> {
  return `${env.PUBLIC_ORIGIN}/join/${code.replace(/-/g, '')}`;
}

async function houseMembers(env: AppEnv['Bindings'], houseId: string) {
  const rows = await all<{
    user_id: string;
    role: 'owner' | 'member';
    joined_at: number;
    display_name: string;
    color: string;
  }>(
    env.DB,
    `SELECT hm.user_id, hm.role, hm.joined_at, u.display_name, u.color
     FROM house_members hm JOIN users u ON u.id = hm.user_id
     WHERE hm.house_id=? AND hm.removed_at IS NULL ORDER BY hm.joined_at`,
    houseId,
  );
  return rows.map((r) => ({
    userId: r.user_id,
    role: r.role,
    joinedAt: r.joined_at,
    displayName: r.display_name,
    color: r.color,
  }));
}

async function findInvite(env: AppEnv['Bindings'], rawCode: string) {
  const normalized = normalizeInviteCode(rawCode);
  if (!normalized) throw badRequest('Enter a valid invite code');
  const hash = inviteHash(env.JOIN_PEPPER, normalized);
  const invite = await first<{
    code_hash: string;
    house_id: string;
    expires_at: number;
    max_uses: number;
    uses: number;
    revoked_at: number | null;
  }>(env.DB, 'SELECT * FROM house_invites WHERE code_hash=?', hash);
  if (!invite || invite.revoked_at || invite.expires_at < nowMs() || invite.uses >= invite.max_uses) {
    throw notFound('This invite code is not valid any more');
  }
  return invite;
}

houseRoutes.post('/', async (c) => {
  await rateLimit(c, 'general', c.get('userId'));
  const body = await readJson(c, CreateHouse);
  const userId = c.get('userId');
  const membershipCount = await first<{ n: number }>(
    c.env.DB,
    'SELECT COUNT(*) AS n FROM house_members WHERE user_id=? AND removed_at IS NULL',
    userId,
  );
  if ((membershipCount?.n ?? 0) >= 5) {
    return c.json({ error: { code: 'limit_houses', message: 'You can join up to 5 houses' } }, 422);
  }
  const country = await first<{
    iso2: string;
    currency: string;
    currency_exp: number;
    languages: string;
    timezone: string;
  }>(c.env.DB, 'SELECT * FROM countries WHERE iso2=?', body.countryCode);
  if (!country) throw badRequest('Choose a country');
  const city = await first<{ geoname_id: number; name: string; timezone: string | null }>(
    c.env.DB,
    'SELECT * FROM cities WHERE geoname_id=? AND country_iso2=?',
    body.cityGeonameId,
    body.countryCode,
  );
  if (!city) throw badRequest('Choose a city in that country');
  const languages = parseJson<string[]>(country.languages, ['en']);
  const language = body.language ?? (languages[0] === 'ar' ? 'ar' : 'en');
  const now = nowMs();
  const houseId = ulid(now);
  const listId = ulid(now);
  const storeId = ulid(now);
  const profile: HouseProfile = { ...DEFAULT_PROFILE, ...(body.profile ?? {}) };
  const diet = body.diet ?? [];
  const settings: HouseSettings = { ...DEFAULT_SETTINGS };
  const code = newInviteCode();
  const codeHash = inviteHash(c.env.JOIN_PEPPER, code);
  const listName = language === 'ar' ? 'بقالة' : 'Groceries';
  const storeName = language === 'ar' ? 'سوقي' : 'My supermarket';
  await c.env.DB.batch([
    c.env.DB.prepare(
      `INSERT INTO houses (id, name, owner_id, country_code, city_geoname_id, city_name, currency, currency_exp,
         language, timezone, profile_json, diet_json, settings_json, ai_state, seq, clocks, created_at, updated_at, last_active_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'no_key', 3, '{}', ?, ?, ?)`,
    ).bind(
      houseId,
      body.name,
      userId,
      body.countryCode,
      city.geoname_id,
      city.name,
      country.currency,
      country.currency_exp,
      language,
      city.timezone ?? country.timezone,
      JSON.stringify(profile),
      JSON.stringify(diet),
      JSON.stringify(settings),
      now,
      now,
      now,
    ),
    c.env.DB.prepare(
      `INSERT INTO house_members (house_id, user_id, role, joined_at, seq, clocks)
       VALUES (?, ?, 'owner', ?, 1, '{}')`,
    ).bind(houseId, userId, now),
    c.env.DB.prepare(
      `INSERT INTO lists (id, house_id, name, emoji, sort, clocks, seq, created_at, updated_at)
       VALUES (?, ?, ?, '🛒', 0, ?, 2, ?, ?)`,
    ).bind(listId, houseId, listName, JSON.stringify({ name: serverHlc(), created: serverHlc() }), now, now),
    c.env.DB.prepare(
      `INSERT INTO stores (id, house_id, name, section_order, clocks, seq, created_at, updated_at)
       VALUES (?, ?, ?, ?, ?, 3, ?, ?)`,
    ).bind(
      storeId,
      houseId,
      storeName,
      JSON.stringify([...DEFAULT_SECTION_ORDER]),
      JSON.stringify({ name: serverHlc(), sectionOrder: serverHlc(), created: serverHlc() }),
      now,
      now,
    ),
    c.env.DB.prepare(
      `INSERT INTO house_invites (code_hash, house_id, created_by, expires_at, max_uses, uses, created_at)
       VALUES (?, ?, ?, ?, 10, 0, ?)`,
    ).bind(codeHash, houseId, userId, now + 7 * 86_400_000, now),
  ]);
  const house = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', houseId);
  const list = await first(c.env.DB, 'SELECT * FROM lists WHERE id=?', listId);
  const store = await first(c.env.DB, 'SELECT * FROM stores WHERE id=?', storeId);
  await audit(c.env, houseId, userId, 'house_created', {});
  return c.json(
    {
      house: serializeHouse(house!),
      inviteCode: formatInviteCode(code),
      inviteLink: await inviteLink(c.env, code),
      list,
      store,
    },
    201,
  );
});

houseRoutes.get('/join-preview', async (c) => {
  await rateLimit(c, 'join', `${c.get('userId')}:${clientIp(c)}`);
  const code = c.req.query('code') ?? '';
  const invite = await findInvite(c.env, code);
  const house = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=? AND deleted_at IS NULL', invite.house_id);
  if (!house) throw notFound();
  const owner = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE id=?', house.owner_id);
  const count = await first<{ n: number }>(
    c.env.DB,
    'SELECT COUNT(*) AS n FROM house_members WHERE house_id=? AND removed_at IS NULL',
    house.id,
  );
  return c.json({ houseName: house.name, ownerName: owner?.display_name ?? '', memberCount: count?.n ?? 1 });
});

houseRoutes.post('/join', async (c) => {
  await rateLimit(c, 'join', `${c.get('userId')}:${clientIp(c)}`);
  const body = await readJson(c, JoinBody);
  const userId = c.get('userId');
  const invite = await findInvite(c.env, body.code);
  const house = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=? AND deleted_at IS NULL', invite.house_id);
  if (!house) throw notFound();
  const existing = await first<{ removed_at: number | null }>(
    c.env.DB,
    'SELECT removed_at FROM house_members WHERE house_id=? AND user_id=?',
    house.id,
    userId,
  );
  if (existing && !existing.removed_at) return c.json({ house: serializeHouse(house) });
  const membershipCount = await first<{ n: number }>(
    c.env.DB,
    'SELECT COUNT(*) AS n FROM house_members WHERE user_id=? AND removed_at IS NULL',
    userId,
  );
  if ((membershipCount?.n ?? 0) >= 5) {
    return c.json({ error: { code: 'limit_houses', message: 'You can join up to 5 houses' } }, 422);
  }
  const count = await first<{ n: number }>(
    c.env.DB,
    'SELECT COUNT(*) AS n FROM house_members WHERE house_id=? AND removed_at IS NULL',
    house.id,
  );
  if ((count?.n ?? 0) >= 10) {
    return c.json({ error: { code: 'limit_members', message: 'This house already has 10 members' } }, 422);
  }
  const now = nowMs();
  const seq = house.seq + 1;
  await c.env.DB.batch([
    c.env.DB.prepare(
      `INSERT INTO house_members (house_id, user_id, role, joined_at, seq, clocks)
       VALUES (?, ?, 'member', ?, ?, '{}')
       ON CONFLICT(house_id, user_id) DO UPDATE SET removed_at=NULL, role='member', joined_at=excluded.joined_at, seq=excluded.seq`,
    ).bind(house.id, userId, now, seq),
    c.env.DB.prepare('UPDATE houses SET seq=?, updated_at=?, last_active_at=? WHERE id=?').bind(
      seq,
      now,
      now,
      house.id,
    ),
    c.env.DB.prepare('UPDATE house_invites SET uses=uses+1 WHERE code_hash=?').bind(invite.code_hash),
  ]);
  await audit(c.env, house.id, userId, 'member_joined', {});
  await notifyHouse(c.env, house.id, { seq });
  const updated = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', house.id);
  return c.json({ house: serializeHouse(updated!) });
});

houseRoutes.get('/:hid', async (c) => {
  requireMemberOrOwner(c.get('role'), c.get('userId'), c.get('house'));
  const house = c.get('house');
  return c.json({ house: serializeHouse(house), members: await houseMembers(c.env, house.id) });
});

function requireMemberOrOwner(_role: string, _userId: string, _house: HouseDb): void {
  // Membership is already enforced by houseAccess (404 for non-members).
}

houseRoutes.patch('/:hid', async (c) => {
  requireOwner(c);
  const body = await readJson(c, PatchHouse);
  const house = c.get('house');
  const clocks = parseJson<Record<string, string>>(house.clocks, {});
  const hlc = serverHlc();
  const sets: Array<[string, string | number | null]> = [];
  const apply = (field: string, column: string, value: string | number | null) => {
    if (!(hlc > (clocks[field] ?? ''))) return;
    clocks[field] = hlc;
    sets.push([column, value]);
  };
  if (body.name !== undefined) apply('name', 'name', body.name);
  if (body.language !== undefined) apply('language', 'language', body.language);
  if (body.profile !== undefined) {
    apply('profile', 'profile_json', JSON.stringify({ ...DEFAULT_PROFILE, ...body.profile }));
  }
  if (body.diet !== undefined) apply('diet', 'diet_json', JSON.stringify(body.diet));
  if (body.settings !== undefined) {
    const current = parseJson<HouseSettings>(house.settings_json, DEFAULT_SETTINGS);
    apply('settings', 'settings_json', JSON.stringify({ ...current, ...body.settings }));
  }
  if (sets.length > 0) {
    const seq = house.seq + 1;
    sets.push(['clocks', JSON.stringify(clocks)]);
    sets.push(['seq', seq]);
    sets.push(['updated_at', nowMs()]);
    await run(
      c.env.DB,
      `UPDATE houses SET ${sets.map(([col]) => `${col}=?`).join(', ')} WHERE id=?`,
      ...sets.map(([, v]) => v),
      house.id,
    );
    await notifyHouse(c.env, house.id, { seq });
  }
  const updated = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', house.id);
  return c.json({ house: serializeHouse(updated!) });
});

houseRoutes.post('/:hid/location', async (c) => {
  requireOwner(c);
  const body = await readJson(c, LocationBody);
  const house = c.get('house');
  const country = await first<{ currency: string; currency_exp: number; timezone: string; languages: string }>(
    c.env.DB,
    'SELECT * FROM countries WHERE iso2=?',
    body.countryCode,
  );
  if (!country) throw badRequest('Choose a country');
  const city = await first<{ geoname_id: number; name: string; timezone: string | null }>(
    c.env.DB,
    'SELECT * FROM cities WHERE geoname_id=? AND country_iso2=?',
    body.cityGeonameId,
    body.countryCode,
  );
  if (!city) throw badRequest('Choose a city in that country');
  const seq = house.seq + 1;
  await run(
    c.env.DB,
    `UPDATE houses SET country_code=?, city_geoname_id=?, city_name=?, currency=?, currency_exp=?, timezone=?,
       seq=?, updated_at=? WHERE id=?`,
    body.countryCode,
    city.geoname_id,
    city.name,
    country.currency,
    country.currency_exp,
    city.timezone ?? country.timezone,
    seq,
    nowMs(),
    house.id,
  );
  // AI-priced rows must not be reinterpreted in the new currency.
  const items = await all<{ id: string }>(
    c.env.DB,
    `SELECT id FROM items WHERE house_id=? AND deleted_at IS NULL AND price_source='ai' LIMIT 200`,
    house.id,
  );
  for (const item of items) {
    await run(
      c.env.DB,
      `UPDATE items SET price_typ_minor=NULL, price_low_minor=NULL, price_high_minor=NULL, enrich_state='pending'
       WHERE id=? AND house_id=?`,
      item.id,
      house.id,
    );
    try {
      await c.env.ENRICH_Q.send({ kind: 'enrich', houseId: house.id, itemId: item.id, reason: 'location' });
    } catch {
      // queue retry handled by cron
    }
  }
  await audit(c.env, house.id, c.get('userId'), 'location_changed', {
    countryCode: body.countryCode,
    cityGeonameId: city.geoname_id,
  });
  await notifyHouse(c.env, house.id, { seq });
  const updated = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', house.id);
  return c.json({ house: serializeHouse(updated!) });
});

houseRoutes.delete('/:hid', async (c) => {
  requireOwner(c);
  const body = await readJson(c, DeleteHouse);
  const house = c.get('house');
  if (body.confirmName !== house.name) throw badRequest('Type the house name to confirm');
  const keys = await all<{ photo_key: string }>(
    c.env.DB,
    `SELECT photo_key FROM items WHERE house_id=? AND photo_source='user' AND photo_key IS NOT NULL`,
    house.id,
  );
  for (const key of keys) {
    try {
      await c.env.MEDIA.delete(key.photo_key);
    } catch {
      // best effort
    }
  }
  await audit(c.env, house.id, c.get('userId'), 'house_deleted', { name: house.name });
  await run(c.env.DB, 'DELETE FROM houses WHERE id=?', house.id);
  await notifyHouse(c.env, house.id, { seq: house.seq + 1 });
  return c.body(null, 204);
});

houseRoutes.get('/:hid/invites', async (c) => {
  requireOwner(c);
  const house = c.get('house');
  const rows = await all<{ expires_at: number; max_uses: number; uses: number; created_at: number }>(
    c.env.DB,
    `SELECT expires_at, max_uses, uses, created_at FROM house_invites
     WHERE house_id=? AND revoked_at IS NULL AND expires_at>? ORDER BY created_at DESC`,
    house.id,
    nowMs(),
  );
  return c.json({
    invites: rows.map((r) => ({
      expiresAt: r.expires_at,
      maxUses: r.max_uses,
      uses: r.uses,
      createdAt: r.created_at,
    })),
  });
});

houseRoutes.post('/:hid/invites', async (c) => {
  requireOwner(c);
  const house = c.get('house');
  const now = nowMs();
  const code = newInviteCode();
  const hash = inviteHash(c.env.JOIN_PEPPER, code);
  await c.env.DB.batch([
    c.env.DB.prepare('UPDATE house_invites SET revoked_at=? WHERE house_id=? AND revoked_at IS NULL').bind(now, house.id),
    c.env.DB.prepare(
      `INSERT INTO house_invites (code_hash, house_id, created_by, expires_at, max_uses, uses, created_at)
       VALUES (?, ?, ?, ?, 10, 0, ?)`,
    ).bind(hash, house.id, c.get('userId'), now + 7 * 86_400_000, now),
  ]);
  await audit(c.env, house.id, c.get('userId'), 'invite_regenerated', {});
  return c.json({
    code: formatInviteCode(code),
    expiresAt: now + 7 * 86_400_000,
    link: await inviteLink(c.env, code),
  });
});

houseRoutes.delete('/:hid/members/:uid', async (c) => {
  const house = c.get('house');
  const target = c.req.param('uid');
  const self = target === c.get('userId');
  const role = c.get('role');
  if (!self && role !== 'owner') throw forbidden('Only the owner can remove members');
  if (self && role === 'owner') throw conflict('Transfer ownership before leaving this house');
  const membership = await first<{ user_id: string }>(
    c.env.DB,
    'SELECT user_id FROM house_members WHERE house_id=? AND user_id=? AND removed_at IS NULL',
    house.id,
    target,
  );
  if (!membership) throw notFound('Member not found');
  const seq = house.seq + 1;
  await c.env.DB.batch([
    c.env.DB.prepare('UPDATE house_members SET removed_at=?, seq=? WHERE house_id=? AND user_id=?').bind(
      nowMs(),
      seq,
      house.id,
      target,
    ),
    c.env.DB.prepare('UPDATE houses SET seq=?, updated_at=? WHERE id=?').bind(seq, nowMs(), house.id),
  ]);
  await audit(c.env, house.id, c.get('userId'), 'member_removed', { target });
  await notifyHouse(c.env, house.id, { seq });
  return c.body(null, 204);
});

houseRoutes.post('/:hid/transfer', async (c) => {
  requireOwner(c);
  const body = await readJson(c, TransferBody);
  const house = c.get('house');
  if (body.toUserId === c.get('userId')) throw badRequest('You already own this house');
  const target = await first<{ user_id: string; display_name: string }>(
    c.env.DB,
    `SELECT hm.user_id, u.display_name FROM house_members hm JOIN users u ON u.id=hm.user_id
     WHERE hm.house_id=? AND hm.user_id=? AND hm.removed_at IS NULL`,
    house.id,
    body.toUserId,
  );
  if (!target) throw notFound('Member not found');
  const now = nowMs();
  const seq = house.seq + 1;
  await c.env.DB.batch([
    c.env.DB.prepare('UPDATE houses SET owner_id=?, seq=?, updated_at=? WHERE id=?').bind(
      target.user_id,
      seq,
      now,
      house.id,
    ),
    c.env.DB.prepare(`UPDATE house_members SET role='owner', seq=? WHERE house_id=? AND user_id=?`).bind(
      seq,
      house.id,
      target.user_id,
    ),
    c.env.DB.prepare(`UPDATE house_members SET role='member', seq=? WHERE house_id=? AND user_id=?`).bind(
      seq,
      house.id,
      c.get('userId'),
    ),
  ]);
  await audit(c.env, house.id, c.get('userId'), 'ownership_transferred', { to: target.user_id });
  await notifyHouse(c.env, house.id, { seq });
  const updated = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', house.id);
  return c.json({ house: serializeHouse(updated!) });
});

houseRoutes.get('/:hid/export', async (c) => {
  const house = c.get('house');
  const format = c.req.query('format') === 'csv' ? 'csv' : 'json';
  const items = await all<Record<string, unknown>>(
    c.env.DB,
    'SELECT * FROM items WHERE house_id=? AND deleted_at IS NULL ORDER BY created_at',
    house.id,
  );
  if (format === 'csv') {
    const columns = ['id', 'name', 'raw_text', 'aisle_id', 'quantity', 'unit', 'status', 'price_paid_minor', 'created_at'];
    const lines = [columns.join(',')];
    for (const item of items) {
      lines.push(
        columns
          .map((col) => {
            const value = item[col];
            if (value == null) return '';
            const text = String(value).replace(/"/g, '""');
            return /[",\n]/.test(text) ? `"${text}"` : text;
          })
          .join(','),
      );
    }
    c.header('content-type', 'text/csv; charset=utf-8');
    c.header('content-disposition', `attachment; filename="cartwise-${house.id}.csv"`);
    return c.body(lines.join('\n'));
  }
  const [lists, stores, trips, history, members] = await Promise.all([
    all(c.env.DB, 'SELECT * FROM lists WHERE house_id=? AND deleted_at IS NULL', house.id),
    all(c.env.DB, 'SELECT * FROM stores WHERE house_id=? AND deleted_at IS NULL', house.id),
    all(c.env.DB, 'SELECT * FROM trips WHERE house_id=? AND deleted_at IS NULL', house.id),
    all(c.env.DB, 'SELECT * FROM purchase_history WHERE house_id=?', house.id),
    houseMembers(c.env, house.id),
  ]);
  c.header('content-disposition', `attachment; filename="cartwise-${house.id}.json"`);
  return c.json({
    exportedAt: new Date().toISOString(),
    house: serializeHouse(house),
    members,
    lists,
    stores,
    items,
    trips,
    purchaseHistory: history,
  });
});

/** Sends an invitation email to an existing member. */
houseRoutes.post('/:hid/invite-email', async (c) => {
  requireOwner(c);
  const body = await readJson(
    c,
    z.object({ email: z.string().email().max(254), code: z.string().min(1).max(20) }),
  );
  const house = c.get('house');
  const user = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE email=? COLLATE NOCASE', body.email);
  if (user) {
    background(
      c,
      sendMail(c.env, {
        ...inviteEmail(c.env, house.name, c.get('userEmail'), body.code),
        to: body.email,
      }),
    );
  }
  logger.info('invite.email', { houseId: house.id });
  return c.json({ status: 'accepted' }, 202);
});
