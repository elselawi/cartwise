import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { applyMutations, MutationSchema, type Mutation, type Rejected } from '../domain/mutations';
import { collectChanges } from '../domain/sync';
import { conflict, HttpError, unauthorized } from '../lib/errors';
import { loadAiConfig } from '../ai/config';
import { notifyHouse } from '../lib/realtime';
import { randomToken } from '../lib/ids';
import { first } from '../lib/db';
import type { HouseDb } from '../domain/types';
import { logger } from '../lib/logger';

export const syncRoutes = new Hono<AppEnv>();

const SyncBody = z.object({
  cursor: z.union([z.string().max(20), z.number().int().min(0)]).nullable(),
  schema: z.number().int().min(0).max(1000).optional(),
  mutations: z.array(z.unknown()).max(200),
});

syncRoutes.post('/:hid/sync', async (c) => {
  const body = await readJson(c, SyncBody);
  const house = c.get('house');
  const schema = body.schema ?? 1;
  if (schema < 1) {
    throw conflict('This app version is too old for the server data model', { reason: 'resync_required' });
  }
  const cursor = body.cursor === null ? null : Number(body.cursor);
  if (cursor !== null && (!Number.isFinite(cursor) || cursor < 0)) {
    throw new HttpError(422, 'validation', 'Invalid cursor');
  }
  if (cursor !== null && cursor > house.seq) {
    throw conflict('The local cursor is ahead of the server; a full resync is required', {
      reason: 'resync_required',
    });
  }

  const mutations: Mutation[] = [];
  const rejected: Rejected[] = [];
  body.mutations.forEach((raw, index) => {
    const parsed = MutationSchema.safeParse(raw);
    if (parsed.success) {
      mutations.push(parsed.data);
    } else {
      const id =
        raw && typeof raw === 'object' && 'id' in raw ? String((raw as { id: unknown }).id).slice(0, 64) : `#${index}`;
      rejected.push({ id, code: 'validation', message: parsed.error.issues[0]?.message ?? 'Invalid mutation' });
    }
  });

  const config = await loadAiConfig(c.env);
  const result = await applyMutations(
    c.env,
    house,
    { userId: c.get('userId'), role: c.get('role') },
    mutations,
  );

  if (result.enrichIds.length > 0) {
    for (const itemId of result.enrichIds) {
      try {
        await c.env.ENRICH_Q.send({ kind: 'enrich', houseId: house.id, itemId, reason: 'create' });
      } catch (e) {
        logger.warn('sync.enqueue_failed', { houseId: house.id, itemId, error: (e as Error).message });
      }
    }
  }

  const limit = config.limits.changedRowsPerSync || 500;
  const full = cursor === null;
  const updatedHouse = (await first<HouseDb>(c.env.DB, 'SELECT * FROM houses WHERE id=?', house.id)) ?? house;
  const changes = await collectChanges(
    c.env,
    updatedHouse,
    full ? 0 : cursor,
    result.seq,
    limit,
    full,
  );
  await notifyHouse(c.env, house.id, { seq: result.seq });
  return c.json({
    cursor: changes.cursor,
    hasMore: changes.hasMore,
    applied: result.applied,
    rejected: [...rejected, ...result.rejected],
    changes: changes.changes,
  });
});

syncRoutes.post('/:hid/ws-ticket', async (c) => {
  const house = c.get('house');
  const ticket = randomToken(24);
  await c.env.CACHE.put(
    `ws:${ticket}`,
    JSON.stringify({ houseId: house.id, userId: c.get('userId') }),
    { expirationTtl: 60 },
  );
  return c.json({ ticket });
});

syncRoutes.get('/:hid/ws', async (c) => {
  const ticket = c.req.query('ticket');
  if (!ticket) throw unauthorized('Missing WebSocket ticket');
  const raw = await c.env.CACHE.get(`ws:${ticket}`);
  if (!raw) throw unauthorized('This WebSocket ticket is invalid or expired');
  await c.env.CACHE.delete(`ws:${ticket}`);
  let record: { houseId: string; userId: string };
  try {
    record = JSON.parse(raw) as { houseId: string; userId: string };
  } catch {
    throw unauthorized();
  }
  const house = await first<HouseDb>(
    c.env.DB,
    'SELECT * FROM houses WHERE id=? AND deleted_at IS NULL',
    record.houseId,
  );
  if (!house || house.id !== c.req.param('hid')) throw unauthorized();
  if ((c.req.header('upgrade') ?? '').toLowerCase() !== 'websocket') {
    return c.json({ error: { code: 'upgrade_required', message: 'Expected a WebSocket upgrade' } }, 426);
  }
  const member = await first<{ user_id: string }>(
    c.env.DB,
    'SELECT user_id FROM house_members WHERE house_id=? AND user_id=? AND removed_at IS NULL',
    house.id,
    record.userId,
  );
  if (!member) throw unauthorized();
  const stub = c.env.HOUSE_ROOM.get(c.env.HOUSE_ROOM.idFromName(house.id));
  const headers = new Headers(c.req.raw.headers);
  headers.set('x-user-id', record.userId);
  headers.set('x-house-id', house.id);
  headers.delete('authorization');
  const request = new Request('https://house-room/connect', { method: 'GET', headers });
  return stub.fetch(request);
});
