import type { Context } from 'hono';
import type { AppEnv } from '../types';
import { rateLimited } from '../lib/errors';

type Bucket = 'general' | 'auth' | 'ai' | 'join';

/**
 * Uses the Rate Limiting binding when present. Tests and local development may
 * omit the binding; the request is then allowed through.
 */
export async function rateLimit(
  c: Context<AppEnv>,
  bucket: Bucket,
  key: string,
): Promise<void> {
  if (c.env.ENVIRONMENT === 'test') return;
  const binding =
    bucket === 'auth'
      ? c.env.RL_AUTH
      : bucket === 'ai'
        ? c.env.RL_AI
        : bucket === 'join'
          ? c.env.RL_JOIN
          : c.env.RL_GENERAL;
  if (!binding) return;
  try {
    const outcome = await binding.limit({ key: `${bucket}:${key}` });
    if (!outcome.success) throw rateLimited();
  } catch (e) {
    if (e && typeof e === 'object' && 'status' in e) throw e;
    // A rate-limit binding failure must not take the API down.
  }
  // The binding only supports 10s/60s windows; longer windows use a KV counter.
  if (bucket === 'auth') await kvWindow(c, 'auth', key, 10, 600);
  if (bucket === 'join') await kvWindow(c, 'join', key, 10, 900);
}

/** Best-effort fixed-window counter for limits longer than the binding allows. */
export async function kvWindow(
  c: Context<AppEnv>,
  namespace: string,
  key: string,
  limit: number,
  windowSeconds: number,
): Promise<void> {
  const window = Math.floor(Date.now() / (windowSeconds * 1000));
  const cacheKey = `rl:${namespace}:${key}:${window}`;
  try {
    const current = Number((await c.env.CACHE.get(cacheKey)) ?? '0');
    if (current >= limit) throw rateLimited();
    await c.env.CACHE.put(cacheKey, String(current + 1), {
      expirationTtl: windowSeconds + 5,
    });
  } catch (e) {
    if (e && typeof e === 'object' && 'status' in e) throw e;
  }
}

export function clientIp(c: Context<AppEnv>): string {
  return (
    c.req.header('cf-connecting-ip') ??
    c.req.header('x-forwarded-for')?.split(',')[0]?.trim() ??
    'unknown'
  );
}
