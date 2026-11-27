import type { MiddlewareHandler } from 'hono';
import type { AppEnv } from '../types';
import { first } from '../lib/db';
import { forbidden, notFound } from '../lib/errors';
import type { HouseDb } from '../domain/types';

/**
 * Loads the house and the caller's membership. Non-members get 404, never 403,
 * so house existence is not leaked.
 */
export const houseAccess: MiddlewareHandler<AppEnv> = async (c, next) => {
  const hid = c.req.param('hid');
  if (!hid) throw notFound();
  const userId = c.get('userId');
  const member = await first<{ role: 'owner' | 'member' }>(
    c.env.DB,
    'SELECT role FROM house_members WHERE house_id=? AND user_id=? AND removed_at IS NULL',
    hid,
    userId,
  );
  if (!member) throw notFound();
  const house = await first<HouseDb>(
    c.env.DB,
    'SELECT * FROM houses WHERE id=? AND deleted_at IS NULL',
    hid,
  );
  if (!house) throw notFound();
  c.set('house', house);
  c.set('houseId', house.id);
  c.set('role', member.role === 'owner' || house.owner_id === userId ? 'owner' : 'member');
  await next();
};

export function requireOwner(c: { get: (key: 'role') => 'owner' | 'member' }): void {
  if (c.get('role') !== 'owner') {
    throw forbidden('Only the house owner can do that');
  }
}
