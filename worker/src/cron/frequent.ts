import type { Env } from '../env';
import { all, first, run } from '../lib/db';
import { nowMs, ymUtc } from '../lib/time';
import { loadAiConfig } from '../ai/config';
import { decryptHouseKey } from '../lib/crypto';
import { keyInfo } from '../ai/openrouter';
import { KeyError } from '../ai/errors';
import { notifyHouse } from '../lib/realtime';
import { logger } from '../lib/logger';
import { sendMail } from '../lib/mailer';
import type { UserRow } from '../domain/types';

/** Runs every 15 minutes. */
export async function frequentCron(env: Env): Promise<void> {
  const now = nowMs();
  const ym = ymUtc(now);

  // Month rollover: paused houses resume when a fresh month has spend below budget.
  const paused = await all<{
    id: string;
    ai_budget_usd_micros: number;
    spend: number | null;
    owner_id: string;
  }>(
    env.DB,
    `SELECT h.id, h.ai_budget_usd_micros, s.usd_micros AS spend, h.owner_id
     FROM houses h LEFT JOIN house_spend s ON s.house_id=h.id AND s.ym=?
     WHERE h.ai_state='paused_budget' AND h.deleted_at IS NULL LIMIT 100`,
    ym,
  );
  for (const house of paused) {
    if ((house.spend ?? 0) < house.ai_budget_usd_micros) {
      const seq = (await first<{ seq: number }>(env.DB, 'SELECT seq FROM houses WHERE id=?', house.id))?.seq ?? 0;
      const newSeq = seq + 1;
      await run(env.DB, `UPDATE houses SET ai_state='ok', seq=?, updated_at=? WHERE id=?`, newSeq, now, house.id);
      const items = await all<{ id: string }>(
        env.DB,
        `SELECT id FROM items WHERE house_id=? AND enrich_state='paused_budget' AND deleted_at IS NULL LIMIT 20`,
        house.id,
      );
      for (const item of items) {
        await run(env.DB, `UPDATE items SET enrich_state='pending' WHERE id=?`, item.id);
        try {
          await env.ENRICH_Q.send({ kind: 'enrich', houseId: house.id, itemId: item.id, reason: 'retry' });
        } catch {
          // next tick
        }
      }
      await notifyHouse(env, house.id, { seq: newSeq, aiState: 'ok' });
      logger.info('cron.budget_resumed', { houseId: house.id });
    }
  }

  // Retry failed photos after 24h, up to 3 attempts.
  const failedPhotos = await all<{ canonical_key: string; photo_attempts: number }>(
    env.DB,
    `SELECT canonical_key, photo_attempts FROM catalog_items
     WHERE photo_status='failed' AND photo_attempts<3 LIMIT 20`,
  );
  for (const photo of failedPhotos) {
    if (photo.photo_attempts >= 3) continue;
    const cas = await run(
      env.DB,
      `UPDATE catalog_items SET photo_status='pending'
       WHERE canonical_key=? AND photo_status='failed' AND photo_attempts=?`,
      photo.canonical_key,
      photo.photo_attempts,
    );
    if ((cas.meta.changes ?? 0) > 0) {
      try {
        await env.PHOTO_Q.send({ kind: 'photo', canonicalKey: photo.canonical_key });
      } catch {
        // next tick
      }
    }
  }

  // Key credit check at most every 6 hours.
  try {
    const last = await env.CACHE.get('cron:keycheck');
    if (!last) {
      await checkKeys(env);
      await env.CACHE.put('cron:keycheck', String(now), { expirationTtl: 6 * 3600 });
    }
  } catch {
    // KV problems must not fail the cron
  }
}

async function checkKeys(env: Env): Promise<void> {
  const houses = await all<{
    id: string;
    owner_id: string;
    key_ciphertext: ArrayBuffer;
    ai_state: string;
  }>(
    env.DB,
    `SELECT h.id, h.owner_id, s.key_ciphertext, h.ai_state
     FROM houses h JOIN house_secrets s ON s.house_id=h.id
     WHERE h.deleted_at IS NULL AND h.last_active_at>? LIMIT 100`,
    nowMs() - 86_400_000,
  );
  for (const house of houses) {
    try {
      const key = await decryptHouseKey(env.KEY_ENC_SECRET, house.id, house.key_ciphertext);
      const info = await keyInfo(key);
      await run(
        env.DB,
        `UPDATE house_secrets SET limit_remaining_usd_micros=?, validated_at=?, status=? WHERE house_id=?`,
        info.limitRemaining != null ? Math.round(info.limitRemaining * 1_000_000) : null,
        nowMs(),
        info.limitRemaining != null && info.limitRemaining <= 0 ? 'out_of_credit' : 'valid',
        house.id,
      );
      if (house.ai_state === 'key_error') {
        await run(env.DB, `UPDATE houses SET ai_state='ok' WHERE id=?`, house.id);
        await notifyHouse(env, house.id, { aiState: 'ok' });
      }
    } catch (e) {
      if (e instanceof KeyError) {
        await run(env.DB, `UPDATE houses SET ai_state='key_error' WHERE id=?`, house.id);
        await run(
          env.DB,
          `UPDATE items SET enrich_state='blocked' WHERE house_id=? AND enrich_state='pending' AND deleted_at IS NULL`,
          house.id,
        );
        await notifyHouse(env, house.id, { aiState: 'key_error' });
        const owner = await first<UserRow>(env.DB, 'SELECT * FROM users WHERE id=?', house.owner_id);
        if (owner) {
          await sendMail(env, {
            to: owner.email,
            subject: 'Cartwise could not use your OpenRouter key',
            text: 'OpenRouter rejected the key for your house. Open House → AI to replace it. Items keep working with local categories meanwhile.',
          }).catch(() => undefined);
        }
        logger.warn('cron.key_error', { houseId: house.id });
      } else {
        logger.warn('cron.key_check_failed', { houseId: house.id, error: (e as Error).message });
      }
    }
  }
}
