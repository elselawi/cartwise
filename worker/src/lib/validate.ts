import type { Context } from 'hono';
import { z } from 'zod';
import { HttpError } from './errors';

export async function readJson<T extends z.ZodType>(c: Context, schema: T): Promise<z.infer<T>> {
  let raw: unknown;
  try {
    raw = await c.req.json();
  } catch {
    throw new HttpError(422, 'validation', 'Request body must be valid JSON');
  }
  return parse(schema, raw);
}

export function parse<T extends z.ZodType>(schema: T, value: unknown): z.infer<T> {
  const result = schema.safeParse(value);
  if (!result.success) {
    const issues = result.error.issues.map((i) => ({
      path: i.path.join('.'),
      message: i.message,
      code: i.code,
    }));
    throw new HttpError(422, 'validation', issues[0]?.message ?? 'Invalid request', { issues });
  }
  return result.data;
}

export function query(c: Context, key: string, maxLength = 200): string | null {
  const value = c.req.query(key);
  if (typeof value !== 'string') return null;
  return value.slice(0, maxLength);
}

export const IdSchema = z.string().min(8).max(64).regex(/^[A-Za-z0-9_-]+$/);
export const UlidSchema = z.string().regex(/^[0-9A-HJKMNP-TV-Z]{26}$/, 'Expected a ULID');
export const EmailSchema = z.string().trim().toLowerCase().email().max(254);
export const PasswordSchema = z.string().min(10).max(200);
export const DisplayNameSchema = z.string().trim().min(1).max(60);
export const LanguageSchema = z.enum(['en', 'ar']);
export const AisleSchema = z.string().min(1).max(40);
export const UnitSchema = z.enum([
  'pcs',
  'g',
  'kg',
  'ml',
  'l',
  'pack',
  'dozen',
  'box',
  'bottle',
  'can',
  'jar',
  'bag',
  'roll',
  'bunch',
  'loaf',
  'tray',
  'tube',
]);
