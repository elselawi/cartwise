import type { MiddlewareHandler } from 'hono';
import type { AppEnv } from '../types';

/** Every API call carries X-App-Version; older clients get 426. */
export const appVersion: MiddlewareHandler<AppEnv> = async (c, next) => {
  const path = new URL(c.req.url).pathname;
  if (!path.startsWith('/api/')) return next();
  if (path === '/api/v1/healthz' || path === '/api/v1/meta/config') return next();
  const supplied = c.req.header('x-app-version');
  const min = c.env.APP_MIN_VERSION ?? '1.0.0';
  if (supplied && compareVersions(supplied, min) < 0) {
    return c.json(
      {
        error: {
          code: 'upgrade_required',
          message: 'Please update Cartwise to continue',
          details: { minVersion: min },
        },
      },
      426,
    );
  }
  await next();
};

export function compareVersions(a: string, b: string): number {
  const pa = a.split('.').map((n) => Number.parseInt(n, 10) || 0);
  const pb = b.split('.').map((n) => Number.parseInt(n, 10) || 0);
  const len = Math.max(pa.length, pb.length);
  for (let i = 0; i < len; i++) {
    const diff = (pa[i] ?? 0) - (pb[i] ?? 0);
    if (diff !== 0) return diff > 0 ? 1 : -1;
  }
  return 0;
}
