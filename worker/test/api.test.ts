import { beforeAll, describe, expect, it, vi } from 'vitest';
import { env, SELF } from 'cloudflare:test';
import type { Env } from '../src/env';
import { makeHlc } from '../src/domain/hlc';
import { canonicalKeyFor } from '../src/domain/normalize';
import { ulid } from '../src/lib/ids';

const ORIGIN = 'https://cartwise.test';
const binding = env as unknown as Env;

beforeAll(async () => {
  await binding.DB.prepare(
    `INSERT OR IGNORE INTO cities (geoname_id, name, ascii_name, country_iso2, admin1, lat, lon, timezone, population)
     VALUES (98182, 'Baghdad', 'Baghdad', 'IQ', 'Baghdad', 33.3406, 44.4009, 'Asia/Baghdad', 7216000)`,
  ).run();
  await binding.DB.prepare(
    `INSERT OR IGNORE INTO cities (geoname_id, name, ascii_name, country_iso2, admin1, lat, lon, timezone, population)
     VALUES (292223, 'Dubai', 'Dubai', 'AE', 'Dubai', 25.2582, 55.3047, 'Asia/Dubai', 3478300)`,
  ).run();
});

let counter = 0;
function uniqueEmail(prefix = 'user'): string {
  counter++;
  return `${prefix}${counter}.${Date.now()}@example.com`;
}

interface ApiOptions {
  method?: string;
  token?: string;
  body?: unknown;
  headers?: Record<string, string>;
}

async function api(path: string, options: ApiOptions = {}): Promise<Response> {
  const headers: Record<string, string> = {
    'x-app-version': '1.0.0',
    ...(options.headers ?? {}),
  };
  if (options.token) headers.authorization = `Bearer ${options.token}`;
  if (options.body !== undefined && !(options.body instanceof FormData)) {
    headers['content-type'] = 'application/json';
  }
  return SELF.fetch(`${ORIGIN}${path}`, {
    method: options.method ?? (options.body ? 'POST' : 'GET'),
    headers,
    body:
      options.body === undefined
        ? undefined
        : options.body instanceof FormData
          ? options.body
          : JSON.stringify(options.body),
  });
}

async function register(prefix = 'user'): Promise<{ token: string; user: { id: string; email: string } }> {
  const email = uniqueEmail(prefix);
  const res = await api('/api/v1/auth/register', {
    body: { email, password: 'correct horse battery', displayName: prefix },
  });
  expect(res.status).toBe(201);
  const json = (await res.json()) as { session: { token: string }; user: { id: string; email: string } };
  return { token: json.session.token, user: json.user };
}

async function createHouse(token: string, name = 'The Smiths'): Promise<{ houseId: string; listId: string; storeId: string; code: string }> {
  const res = await api('/api/v1/houses', {
    token,
    body: {
      name,
      countryCode: 'IQ',
      cityGeonameId: 98182,
      language: 'en',
      profile: { adults: 2, children: 1, babies: 0, pets: 0 },
      diet: ['halal'],
    },
  });
  expect(res.status).toBe(201);
  const json = (await res.json()) as {
    house: { id: string };
    inviteCode: string;
    list: { id: string };
    store: { id: string };
  };
  return { houseId: json.house.id, listId: json.list.id, storeId: json.store.id, code: json.inviteCode };
}

async function initialSync(token: string, houseId: string) {
  const res = await api(`/api/v1/houses/${houseId}/sync`, {
    token,
    body: { cursor: null, schema: 1, mutations: [] },
  });
  expect(res.status).toBe(200);
  return (await res.json()) as {
    cursor: string;
    hasMore: boolean;
    applied: string[];
    rejected: Array<{ id: string; code: string }>;
    changes: {
      house: Record<string, unknown> | null;
      members: Array<Record<string, unknown>>;
      lists: Array<Record<string, unknown>>;
      stores: Array<Record<string, unknown>>;
      items: Array<Record<string, unknown>>;
      trips: Array<Record<string, unknown>>;
      history: Array<Record<string, unknown>>;
      prefs: Array<Record<string, unknown>>;
    };
  };
}

describe('accounts', () => {
  it('registers, logs in, reads /me and manages sessions', async () => {
    const email = uniqueEmail('account');
    const registered = await api('/api/v1/auth/register', {
      body: { email, password: 'correct horse battery', displayName: 'Sam' },
    });
    expect(registered.status).toBe(201);
    const regJson = (await registered.json()) as { session: { token: string }; user: { email: string } };
    expect(regJson.user.email).toBe(email);

    const me = await api('/api/v1/me', { token: regJson.session.token });
    expect(me.status).toBe(200);
    const meJson = (await me.json()) as { user: { displayName: string }; houses: unknown[] };
    expect(meJson.user.displayName).toBe('Sam');
    expect(meJson.houses).toEqual([]);

    const duplicate = await api('/api/v1/auth/register', {
      body: { email, password: 'correct horse battery', displayName: 'Other' },
    });
    expect(duplicate.status).toBe(202);

    const login = await api('/api/v1/auth/login', {
      body: { email, password: 'correct horse battery', platform: 'test' },
    });
    expect(login.status).toBe(200);

    const sessions = await api('/api/v1/me/sessions', { token: regJson.session.token });
    const sessionJson = (await sessions.json()) as { sessions: Array<{ current: boolean }> };
    expect(sessionJson.sessions.some((s) => s.current)).toBe(true);

    const logout = await api('/api/v1/auth/logout', {
      token: regJson.session.token,
      method: 'POST',
    });
    expect(logout.status).toBe(204);
    const after = await api('/api/v1/me', { token: regJson.session.token });
    expect(after.status).toBe(401);
  });

  it('rejects short passwords and wrong credentials without leaking', async () => {
    const short = await api('/api/v1/auth/register', {
      body: { email: uniqueEmail(), password: 'short', displayName: 'A' },
    });
    expect(short.status).toBe(422);
    const email = uniqueEmail('wrong');
    await api('/api/v1/auth/register', {
      body: { email, password: 'correct horse battery', displayName: 'A' },
    });
    const bad = await api('/api/v1/auth/login', {
      body: { email, password: 'wrong wrong wrong' },
    });
    expect(bad.status).toBe(401);
    const unknown = await api('/api/v1/auth/forgot', { body: { email: uniqueEmail('none') } });
    expect(unknown.status).toBe(202);
  });
});

describe('houses, sync and items', () => {
  it('creates a house, syncs state, adds and edits an item with per-field LWW', async () => {
    const owner = await register('owner');
    const house = await createHouse(owner.token, 'Smiths');
    const first = await initialSync(owner.token, house.houseId);
    expect(first.changes.house?.name).toBe('Smiths');
    expect(first.changes.lists).toHaveLength(1);
    expect(first.changes.stores).toHaveLength(1);
    expect(first.changes.members).toHaveLength(1);

    const itemId = ulid();
    const base = Date.now();
    const create = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: first.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.create',
            hlc: makeHlc(base, 0, 'test'),
            data: {
              id: itemId,
              listId: house.listId,
              rawText: '2 kg tomatoes',
              name: 'tomatoes',
              quantity: 2,
              unit: 'kg',
              aisleId: 'produce',
              aisleSource: 'local',
            },
          },
        ],
      },
    });
    expect(create.status).toBe(200);
    const createJson = (await create.json()) as {
      cursor: string;
      applied: string[];
      changes: { items: Array<Record<string, unknown>>; house: Record<string, unknown> | null };
    };
    expect(createJson.applied).toHaveLength(1);
    expect(createJson.changes.items).toHaveLength(1);
    expect(createJson.changes.items[0]?.name).toBe('tomatoes');
    expect(createJson.changes.items[0]?.enrichState).toBe('blocked');
    expect(Number(createJson.changes.house?.seq)).toBeGreaterThan(Number(first.changes.house?.seq));

    const patch = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: createJson.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.patch',
            hlc: makeHlc(base + 1000, 0, 'test'),
            data: { id: itemId, fields: { quantity: 3, note: 'ripe', aisleId: 'produce' } },
          },
        ],
      },
    });
    expect(patch.status).toBe(200);
    const patchJson = (await patch.json()) as { changes: { items: Array<Record<string, unknown>> } };
    const patched = patchJson.changes.items[0]!;
    expect(patched.quantity).toBe(3);
    expect(patched.note).toBe('ripe');
    expect(patched.aisleSource).toBe('user');

    // An older patch is applied without overwriting the newer field.
    const patchCursor = (patchJson as unknown as { cursor: string }).cursor;
    const stale = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: patchCursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.patch',
            hlc: makeHlc(base, 0, 'test'),
            data: { id: itemId, fields: { quantity: 9 } },
          },
        ],
      },
    });
    expect(stale.status).toBe(200);
    const staleJson = (await stale.json()) as { changes: { items: Array<{ quantity: number }> } };
    expect(staleJson.changes.items).toHaveLength(0);
  });

  it('rejects mutations for another house and enforces list ownership', async () => {
    const owner = await register('owner2');
    const house = await createHouse(owner.token, 'House A');
    const other = await register('owner3');
    const houseB = await createHouse(other.token, 'House B');
    const first = await initialSync(owner.token, house.houseId);
    const res = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: first.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.create',
            hlc: makeHlc(Date.now()),
            data: {
              id: ulid(),
              listId: houseB.listId,
              rawText: 'milk',
              name: 'milk',
            },
          },
        ],
      },
    });
    expect(res.status).toBe(200);
    const json = (await res.json()) as { rejected: Array<{ code: string }> };
    expect(json.rejected[0]?.code).toBe('validation');
  });
});

describe('members and roles', () => {
  it('joins by code and cannot touch owner-only routes or other houses', async () => {
    const owner = await register('owner4');
    const house = await createHouse(owner.token, 'Shared');
    const member = await register('member4');
    const preview = await api(`/api/v1/houses/join-preview?code=${encodeURIComponent(house.code)}`, {
      token: member.token,
    });
    expect(preview.status).toBe(200);
    const previewJson = (await preview.json()) as { houseName: string; memberCount: number };
    expect(previewJson.houseName).toBe('Shared');
    expect(previewJson.memberCount).toBe(1);

    const join = await api('/api/v1/houses/join', {
      token: member.token,
      body: { code: house.code },
    });
    expect(join.status).toBe(200);

    const asMember = await api(`/api/v1/houses/${house.houseId}`, { token: member.token });
    expect(asMember.status).toBe(200);
    const memberJson = (await asMember.json()) as { members: unknown[] };
    expect(memberJson.members).toHaveLength(2);

    const ownerOnly = await api(`/api/v1/houses/${house.houseId}/invites`, {
      token: member.token,
      method: 'POST',
      body: {},
    });
    expect(ownerOnly.status).toBe(403);

    const otherOwner = await register('owner5');
    const otherHouse = await createHouse(otherOwner.token, 'Private');
    const idor = await api(`/api/v1/houses/${otherHouse.houseId}/sync`, {
      token: member.token,
      body: { cursor: null, schema: 1, mutations: [] },
    });
    expect(idor.status).toBe(404);

    const memberSync = await initialSync(member.token, house.houseId);
    expect(memberSync.changes.members).toHaveLength(2);
  });

  it('removes a member and transfers ownership', async () => {
    const owner = await register('owner6');
    const house = await createHouse(owner.token);
    const member = await register('member6');
    await api('/api/v1/houses/join', { token: member.token, body: { code: house.code } });
    const me = await api('/api/v1/me', { token: member.token });
    const meJson = (await me.json()) as { user: { id: string } };

    const transfer = await api(`/api/v1/houses/${house.houseId}/transfer`, {
      token: owner.token,
      body: { toUserId: meJson.user.id },
    });
    expect(transfer.status).toBe(200);

    const oldOwnerDelete = await api(`/api/v1/houses/${house.houseId}/invites`, {
      token: owner.token,
      method: 'POST',
      body: {},
    });
    expect(oldOwnerDelete.status).toBe(403);

    const newOwnerInvites = await api(`/api/v1/houses/${house.houseId}/invites`, {
      token: member.token,
      method: 'POST',
      body: {},
    });
    expect(newOwnerNewInviteStatus(newOwnerInvites)).toBe(200);
  });

  function newOwnerNewInviteStatus(response: Response): number {
    return response.status;
  }
});

describe('key custody', () => {
  it('stores an encrypted key, never returns it, and exposes only state to members', async () => {
    const owner = await register('keyowner');
    const house = await createHouse(owner.token);
    const member = await register('keymember');
    await api('/api/v1/houses/join', { token: member.token, body: { code: house.code } });

    const realFetch = globalThis.fetch;
    const key = 'sk-or-v1-abcdefghijklmnopqrstuvwxyz0123456789';
    vi.stubGlobal(
      'fetch',
      vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
        const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
        if (url.includes('openrouter.ai/api/v1/key')) {
          return Response.json({
            data: {
              label: 'house key',
              limit_remaining: 4.5,
              is_management_key: false,
              is_provisioning_key: false,
            },
          });
        }
        return realFetch(input, init);
      }),
    );
    try {
      const put = await api(`/api/v1/houses/${house.houseId}/ai-key`, {
        token: owner.token,
        method: 'PUT',
        body: { apiKey: key },
      });
      expect(put.status).toBe(200);
      const putText = await put.text();
      expect(putText).not.toContain(key);

      const status = await api(`/api/v1/houses/${house.houseId}/ai-status`, { token: owner.token });
      expect(status.status).toBe(200);
      const statusText = await status.text();
      expect(statusText).not.toContain(key);
      const statusJson = JSON.parse(statusText) as { hasKey: boolean; last4: string; state: string };
      expect(statusJson.hasKey).toBe(true);
      expect(statusJson.last4).toBe(key.slice(-4));
      expect(statusJson.state).toBe('ok');

      const memberStatus = await api(`/api/v1/houses/${house.houseId}/ai-status`, { token: member.token });
      const memberJson = (await memberStatus.json()) as Record<string, unknown>;
      expect(memberJson).toEqual({ state: 'ok' });

      const exportRes = await api(`/api/v1/houses/${house.houseId}/export`, { token: owner.token });
      expect(await exportRes.text()).not.toContain(key);
      const meExport = await api('/api/v1/me/export', { token: owner.token });
      expect(await meExport.text()).not.toContain(key);

      const remove = await api(`/api/v1/houses/${house.houseId}/ai-key`, {
        token: owner.token,
        method: 'DELETE',
      });
      expect(remove.status).toBe(204);
      const after = await api(`/api/v1/houses/${house.houseId}/ai-status`, { token: owner.token });
      expect(((await after.json()) as { state: string }).state).toBe('no_key');
    } finally {
      vi.unstubAllGlobals();
    }
  });
});

describe('trips and history', () => {
  it('runs a trip end to end and produces history and insights', async () => {
    const owner = await register('tripper');
    const house = await createHouse(owner.token);
    const first = await initialSync(owner.token, house.houseId);
    const base = Date.now();
    const itemId = ulid();

    const res = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: first.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.create',
            hlc: makeHlc(base, 0, 'test'),
            data: {
              id: itemId,
              listId: house.listId,
              rawText: 'milk',
              name: 'milk',
              quantity: 2,
              unit: 'l',
              aisleId: 'dairy_eggs',
            },
          },
        ],
      },
    });
    expect(res.status).toBe(200);
    const afterCreate = (await res.json()) as { cursor: string };

    const tripId = ulid();
    const start = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: afterCreate.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'trip.start',
            hlc: makeHlc(base + 1000, 0, 'test'),
            data: { id: tripId, storeId: house.storeId, budgetMinor: 5000 },
          },
          {
            id: ulid(),
            type: 'item.patch',
            hlc: makeHlc(base + 1100, 0, 'test'),
            data: { id: itemId, fields: { status: 'checked', pricePaidMinor: 620 } },
          },
        ],
      },
    });
    expect(start.status).toBe(200);
    const startJson = (await start.json()) as {
      cursor: string;
      changes: { trips: Array<{ id: string; status: string; checkOrder: Array<{ aisle: string }> }> };
    };
    const trip = startJson.changes.trips.find((t) => t.id === tripId)!;
    expect(trip.status).toBe('active');
    expect(trip.checkOrder[0]?.aisle).toBe('dairy_eggs');

    // Older stores may still hold an empty layout; finishing must restore the
    // default order and then learn from the visit instead of learning from [].
    await binding.DB.prepare('UPDATE stores SET section_order=? WHERE id=?')
      .bind('[]', house.storeId)
      .run();

    const finish = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: startJson.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'trip.finish',
            hlc: makeHlc(base + 2000, 0, 'test'),
            data: { tripId, carryMissing: true },
          },
        ],
      },
    });
    expect(finish.status).toBe(200);
    const finishJson = (await finish.json()) as {
      changes: {
        trips: Array<{ id: string; status: string; actualTotalMinor: number; itemsBought: number }>;
        history: Array<{ pricePaidMinor: number; canonicalKey: string }>;
        items: Array<{ id: string; status: string; tripId: string | null }>;
        stores: Array<{ id: string; sectionOrder: string[]; tripsLearned: number }>;
      };
    };
    const finishedTrip = finishJson.changes.trips.find((t) => t.id === tripId)!;
    expect(finishedTrip.status).toBe('finished');
    expect(finishedTrip.itemsBought).toBe(1);
    expect(finishedTrip.actualTotalMinor).toBe(620);
    expect(finishJson.changes.history[0]?.pricePaidMinor).toBe(620);
    const learnedStore = finishJson.changes.stores.find((s) => s.id === house.storeId)!;
    expect(learnedStore.sectionOrder).toHaveLength(24);
    expect(new Set(learnedStore.sectionOrder).size).toBe(24);
    expect(learnedStore.tripsLearned).toBe(1);

    const insights = await api(`/api/v1/houses/${house.houseId}/insights`, { token: owner.token });
    expect(insights.status).toBe(200);
    const insightsJson = (await insights.json()) as {
      topItems: Array<{ name: string }>;
      trips: unknown[];
      currency: string;
    };
    expect(insightsJson.topItems[0]?.name).toBe('milk');
    expect(insightsJson.trips).toHaveLength(1);
    expect(insightsJson.currency).toBe('IQD');
  });
});

describe('sync errors', () => {
  it('requires a resync for bad cursors and old schemas', async () => {
    const owner = await register('resync');
    const house = await createHouse(owner.token);
    const ahead = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: { cursor: '999999', schema: 1, mutations: [] },
    });
    expect(ahead.status).toBe(409);
    const aheadJson = (await ahead.json()) as { error: { details?: { reason?: string } } };
    expect(aheadJson.error.details?.reason).toBe('resync_required');

    const old = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: { cursor: null, schema: 0, mutations: [] },
    });
    expect(old.status).toBe(409);
  });
});

describe('account deletion', () => {
  it('refuses while owning a house with members, and deletes a sole house', async () => {
    const owner = await register('deleter');
    const house = await createHouse(owner.token);
    const member = await register('deleterMember');
    await api('/api/v1/houses/join', { token: member.token, body: { code: house.code } });
    const blocked = await api('/api/v1/me', { token: owner.token, method: 'DELETE' });
    expect(blocked.status).toBe(409);

    const sole = await register('sole');
    const soleHouse = await createHouse(sole.token, 'Solo');
    const deleted = await api('/api/v1/me', { token: sole.token, method: 'DELETE' });
    expect(deleted.status).toBe(204);
    const me = await api('/api/v1/me', { token: sole.token });
    expect(me.status).toBe(401);
    const houseRow = await binding.DB.prepare('SELECT COUNT(*) AS n FROM houses WHERE id=?')
      .bind(soleHouse.houseId)
      .first<{ n: number }>();
    expect(houseRow?.n).toBe(0);
  });
});

describe('safety rules', () => {
  it('never suggests substitutes or cheaper alternatives for baby and pharmacy items', async () => {
    const owner = await register('safety');
    const house = await createHouse(owner.token);
    const first = await initialSync(owner.token, house.houseId);
    const base = Date.now();
    const babyId = ulid();
    const res = await api(`/api/v1/houses/${house.houseId}/sync`, {
      token: owner.token,
      body: {
        cursor: first.cursor,
        schema: 1,
        mutations: [
          {
            id: ulid(),
            type: 'item.create',
            hlc: makeHlc(base, 0, 'test'),
            data: {
              id: babyId,
              listId: house.listId,
              rawText: 'baby formula',
              name: 'baby formula',
              aisleId: 'baby',
            },
          },
        ],
      },
    });
    expect(res.status).toBe(200);
    const subs = await api(`/api/v1/houses/${house.houseId}/items/${babyId}/substitutes`, {
      token: owner.token,
      method: 'POST',
      body: {},
    });
    expect(subs.status).toBe(200);
    const subsJson = (await subs.json()) as { options: unknown[]; reason?: string };
    expect(subsJson.options).toEqual([]);
    expect(subsJson.reason).toBe('safety');
    const photo = await api(`/api/v1/houses/${house.houseId}/items/${babyId}/regenerate-photo`, {
      token: owner.token,
      method: 'POST',
      body: {},
    });
    expect(photo.status).toBe(422);
  });
});

describe('health and meta', () => {
  it('serves health and meta without auth', async () => {
    const health = await api('/api/v1/healthz', { headers: { 'x-app-version': '0.0.1' } });
    expect(health.status).toBe(200);
    const rootHealth = await api('/healthz');
    expect(rootHealth.status).toBe(200);
    const meta = await api('/api/v1/meta/config');
    expect(meta.status).toBe(200);
    const metaJson = (await meta.json()) as { minAppVersion: string; aislesVersion: number };
    expect(metaJson.aislesVersion).toBe(1);
  });
});

describe('Google auth', () => {
  async function googleSignIn(sub: string, email: string, name: string) {
    const start = await api('/api/v1/auth/google/start', { body: {} });
    expect(start.status).toBe(200);
    const startJson = (await start.json()) as { state: string; url: string };
    expect(startJson.state.length).toBeGreaterThan(20);
    expect(new URL(startJson.url).host).toBe('accounts.google.com');
    expect(startJson.url).toContain('redirect_uri=');
    expect(startJson.url).toContain('code_challenge_method=S256');

    const realFetch = globalThis.fetch;
    const mockFetch = vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url =
        typeof input === 'string'
          ? input
          : input instanceof URL
            ? input.toString()
            : input.url;
      if (url.startsWith('https://oauth2.googleapis.com/token')) {
        return new Response(JSON.stringify({ access_token: 'google-access-token' }), {
          status: 200,
          headers: { 'content-type': 'application/json' },
        });
      }
      if (url.startsWith('https://openidconnect.googleapis.com/v1/userinfo')) {
        return new Response(
          JSON.stringify({ sub, email, email_verified: true, name }),
          { status: 200, headers: { 'content-type': 'application/json' } },
        );
      }
      return realFetch(input as RequestInfo, init);
    });
    vi.stubGlobal('fetch', mockFetch);
    try {
      const callback = await SELF.fetch(
        `${ORIGIN}/api/v1/auth/google/callback?code=google-code&state=${encodeURIComponent(startJson.state)}`,
        { headers: { 'x-app-version': '1.0.0' } },
      );
      expect(callback.status).toBe(200);
      expect(callback.headers.get('content-type')).toContain('text/html');
      expect(callback.headers.get('content-security-policy')).toContain('sha256-');
      expect(await callback.text()).toContain('Signed in');
    } finally {
      vi.unstubAllGlobals();
    }
    const poll = await api('/api/v1/auth/google/poll', {
      body: { state: startJson.state },
    });
    expect(poll.status).toBe(200);
    const pollJson = (await poll.json()) as {
      status: string;
      user: { id: string; email: string; displayName: string };
      session: { token: string };
    };
    expect(pollJson.status).toBe('ok');
    return pollJson;
  }

  it('exchanges a Google account for a Cartwise session without a password', async () => {
    const signedIn = await googleSignIn(
      'google-sub-test-1',
      'google.user@example.com',
      'Google User',
    );
    expect(signedIn.user.email).toBe('google.user@example.com');
    expect(signedIn.user.displayName).toBe('Google User');
    const me = await api('/api/v1/me', { token: signedIn.session.token });
    expect(me.status).toBe(200);
    const meJson = (await me.json()) as { user: { email: string } };
    expect(meJson.user.email).toBe('google.user@example.com');
  });

  it('lets a deleted Google account sign in again with a fresh account', async () => {
    const sub = 'google-sub-deleted-1';
    const email = 'delete.me@example.com';
    const first = await googleSignIn(sub, email, 'Delete Me');
    const removed = await api('/api/v1/me', {
      method: 'DELETE',
      token: first.session.token,
    });
    expect(removed.status).toBe(204);
    const signedOut = await api('/api/v1/me', { token: first.session.token });
    expect(signedOut.status).toBe(401);

    const second = await googleSignIn(sub, email, 'Delete Me');
    expect(second.user.id).not.toBe(first.user.id);
    expect(second.user.email).toBe(email);
  });

  it('rejects an unknown or expired sign-in state', async () => {
    const poll = await api('/api/v1/auth/google/poll', {
      body: { state: 'unknown-state-unknown-state-unknown' },
    });
    expect(poll.status).toBe(404);
    const body = (await poll.json()) as { error: { code: string } };
    expect(body.error.code).toBe('google_login_expired');

    const callback = await SELF.fetch(
      `${ORIGIN}/api/v1/auth/google/callback?code=x&state=unknown-state-unknown-state-unknown`,
      { headers: { 'x-app-version': '1.0.0' } },
    );
    expect(callback.status).toBe(400);
    expect(await callback.text()).toContain('Sign-in expired');
  });
});


describe('receipt scanning', () => {
  it('turns a receipt into price history and price alerts', async () => {
    const owner = await register('receipt');
    const house = await createHouse(owner.token);
    const key = 'sk-or-v1-abcdefghijklmnopqrstuvwxyz0123456789';
    const canonicalKey = canonicalKeyFor('milk');
    await binding.DB.prepare(
      `INSERT OR REPLACE INTO price_cache (canonical_key, country, currency, currency_exp, basis_value,
        basis_unit, piece_g, low_minor, typ_minor, high_minor, confidence, model, prompt_version, checked_at)
       VALUES (?, 'IQ', 'IQD', 3, 1, 'l', NULL, 900000, 1000000, 1100000, 0.8, 'test', 'test', ?)`,
    )
      .bind(canonicalKey, Date.now())
      .run();

    const realFetch = globalThis.fetch;
    const mockFetch = vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
      if (url.includes('openrouter.ai/api/v1/key')) {
        return Response.json({
          data: {
            label: 'receipt key',
            limit_remaining: 4.5,
            is_management_key: false,
            is_provisioning_key: false,
          },
        });
      }
      if (url.includes('openrouter.ai/api/v1/chat/completions')) {
        return Response.json({
          model: 'deepseek/deepseek-v4.1-flash-20261017',
          choices: [
            {
              message: {
                content: JSON.stringify({
                  store_name: 'Fresh Mart',
                  purchased_at: '2026-11-27',
                  currency: 'IQD',
                  total: 3000,
                  items: [
                    {
                      display_name: 'Milk',
                      name_en: 'milk',
                      quantity: 2,
                      unit: 'l',
                      total_price: 3000,
                      confidence: 0.95,
                    },
                  ],
                }),
              },
            },
          ],
          usage: { prompt_tokens: 100, completion_tokens: 80, cost: 0.0001 },
        });
      }
      return realFetch(input, init);
    });
    vi.stubGlobal('fetch', mockFetch);
    try {
      const put = await api(`/api/v1/houses/${house.houseId}/ai-key`, {
        token: owner.token,
        method: 'PUT',
        body: { apiKey: key },
      });
      expect(put.status).toBe(200);

      const res = await api(`/api/v1/houses/${house.houseId}/receipts`, {
        token: owner.token,
        body: { images: ['data:image/jpeg;base64,AAAA'] },
      });
      expect(res.status).toBe(200);
      const json = (await res.json()) as {
        storeName: string;
        items: Array<{ canonicalKey: string; basisTypMinor: number }>;
        priceChanges: Array<{ name: string; oldTypMinor: number; newTypMinor: number }>;
      };
      expect(json.storeName).toBe('Fresh Mart');
      expect(json.items[0]?.basisTypMinor).toBe(1500000);
      expect(json.priceChanges[0]?.name).toBe('Milk');
      expect(json.priceChanges[0]?.oldTypMinor).toBe(1000000);
      expect(json.priceChanges[0]?.newTypMinor).toBe(1500000);

      const history = await binding.DB.prepare(
        'SELECT name, store_name, price_paid_minor FROM purchase_history WHERE house_id=?',
      )
        .bind(house.houseId)
        .first<{ name: string; store_name: string; price_paid_minor: number }>();
      expect(history?.name).toBe('Milk');
      expect(history?.store_name).toBe('Fresh Mart');
      expect(history?.price_paid_minor).toBe(3000000);

      const alerts = await api(`/api/v1/houses/${house.houseId}/price-alerts`, { token: owner.token });
      expect(alerts.status).toBe(200);
      const alertsJson = (await alerts.json()) as { alerts: Array<{ pct: number }> };
      expect(alertsJson.alerts[0]?.pct).toBe(50);
    } finally {
      vi.unstubAllGlobals();
    }
  });
});

describe('fridge meals', () => {
  it('sorts vision meal suggestions by time then difficulty', async () => {
    const owner = await register('fridge');
    const house = await createHouse(owner.token);
    const key = 'sk-or-v1-abcdefghijklmnopqrstuvwxyz0123456789';
    const realFetch = globalThis.fetch;
    const mockFetch = vi.fn(async (input: RequestInfo | URL, init?: RequestInit) => {
      const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
      if (url.includes('openrouter.ai/api/v1/key')) {
        return Response.json({
          data: {
            label: 'fridge key',
            limit_remaining: 4.5,
            is_management_key: false,
            is_provisioning_key: false,
          },
        });
      }
      if (url.includes('openrouter.ai/api/v1/chat/completions')) {
        return Response.json({
          model: 'deepseek/deepseek-v4.1-flash-20261017',
          choices: [
            {
              message: {
                content: JSON.stringify({
                  meals: [
                    {
                      title: 'Slow soup',
                      time_minutes: 45,
                      difficulty: 'easy',
                      ingredients_have: ['onion'],
                      ingredients_missing: [],
                      steps: ['Cook.'],
                    },
                    {
                      title: 'Quick eggs',
                      time_minutes: 10,
                      difficulty: 'hard',
                      ingredients_have: ['eggs'],
                      ingredients_missing: [],
                      steps: ['Fry.'],
                    },
                    {
                      title: 'Toast',
                      time_minutes: 10,
                      difficulty: 'easy',
                      ingredients_have: ['bread'],
                      ingredients_missing: [],
                      steps: ['Toast.'],
                    },
                  ],
                }),
              },
            },
          ],
          usage: { prompt_tokens: 100, completion_tokens: 80, cost: 0.0001 },
        });
      }
      return realFetch(input, init);
    });
    vi.stubGlobal('fetch', mockFetch);
    try {
      const put = await api(`/api/v1/houses/${house.houseId}/ai-key`, {
        token: owner.token,
        method: 'PUT',
        body: { apiKey: key },
      });
      expect(put.status).toBe(200);
      const res = await api(`/api/v1/houses/${house.houseId}/meals/fridge`, {
        token: owner.token,
        body: { images: ['data:image/jpeg;base64,AAAA'] },
      });
      expect(res.status).toBe(200);
      const json = (await res.json()) as { meals: Array<{ title: string; timeMinutes: number }> };
      expect(json.meals.map((m) => m.title)).toEqual(['Toast', 'Quick eggs', 'Slow soup']);
      expect(json.meals[0]?.timeMinutes).toBe(10);
    } finally {
      vi.unstubAllGlobals();
    }
  });
});
