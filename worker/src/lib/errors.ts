export type ErrorCode =
  | 'unauthorized'
  | 'forbidden'
  | 'not_found'
  | 'conflict'
  | 'resync_required'
  | 'validation'
  | 'upgrade_required'
  | 'rate_limited'
  | 'ai_unavailable'
  | 'google_auth_failed'
  | 'google_not_configured'
  | 'google_login_expired'
  | 'limit_items'
  | 'limit_lists'
  | 'limit_stores'
  | 'limit_members'
  | 'limit_houses'
  | 'server_error';

export class HttpError extends Error {
  constructor(
    readonly status: number,
    readonly code: ErrorCode,
    message: string,
    readonly details?: Record<string, unknown>,
  ) {
    super(message);
    this.name = 'HttpError';
  }
}

export const badRequest = (message: string, details?: Record<string, unknown>) =>
  new HttpError(422, 'validation', message, details);
export const unauthorized = (message = 'Sign in to continue') =>
  new HttpError(401, 'unauthorized', message);
export const forbidden = (message = 'You cannot do that') => new HttpError(403, 'forbidden', message);
export const notFound = (message = 'Not found') => new HttpError(404, 'not_found', message);
export const conflict = (message: string, details?: Record<string, unknown>) =>
  new HttpError(409, 'conflict', message, details);
export const rateLimited = (message = 'Too many requests. Try again shortly.') =>
  new HttpError(429, 'rate_limited', message);
export const aiUnavailable = (reason: 'no_key' | 'key_error' | 'paused_budget') =>
  new HttpError(409, 'ai_unavailable', 'AI is not available', { reason });
