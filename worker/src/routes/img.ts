import { Hono } from 'hono';
import type { AppEnv } from '../types';

export const imgRoutes = new Hono<AppEnv>();

imgRoutes.get('*', async (c) => {
  const url = new URL(c.req.url);
  const path = decodeURIComponent(url.pathname.replace(/^\/img\//, ''));
  if (path.includes('..') || path.length === 0) return c.text('Not found', 404);
  const key = `img/${path}`;
  const object = await c.env.MEDIA.get(key);
  if (!object) return c.text('Not found', 404);
  const headers = new Headers();
  object.writeHttpMetadata(headers);
  headers.set('cache-control', 'public, max-age=31536000, immutable');
  headers.set('etag', object.httpEtag);
  headers.set('cross-origin-resource-policy', 'same-origin');
  headers.set('x-content-type-options', 'nosniff');
  if (object.httpMetadata?.contentType) headers.set('content-type', object.httpMetadata.contentType);
  return new Response(c.req.method === 'HEAD' ? null : object.body, { headers });
});
