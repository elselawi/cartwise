import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson, EmailSchema, PasswordSchema, DisplayNameSchema } from '../lib/validate';
import { first, run } from '../lib/db';
import { hashPassword, verifyPassword } from '../lib/crypto';
import { createSession, createAuthToken } from '../lib/session';
import { sha256Hex, ulid } from '../lib/ids';
import { personColor } from '../domain/normalize';
import { unauthorized } from '../lib/errors';
import { background } from '../lib/background';
import { sendMail, resetEmail, verificationEmail } from '../lib/mailer';
import { logger } from '../lib/logger';
import { rateLimit, clientIp } from '../middleware/rateLimit';
import { auth } from '../middleware/auth';
import { nowMs } from '../lib/time';
import type { UserRow } from '../domain/types';

export const authRoutes = new Hono<AppEnv>();

const RegisterBody = z.object({
  email: EmailSchema,
  password: PasswordSchema,
  displayName: DisplayNameSchema,
});
const LoginBody = z.object({
  email: EmailSchema,
  password: z.string().min(1).max(200),
  deviceLabel: z.string().max(80).optional(),
  platform: z.string().max(40).optional(),
});
const TokenBody = z.object({ token: z.string().min(20).max(200) });
const ForgotBody = z.object({ email: EmailSchema });
const ResetBody = z.object({ token: z.string().min(20).max(200), newPassword: PasswordSchema });

export function publicUser(user: UserRow) {
  return {
    id: user.id,
    email: user.email,
    emailVerified: Boolean(user.email_verified_at),
    displayName: user.display_name,
    color: user.color,
    locale: user.locale,
    createdAt: user.created_at,
  };
}

authRoutes.post('/register', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Sign in with Google is the only supported method.',
        },
      },
      410,
    );
  }
  await rateLimit(c, 'auth', `register:${clientIp(c)}`);
  const body = await readJson(c, RegisterBody);
  if (body.password.toLowerCase() === body.email.toLowerCase()) {
    return c.json(
      { error: { code: 'validation', message: 'Choose a password that is not your email address' } },
      422,
    );
  }
  const existing = await first<UserRow>(
    c.env.DB,
    'SELECT * FROM users WHERE email=? COLLATE NOCASE',
    body.email,
  );
  if (existing) {
    background(
      c,
      sendMail(c.env, {
        to: body.email,
        subject: 'You already have a Cartwise account',
        text: 'Someone tried to create a Cartwise account with this email. If that was you, sign in or reset your password. If not, you can ignore this message.',
      }),
    );
    return c.json({ status: 'accepted' }, 202);
  }
  const n = c.env.SCRYPT_N ? Number(c.env.SCRYPT_N) : undefined;
  const passwordHash = await hashPassword(body.password, n);
  const now = nowMs();
  const id = ulid();
  const color = personColor(body.email);
  await run(
    c.env.DB,
    `INSERT INTO users (id, email, password_hash, display_name, color, locale, created_at)
     VALUES (?, ?, ?, ?, ?, 'en', ?)`,
    id,
    body.email,
    passwordHash,
    body.displayName,
    color,
    now,
  );
  const verifyToken = await createAuthToken(c.env, id, 'verify_email', 7 * 86_400_000);
  background(
    c,
    (async () => {
      const mail = verificationEmail(c.env, verifyToken);
      await sendMail(c.env, { ...mail, to: body.email });
    })(),
  );
  const session = await createSession(c.env, id, c.req.header('user-agent')?.slice(0, 80), 'web');
  const user: UserRow = {
    id,
    email: body.email,
    email_verified_at: null,
    password_hash: passwordHash,
    display_name: body.displayName,
    color,
    locale: 'en',
    created_at: now,
    deleted_at: null,
  };
  return c.json(
    { user: publicUser(user), session: { token: session.token, expiresAt: session.expiresAt } },
    201,
  );
});

authRoutes.post('/login', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Sign in with Google is the only supported method.',
        },
      },
      410,
    );
  }
  await rateLimit(c, 'auth', `login:${clientIp(c)}`);
  const body = await readJson(c, LoginBody);
  const user = await first<UserRow>(
    c.env.DB,
    'SELECT * FROM users WHERE email=? COLLATE NOCASE AND deleted_at IS NULL',
    body.email,
  );
  const ok = user ? await verifyPassword(user.password_hash, body.password) : false;
  if (!user || !ok) {
    logger.info('auth.login_failed', { email: body.email });
    throw unauthorized('Email or password is incorrect');
  }
  const session = await createSession(c.env, user.id, body.deviceLabel, body.platform);
  return c.json({ user: publicUser(user), session: { token: session.token, expiresAt: session.expiresAt } });
});

authRoutes.post('/logout', auth, async (c) => {
  await run(c.env.DB, 'DELETE FROM sessions WHERE id=?', c.get('sessionId'));
  return c.body(null, 204);
});

authRoutes.post('/verify-email', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Sign in with Google is the only supported method.',
        },
      },
      410,
    );
  }
  const body = await readJson(c, TokenBody);
  const row = await first<{ token_hash: string; user_id: string; expires_at: number; used_at: number | null }>(
    c.env.DB,
    `SELECT * FROM auth_tokens WHERE token_hash=? AND kind='verify_email'`,
    sha256Hex(body.token),
  );
  if (!row || row.used_at || row.expires_at < Date.now()) {
    return c.json({ error: { code: 'validation', message: 'This link is invalid or has expired' } }, 422);
  }
  await run(c.env.DB, 'UPDATE auth_tokens SET used_at=? WHERE token_hash=?', nowMs(), row.token_hash);
  await run(c.env.DB, 'UPDATE users SET email_verified_at=? WHERE id=?', nowMs(), row.user_id);
  return c.body(null, 204);
});

authRoutes.post('/forgot', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Sign in with Google is the only supported method.',
        },
      },
      410,
    );
  }
  await rateLimit(c, 'auth', `forgot:${clientIp(c)}`);
  const body = await readJson(c, ForgotBody);
  const user = await first<UserRow>(
    c.env.DB,
    'SELECT * FROM users WHERE email=? COLLATE NOCASE AND deleted_at IS NULL',
    body.email,
  );
  if (user && user.email_verified_at) {
    const token = await createAuthToken(c.env, user.id, 'reset_password', 3_600_000);
    background(
      c,
      (async () => {
        const mail = resetEmail(c.env, token);
        await sendMail(c.env, { ...mail, to: body.email });
      })(),
    );
  }
  return c.json({ status: 'accepted' }, 202);
});

authRoutes.post('/reset', async (c) => {
  if (c.env.ENVIRONMENT !== 'test') {
    return c.json(
      {
        error: {
          code: 'google_only',
          message: 'Sign in with Google is the only supported method.',
        },
      },
      410,
    );
  }
  await rateLimit(c, 'auth', `reset:${clientIp(c)}`);
  const body = await readJson(c, ResetBody);
  const row = await first<{ token_hash: string; user_id: string; expires_at: number; used_at: number | null }>(
    c.env.DB,
    `SELECT * FROM auth_tokens WHERE token_hash=? AND kind='reset_password'`,
    sha256Hex(body.token),
  );
  if (!row || row.used_at || row.expires_at < Date.now()) {
    return c.json({ error: { code: 'validation', message: 'This link is invalid or has expired' } }, 422);
  }
  const n = c.env.SCRYPT_N ? Number(c.env.SCRYPT_N) : undefined;
  const hash = await hashPassword(body.newPassword, n);
  await run(c.env.DB, 'UPDATE users SET password_hash=? WHERE id=?', hash, row.user_id);
  await run(c.env.DB, 'UPDATE auth_tokens SET used_at=? WHERE token_hash=?', nowMs(), row.token_hash);
  await run(c.env.DB, 'DELETE FROM sessions WHERE user_id=?', row.user_id);
  return c.body(null, 204);
});
