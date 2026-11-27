import type { MiddlewareHandler } from 'hono';
import type { AppEnv } from '../types';
import { first, run } from '../lib/db';
import { sha256Hex } from '../lib/ids';
import { unauthorized } from '../lib/errors';
import type { UserRow } from '../domain/types';

interface SessionRow {
  id: string;
  user_id: string;
  token_hash: string;
  last_used_at: number;
  expires_at: number;
}

const DAY = 86_400_000;

export const auth: MiddlewareHandler<AppEnv> = async (c, next) => {
  const header = c.req.header('authorization') ?? '';
  const match = header.match(/^Bearer\s+(.+)$/i);
  if (!match) throw unauthorized();
  const token = match[1]!.trim();
  if (token.length < 20 || token.length > 200) throw unauthorized();
  const tokenHash = sha256Hex(token);
  const session = await first<SessionRow>(
    c.env.DB,
    'SELECT * FROM sessions WHERE token_hash=?',
    tokenHash,
  );
  if (!session) throw unauthorized('Your session has expired. Sign in again.');
  const now = Date.now();
  if (session.expires_at <= now) {
    await run(c.env.DB, 'DELETE FROM sessions WHERE id=?', session.id);
    throw unauthorized('Your session has expired. Sign in again.');
  }
  const user = await first<UserRow>(
    c.env.DB,
    'SELECT * FROM users WHERE id=? AND deleted_at IS NULL',
    session.user_id,
  );
  if (!user) throw unauthorized();
  if (now - session.last_used_at > DAY) {
    await run(
      c.env.DB,
      'UPDATE sessions SET last_used_at=?, expires_at=? WHERE id=?',
      now,
      now + 60 * DAY,
      session.id,
    );
  }
  c.set('userId', user.id);
  c.set('userEmail', user.email);
  c.set('userLocale', user.locale);
  c.set('sessionId', session.id);
  await next();
};

export async function countSessions(env: AppEnv['Bindings'], userId: string): Promise<number> {
  const row = await first<{ n: number }>(
    env.DB,
    'SELECT COUNT(*) AS n FROM sessions WHERE user_id=? AND expires_at>?',
    userId,
    Date.now(),
  );
  return row?.n ?? 0;
}
