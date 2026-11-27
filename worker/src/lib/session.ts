import type { Env } from '../env';
import { run } from '../lib/db';
import { randomToken, sha256Hex, ulid } from '../lib/ids';

const DAY = 86_400_000;

export interface NewSession {
  token: string;
  expiresAt: number;
  sessionId: string;
}

export async function createSession(
  env: Env,
  userId: string,
  deviceLabel?: string | null,
  platform?: string | null,
): Promise<NewSession> {
  const token = randomToken(32);
  const now = Date.now();
  const expiresAt = now + 60 * DAY;
  const sessionId = ulid();
  await run(
    env.DB,
    `INSERT INTO sessions (id, user_id, token_hash, device_label, platform, created_at, last_used_at, expires_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    sessionId,
    userId,
    sha256Hex(token),
    deviceLabel ?? null,
    platform ?? null,
    now,
    now,
    expiresAt,
  );
  await run(
    env.DB,
    `DELETE FROM sessions WHERE user_id=? AND id NOT IN (
       SELECT id FROM sessions WHERE user_id=? ORDER BY last_used_at DESC LIMIT 10
     )`,
    userId,
    userId,
  );
  return { token, expiresAt, sessionId };
}

export async function createAuthToken(
  env: Env,
  userId: string,
  kind: 'verify_email' | 'reset_password',
  ttlMs: number,
): Promise<string> {
  const token = randomToken(32);
  await run(
    env.DB,
    'INSERT INTO auth_tokens (token_hash, user_id, kind, expires_at) VALUES (?, ?, ?, ?)',
    sha256Hex(token),
    userId,
    kind,
    Date.now() + ttlMs,
  );
  return token;
}
