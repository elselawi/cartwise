import { Hono } from 'hono';
import { z } from 'zod';
import type { AppEnv } from '../types';
import { readJson } from '../lib/validate';
import { first, run } from '../lib/db';
import { randomToken, toBase64Url, ulid } from '../lib/ids';
import { createSession } from '../lib/session';
import { personColor } from '../domain/normalize';
import { nowMs } from '../lib/time';
import { HttpError } from '../lib/errors';
import { logger } from '../lib/logger';
import { rateLimit, clientIp } from '../middleware/rateLimit';
import { publicUser } from './auth';
import type { UserRow } from '../domain/types';

export const googleAuthRoutes = new Hono<AppEnv>();

const PollBody = z.object({
  state: z.string().min(20).max(200),
});

interface LoginRecord {
  token?: string;
  expiresAt?: number;
  user?: ReturnType<typeof publicUser>;
  error?: string;
}

function origin(env: AppEnv['Bindings']): string {
  return env.PUBLIC_ORIGIN.replace(/\/+$/, '');
}

function redirectUri(env: AppEnv['Bindings']): string {
  return `${origin(env)}/api/v1/auth/google/callback`;
}

function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function page(title: string, message: string, close = false): string {
  const script = close ? '<script>setTimeout(function(){window.close()},350)</script>' : '';
  return `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${escapeHtml(title)}</title><style>body{font-family:system-ui,-apple-system,Segoe UI,sans-serif;display:grid;place-items:center;min-height:100vh;margin:0;background:#f7f8f6;color:#1b1f1d}main{max-width:360px;padding:28px;text-align:center}h1{font-size:20px;margin:0 0 10px}p{line-height:1.5;color:#52605a}</style></head><body><main><h1>${escapeHtml(title)}</h1><p>${escapeHtml(message)}</p></main>${script}</body></html>`;
}

function pageResponse(
  c: { header: (name: string, value: string) => void },
  html: string,
  status = 200,
) {
  c.header('content-type', 'text/html; charset=utf-8');
  c.header('cache-control', 'no-store');
  c.header(
    'content-security-policy',
    "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; base-uri 'none'; frame-ancestors 'none'",
  );
  return new Response(html, { status });
}

async function storeError(env: AppEnv['Bindings'], state: string, message: string) {
  if (!state) return;
  const record: LoginRecord = { error: message };
  await env.CACHE.put(`google:login:${state}`, JSON.stringify(record), {
    expirationTtl: 300,
  });
}

googleAuthRoutes.post('/start', async (c) => {
  await rateLimit(c, 'auth', `google_start:${clientIp(c)}`);
  if (!c.env.GOOGLE_CLIENT_ID || !c.env.GOOGLE_CLIENT_SECRET) {
    return c.json(
      {
        error: {
          code: 'google_not_configured',
          message: 'Google sign-in is not configured for this deployment yet.',
        },
      },
      503,
    );
  }
  const state = randomToken(32);
  const codeVerifier = randomToken(32);
  const codeChallenge = toBase64Url(
    new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(codeVerifier))),
  );
  await c.env.CACHE.put(
    `google:state:${state}`,
    JSON.stringify({ createdAt: nowMs(), codeVerifier }),
    { expirationTtl: 600 },
  );

  const params = new URLSearchParams({
    client_id: c.env.GOOGLE_CLIENT_ID,
    redirect_uri: redirectUri(c.env),
    response_type: 'code',
    scope: 'openid email profile',
    state,
    code_challenge: codeChallenge,
    code_challenge_method: 'S256',
    prompt: 'select_account',
    access_type: 'online',
  });
  return c.json({
    state,
    url: `https://accounts.google.com/o/oauth2/v2/auth?${params.toString()}`,
  });
});

googleAuthRoutes.get('/callback', async (c) => {
  const state = c.req.query('state') ?? '';
  const code = c.req.query('code') ?? '';
  const error = c.req.query('error') ?? '';

  if (!state) {
    return pageResponse(
      c,
      page('Sign-in failed', 'Google did not return a sign-in state. Open Cartwise and try again.'),
      400,
    );
  }
  const stateKey = `google:state:${state}`;
  const stateRaw = await c.env.CACHE.get(stateKey);
  if (!stateRaw) {
    return pageResponse(
      c,
      page('Sign-in expired', 'This sign-in link has expired. Open Cartwise and try again.'),
      400,
    );
  }

  if (error) {
    await storeError(c.env, state, 'Google sign-in was cancelled.');
    await c.env.CACHE.delete(stateKey);
    return pageResponse(
      c,
      page('Sign-in cancelled', 'You can close this window and try again in Cartwise.', true),
      400,
    );
  }
  if (!code) {
    await storeError(c.env, state, 'Google did not return an authorization code.');
    await c.env.CACHE.delete(stateKey);
    return pageResponse(
      c,
      page('Sign-in failed', 'Google did not return an authorization code. Try again.'),
      400,
    );
  }
  if (!c.env.GOOGLE_CLIENT_ID || !c.env.GOOGLE_CLIENT_SECRET) {
    return pageResponse(c, page('Sign-in unavailable', 'Google sign-in is not configured.'), 503);
  }

  let codeVerifier: string | undefined;
  try {
    const stateRecord = JSON.parse(stateRaw) as { codeVerifier?: string };
    codeVerifier = stateRecord.codeVerifier;
  } catch {
    // A malformed state record cannot complete PKCE; Google rejects the exchange.
  }

  try {
    const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: { 'content-type': 'application/x-www-form-urlencoded' },
      signal: AbortSignal.timeout(10_000),
      body: new URLSearchParams({
        code,
        client_id: c.env.GOOGLE_CLIENT_ID,
        client_secret: c.env.GOOGLE_CLIENT_SECRET,
        redirect_uri: redirectUri(c.env),
        grant_type: 'authorization_code',
        ...(codeVerifier ? { code_verifier: codeVerifier } : {}),
      }),
    });
    if (!tokenResponse.ok) {
      logger.warn('google.token_exchange_failed', { status: tokenResponse.status });
      throw new Error('Google token exchange failed');
    }
    const tokens = (await tokenResponse.json()) as { access_token?: string };
    if (!tokens.access_token) throw new Error('Google did not return an access token');

    const infoResponse = await fetch('https://openidconnect.googleapis.com/v1/userinfo', {
      headers: { authorization: `Bearer ${tokens.access_token}` },
      signal: AbortSignal.timeout(10_000),
    });
    if (!infoResponse.ok) throw new Error('Google userinfo request failed');
    const info = (await infoResponse.json()) as {
      sub?: string;
      email?: string;
      email_verified?: boolean;
      name?: string;
    };
    const sub = info.sub?.trim();
    const email = info.email?.trim().toLowerCase();
    if (!sub || !email || info.email_verified !== true) {
      throw new Error('Google account has no verified email');
    }

    const now = nowMs();
    let user = await first<UserRow>(
      c.env.DB,
      'SELECT * FROM users WHERE google_sub=? AND deleted_at IS NULL',
      sub,
    );
    if (!user) {
      const byEmail = await first<UserRow>(
        c.env.DB,
        'SELECT * FROM users WHERE email=? COLLATE NOCASE AND deleted_at IS NULL',
        email,
      );
      if (byEmail) {
        if (byEmail.google_sub && byEmail.google_sub !== sub) {
          throw new Error('This email is linked to a different Google account');
        }
        await run(
          c.env.DB,
          'UPDATE users SET google_sub=?, email_verified_at=? WHERE id=?',
          sub,
          now,
          byEmail.id,
        );
        user = { ...byEmail, google_sub: sub, email_verified_at: now };
      } else {
        const id = ulid(now);
        const displayName = (info.name?.trim() || email.split('@')[0] || 'Shopper').slice(0, 80);
        await run(
          c.env.DB,
          `INSERT INTO users (id, email, email_verified_at, password_hash, display_name, color, locale, google_sub, created_at)
           VALUES (?, ?, ?, 'google-oauth', ?, ?, 'en', ?, ?)`,
          id,
          email,
          now,
          displayName,
          personColor(email),
          sub,
          now,
        );
        user = {
          id,
          email,
          email_verified_at: now,
          password_hash: 'google-oauth',
          display_name: displayName,
          color: personColor(email),
          locale: 'en',
          google_sub: sub,
          created_at: now,
          deleted_at: null,
        };
      }
    }

    const session = await createSession(c.env, user.id, 'Google sign-in', 'web');
    const login: LoginRecord = {
      token: session.token,
      expiresAt: session.expiresAt,
      user: publicUser(user),
    };
    await c.env.CACHE.put(`google:login:${state}`, JSON.stringify(login), {
      expirationTtl: 300,
    });
    await c.env.CACHE.delete(stateKey);
    return pageResponse(
      c,
      page('Signed in', 'You can close this window and return to Cartwise.', true),
    );
  } catch (e) {
    logger.warn('google.callback_failed', { error: (e as Error).message });
    await storeError(c.env, state, 'Google sign-in could not be completed. Try again.');
    await c.env.CACHE.delete(stateKey);
    return pageResponse(
      c,
      page(
        'Sign-in failed',
        'Google sign-in could not be completed. Close this window and try again.',
      ),
      400,
    );
  }
});

googleAuthRoutes.post('/poll', async (c) => {
  await rateLimit(c, 'general', `google_poll:${clientIp(c)}`);
  const body = await readJson(c, PollBody);
  const stateKey = `google:state:${body.state}`;
  const loginKey = `google:login:${body.state}`;
  const loginRaw = await c.env.CACHE.get(loginKey);
  if (!loginRaw) {
    const stillWaiting = await c.env.CACHE.get(stateKey);
    if (!stillWaiting) {
      return c.json(
        {
          error: {
            code: 'google_login_expired',
            message: 'Google sign-in expired. Start again.',
          },
        },
        404,
      );
    }
    return c.json({ status: 'pending' }, 202);
  }
  await c.env.CACHE.delete(loginKey);
  const login = JSON.parse(loginRaw) as LoginRecord;
  if (login.error || !login.token || !login.user || !login.expiresAt) {
    throw new HttpError(400, 'google_auth_failed', login.error ?? 'Google sign-in failed');
  }
  return c.json({
    status: 'ok',
    user: login.user,
    session: { token: login.token, expiresAt: login.expiresAt },
  });
});
