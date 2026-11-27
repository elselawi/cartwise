import { Hono } from 'hono';
import type { AppEnv } from '../types';
import { all, first } from '../lib/db';
import { ftsQuery } from '../ai/pipeline/catalog';
import { AISLES_VERSION } from '../domain/aisles.g';
import { logger } from '../lib/logger';

export const publicRoutes = new Hono<AppEnv>();

publicRoutes.get('/healthz', (c) => c.json({ ok: true, version: '1.0.0' }));

publicRoutes.get('/meta/config', async (c) => {
  return c.json({
    minAppVersion: c.env.APP_MIN_VERSION,
    aislesVersion: AISLES_VERSION,
    flags: {},
  });
});

publicRoutes.get('/meta/starter', async (c) => {
  const country = (c.req.query('country') ?? '').toUpperCase().slice(0, 2);
  const language = (c.req.query('language') ?? 'en').toLowerCase().slice(0, 2);
  if (!/^[A-Z]{2}$/.test(country)) {
    return c.json({ error: { code: 'validation', message: 'country is required' } }, 422);
  }
  const row = await first<{ json: string; updated_at: number }>(
    c.env.DB,
    'SELECT json, updated_at FROM starter_catalog WHERE country=? AND language=?',
    country,
    language,
  ).catch(() => null);
  let items: Array<{ n: string; a: string; k: string }> = [];
  let version = 0;
  if (row) {
    version = row.updated_at;
    try {
      items = JSON.parse(row.json) as Array<{ n: string; a: string; k: string }>;
    } catch {
      items = [];
    }
  } else {
    const catalog = await all<{ name_en: string; aisle_id: string; canonical_key: string }>(
      c.env.DB,
      'SELECT name_en, aisle_id, canonical_key FROM catalog_items ORDER BY use_count DESC LIMIT 500',
    );
    items = catalog.map((r) => ({ n: r.name_en, a: r.aisle_id, k: r.canonical_key }));
    version = 1;
  }
  c.header('cache-control', 'public, max-age=604800');
  return c.json({ version, items });
});

publicRoutes.get('/geo/cities', async (c) => {
  const country = (c.req.query('country') ?? '').toUpperCase().slice(0, 2);
  if (!/^[A-Z]{2}$/.test(country)) {
    return c.json({ error: { code: 'validation', message: 'country is required' } }, 422);
  }
  const q = (c.req.query('q') ?? '').trim().slice(0, 60);
  let rows: Array<{
    geoname_id: number;
    name: string;
    admin1: string | null;
    lat: number | null;
    lon: number | null;
  }> = [];
  if (q.length > 0) {
    try {
      rows = await all(
        c.env.DB,
        `SELECT c.geoname_id, c.name, c.admin1, c.lat, c.lon
         FROM cities c JOIN cities_fts f ON f.geoname_id = c.geoname_id
         WHERE f.country_iso2=? AND cities_fts MATCH ?
         ORDER BY c.population DESC LIMIT 20`,
        country,
        ftsQuery(q),
      );
    } catch {
      rows = [];
    }
    if (rows.length === 0) {
      rows = await all(
        c.env.DB,
        `SELECT geoname_id, name, admin1, lat, lon FROM cities
         WHERE country_iso2=? AND (name LIKE ? OR ascii_name LIKE ?)
         ORDER BY population DESC LIMIT 20`,
        country,
        `${q}%`,
        `${q}%`,
      );
    }
  } else {
    rows = await all(
      c.env.DB,
      `SELECT geoname_id, name, admin1, lat, lon FROM cities
       WHERE country_iso2=? ORDER BY population DESC LIMIT 20`,
      country,
    );
  }
  return c.json(
    rows.map((r) => ({
      geonameId: r.geoname_id,
      name: r.name,
      admin1: r.admin1,
      lat: r.lat,
      lon: r.lon,
    })),
  );
});

publicRoutes.post('/client-log', async (c) => {
  const body = await c.req.json().catch(() => null);
  if (body && typeof body === 'object') {
    const safe = body as Record<string, unknown>;
    logger.warn('client.error', {
      message: String(safe.message ?? '').slice(0, 500),
      platform: String(safe.platform ?? '').slice(0, 40),
      appVersion: String(safe.appVersion ?? '').slice(0, 20),
      stack: String(safe.stack ?? '').slice(0, 2000),
    });
  }
  return c.body(null, 204);
});
