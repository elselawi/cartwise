import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson, DisplayNameSchema, PasswordSchema } from '../lib/validate';
import { all, first, run } from '../lib/db';
import { hashPassword, verifyPassword } from '../lib/crypto';
import { unauthorized, conflict } from '../lib/errors';
import { nowMs } from '../lib/time';
import { ulid } from '../lib/ids';
import { publicUser } from './auth';
import type { HouseDb, UserRow } from '../domain/types';
import { logger } from '../lib/logger';

export const meRoutes = new Hono<AppEnv>();

const PatchMe = z.object({
  displayName: DisplayNameSchema.optional(),
  locale: z.enum(['en', 'ar']).optional(),
});
const ChangePassword = z.object({
  current: z.string().min(1).max(200),
  new: PasswordSchema,
});

meRoutes.get('/', async (c) => {
  const user = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE id=?', c.get('userId'));
  if (!user) throw unauthorized();
  const houses = await all<{ id: string; name: string; role: 'owner' | 'member' }>(
    c.env.DB,
    `SELECT h.id, h.name, hm.role FROM house_members hm JOIN houses h ON h.id = hm.house_id
     WHERE hm.user_id=? AND hm.removed_at IS NULL AND h.deleted_at IS NULL
     ORDER BY hm.joined_at`,
    user.id,
  );
  return c.json({ user: publicUser(user), houses });
});

meRoutes.patch('/', async (c) => {
  const body = await readJson(c, PatchMe);
  const sets: string[] = [];
  const values: Array<string | number | null> = [];
  if (body.displayName !== undefined) {
    sets.push('display_name=?');
    values.push(body.displayName);
  }
  if (body.locale !== undefined) {
    sets.push('locale=?');
    values.push(body.locale);
  }
  if (sets.length > 0) {
    await run(c.env.DB, `UPDATE users SET ${sets.join(', ')} WHERE id=?`, ...values, c.get('userId'));
  }
  const user = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE id=?', c.get('userId'));
  if (!user) throw unauthorized();
  return c.json({ user: publicUser(user) });
});

meRoutes.post('/password', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Password accounts are not available. Sign in with Google.',
        },
      },
      410,
    );
  }
  const body = await readJson(c, ChangePassword);
  const user = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE id=?', c.get('userId'));
  if (!user || !(await verifyPassword(user.password_hash, body.current))) {
    return c.json({ error: { code: 'validation', message: 'Current password is incorrect' } }, 422);
  }
  const n = c.env.SCRYPT_N ? Number(c.env.SCRYPT_N) : undefined;
  const hash = await hashPassword(body.new, n);
  await run(c.env.DB, 'UPDATE users SET password_hash=? WHERE id=?', hash, user.id);
  await run(c.env.DB, 'DELETE FROM sessions WHERE user_id=? AND id<>?', user.id, c.get('sessionId'));
  return c.body(null, 204);
});

meRoutes.get('/sessions', async (c) => {
  const rows = await all<{
    id: string;
    device_label: string | null;
    platform: string | null;
    created_at: number;
    last_used_at: number;
    expires_at: number;
  }>(
    c.env.DB,
    `SELECT id, device_label, platform, created_at, last_used_at, expires_at
     FROM sessions WHERE user_id=? AND expires_at>? ORDER BY last_used_at DESC`,
    c.get('userId'),
    nowMs(),
  );
  return c.json({
    sessions: rows.map((s) => ({
      id: s.id,
      deviceLabel: s.device_label,
      platform: s.platform,
      createdAt: s.created_at,
      lastUsedAt: s.last_used_at,
      expiresAt: s.expires_at,
      current: s.id === c.get('sessionId'),
    })),
  });
});

meRoutes.delete('/sessions/:sid', async (c) => {
  const sid = c.req.param('sid');
  const row = await first<{ id: string }>(
    c.env.DB,
    'SELECT id FROM sessions WHERE id=? AND user_id=?',
    sid,
    c.get('userId'),
  );
  if (!row) return c.json({ error: { code: 'not_found', message: 'Session not found' } }, 404);
  await run(c.env.DB, 'DELETE FROM sessions WHERE id=?', row.id);
  return c.body(null, 204);
});

meRoutes.get('/export', async (c) => {
  const user = await first<UserRow>(c.env.DB, 'SELECT * FROM users WHERE id=?', c.get('userId'));
  if (!user) throw unauthorized();
  const memberships = await all<{ house_id: string; role: string }>(
    c.env.DB,
    'SELECT house_id, role FROM house_members WHERE user_id=? AND removed_at IS NULL',
    user.id,
  );
  const houses = [];
  for (const m of memberships) {
    const house = await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', m.house_id);
    if (!house) continue;
    houses.push({
      role: m.role,
      house: {
        id: house.id,
        name: house.name,
        countryCode: house.country_code,
        cityName: house.city_name,
        currency: house.currency,
        language: house.language,
        createdAt: house.created_at,
      },
      lists: await all(c.env.DB, 'SELECT * FROM lists WHERE house_id=?', house.id),
      stores: await all(c.env.DB, 'SELECT * FROM stores WHERE house_id=?', house.id),
      items: await all(c.env.DB, 'SELECT * FROM items WHERE house_id=?', house.id),
      trips: await all(c.env.DB, 'SELECT * FROM trips WHERE house_id=?', house.id),
      purchaseHistory: await all(c.env.DB, 'SELECT * FROM purchase_history WHERE house_id=?', house.id),
    });
  }
  const payload = {
    exportedAt: new Date().toISOString(),
    user: publicUser(user),
    houses,
    aiUsage: await all(
      c.env.DB,
      `SELECT house_id AS houseId, feature, SUM(cost_usd_micros) AS costUsdMicros, COUNT(*) AS calls
       FROM ai_usage WHERE user_id=? GROUP BY house_id, feature`,
      user.id,
    ),
  };
  c.header('content-disposition', `attachment; filename="cartwise-export-${user.id}.json"`);
  return c.json(payload);
});

meRoutes.delete('/', async (c) => {
  const userId = c.get('userId');
  const owned = await all<{ id: string; owner_id: string }>(
    c.env.DB,
    `SELECT h.id, h.owner_id FROM houses h JOIN house_members hm ON hm.house_id=h.id
     WHERE hm.user_id=? AND hm.removed_at IS NULL AND h.deleted_at IS NULL`,
    userId,
  );
  const ownedWithOthers: string[] = [];
  for (const h of owned) {
    if (h.owner_id !== userId) continue;
    const others = await first<{ n: number }>(
      c.env.DB,
      'SELECT COUNT(*) AS n FROM house_members WHERE house_id=? AND user_id<>? AND removed_at IS NULL',
      h.id,
      userId,
    );
    if ((others?.n ?? 0) > 0) ownedWithOthers.push(h.id);
  }
  if (ownedWithOthers.length > 0) {
    throw conflict('Transfer ownership of your houses before deleting your account', {
      houseIds: ownedWithOthers,
    });
  }
  for (const h of owned) {
    if (h.owner_id !== userId) continue;
    const keys = await all<{ photo_key: string }>(
      c.env.DB,
      `SELECT photo_key FROM items WHERE house_id=? AND photo_source='user' AND photo_key IS NOT NULL`,
      h.id,
    );
    for (const key of keys) {
      try {
        await c.env.MEDIA.delete(key.photo_key);
      } catch {
        // best effort
      }
    }
    await run(c.env.DB, 'DELETE FROM houses WHERE id=?', h.id);
  }
  // Leave houses owned by someone else.
  const memberships = await all<{ house_id: string }>(
    c.env.DB,
    'SELECT house_id FROM house_members WHERE user_id=? AND removed_at IS NULL',
    userId,
  );
  for (const m of memberships) {
    const house = await first<{ seq: number }>(c.env.DB, 'SELECT seq FROM houses WHERE id=?', m.house_id);
    const seq = (house?.seq ?? 0) + 1;
    await run(
      c.env.DB,
      'UPDATE house_members SET removed_at=?, seq=? WHERE house_id=? AND user_id=?',
      nowMs(),
      seq,
      m.house_id,
      userId,
    );
    await run(c.env.DB, 'UPDATE houses SET seq=?, updated_at=? WHERE id=?', seq, nowMs(), m.house_id);
  }
  await run(c.env.DB, 'DELETE FROM sessions WHERE user_id=?', userId);
  const anonymized = `deleted-${userId}@deleted.invalid`;
  await run(
    c.env.DB,
    `UPDATE users SET email=?, display_name='Deleted user', password_hash='deleted', deleted_at=?, email_verified_at=NULL, google_sub=NULL WHERE id=?`,
    anonymized,
    nowMs(),
    userId,
  );
  await run(
    c.env.DB,
    'INSERT INTO audit_events (id, house_id, actor_user_id, kind, payload_json, created_at) VALUES (?, NULL, ?, ?, ?, ?)',
    ulid(),
    userId,
    'account_deleted',
    '{}',
    nowMs(),
  );
  logger.info('account.deleted', { userId });
  return c.body(null, 204);
});
