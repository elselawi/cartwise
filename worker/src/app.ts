import { Hono } from 'hono';
import type { AppEnv } from './types';
import { requestId } from './middleware/requestId';
import { appVersion } from './middleware/appVersion';
import { auth } from './middleware/auth';
import { houseAccess } from './middleware/houseAccess';
import { isDev } from './types';
import { HttpError } from './lib/errors';
import { logger } from './lib/logger';
import { authRoutes } from './routes/auth';
import { googleAuthRoutes } from './routes/googleAuth';
import { meRoutes } from './routes/me';
import { houseRoutes } from './routes/houses';
import { syncRoutes } from './routes/sync';
import { aiRoutes } from './routes/ai';
import { aiFeatureRoutes } from './routes/aiFeatures';
import { receiptRoutes } from './routes/receipts';
import { fridgeRoutes } from './routes/fridge';
import { publicRoutes } from './routes/public';
import { imgRoutes } from './routes/img';

const app = new Hono<AppEnv>();

app.use('*', requestId);

app.use('*', async (c, next) => {
  await next();
  c.header('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  c.header('X-Content-Type-Options', 'nosniff');
  c.header('Referrer-Policy', 'strict-origin-when-cross-origin');
  c.header('Cross-Origin-Opener-Policy', 'same-origin');
  c.header('Cross-Origin-Embedder-Policy', 'require-corp');
  c.header('Cross-Origin-Resource-Policy', 'same-origin');
  c.header(
    'Permissions-Policy',
    'camera=(self), microphone=(self), geolocation=(), payment=()',
  );
  c.header(
    'Content-Security-Policy',
    "default-src 'self'; script-src 'self' 'wasm-unsafe-eval' 'unsafe-eval' 'sha256-XVzORczCKuvb849Bjlj5gOcLKYNkst7EXAG6i3bXaE8='; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; connect-src 'self' wss: blob:; font-src 'self' data:; worker-src 'self' blob:; frame-ancestors 'none'; base-uri 'self'",
  );
});

app.use('/api/*', async (c, next) => {
  const origin = c.req.header('origin');
  if (origin && isDev(c.env)) {
    c.header('Access-Control-Allow-Origin', origin);
    c.header('Vary', 'Origin');
    c.header('Access-Control-Allow-Credentials', 'true');
    c.header('Access-Control-Allow-Headers', 'authorization, content-type, x-app-version, x-request-id');
    c.header('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
    c.header('Access-Control-Expose-Headers', 'x-request-id');
  }
  if (c.req.method === 'OPTIONS') return c.body(null, 204);
  await next();
});

app.use('/api/*', async (c, next) => {
  const contentType = c.req.header('content-type') ?? '';
  if (contentType.includes('multipart/form-data')) return next();
  const length = Number(c.req.header('content-length') ?? '0');
  const path = new URL(c.req.url).pathname;
  const imageJson = path.endsWith('/receipts') || path.endsWith('/meals/fridge');
  const limit = imageJson ? 24 * 1024 * 1024 : 256 * 1024;
  if (Number.isFinite(length) && length > limit) {
    return c.json({ error: { code: 'validation', message: 'Request body is too large' } }, 413);
  }
  await next();
});

app.use('/api/v1/*', appVersion);

app.route('/api/v1/auth', authRoutes);
app.route('/api/v1/auth/google', googleAuthRoutes);
app.route('/api/v1', publicRoutes);

const isWebSocketRoute = (c: { req: { method: string; path: string } }) =>
  c.req.method === 'GET' && c.req.path.endsWith('/ws');

app.use('/api/v1/*', async (c, next) => {
  // Browsers cannot attach an Authorization header to a WebSocket; the
  // single-use ticket is validated inside the route instead.
  if (isWebSocketRoute(c)) return next();
  return auth(c, next);
});

app.route('/api/v1/me', meRoutes);

const UlidParam = ':hid{[0-9A-HJKMNP-TV-Z]{26}}';
app.use(`/api/v1/houses/${UlidParam}`, houseAccess);
app.use(`/api/v1/houses/${UlidParam}/*`, async (c, next) => {
  if (isWebSocketRoute(c)) return next();
  return houseAccess(c, next);
});

app.route('/api/v1/houses', houseRoutes);
app.route('/api/v1/houses', syncRoutes);
app.route('/api/v1/houses', aiRoutes);
app.route('/api/v1/houses', aiFeatureRoutes);
app.route('/api/v1/houses', receiptRoutes);
app.route('/api/v1/houses', fridgeRoutes);

app.get('/healthz', (c) => c.json({ ok: true, version: '1.0.0' }));

app.route('/img', imgRoutes);

app.get('/privacy', async (c) => {
  const assetUrl = new URL('/privacy.html', c.req.url);
  const response = await c.env.ASSETS.fetch(new Request(assetUrl, { method: 'GET' }));
  if (response.ok) return response;
  return c.html(
    `<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Cartwise privacy</title></head><body><h1>Cartwise privacy</h1><p>Cartwise stores your account, house, list and trip data in Cloudflare. Item names are sent to OpenRouter and the model providers it routes to when AI features run. We never send your email address, name or password to AI providers. Contact privacy@cartwise.app for data requests.</p></body></html>`,
  );
});

app.notFound(async (c) => {
  const path = new URL(c.req.url).pathname;
  if (path.startsWith('/api/')) {
    return c.json({ error: { code: 'not_found', message: 'Not found' } }, 404);
  }
  if (c.env.ASSETS) {
    return c.env.ASSETS.fetch(c.req.raw);
  }
  return c.text('Not found', 404);
});

app.onError((err, c) => {
  if (err instanceof HttpError) {
    return c.json(
      { error: { code: err.code, message: err.message, ...(err.details ? { details: err.details } : {}) } },
      err.status as 400,
    );
  }
  const requestIdValue = c.get('requestId');
  logger.error('unhandled_error', {
    requestId: requestIdValue,
    route: `${c.req.method} ${new URL(c.req.url).pathname}`,
    error: (err as Error).message,
    stack: (err as Error).stack?.slice(0, 1500),
  });
  return c.json(
    {
      error: {
        code: 'server_error',
        message: 'Something went wrong. Please try again.',
        details: { requestId: requestIdValue },
      },
    },
    500,
  );
});

export default app;
