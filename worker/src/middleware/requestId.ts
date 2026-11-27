import type { MiddlewareHandler } from 'hono';
import type { AppEnv } from '../types';
import { ulid } from '../lib/ids';

export const requestId: MiddlewareHandler<AppEnv> = async (c, next) => {
  const id = c.req.header('x-request-id')?.slice(0, 64) ?? ulid();
  c.set('requestId', id);
  c.header('X-Request-Id', id);
  await next();
};
