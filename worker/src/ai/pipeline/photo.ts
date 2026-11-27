import type { Env } from '../../env';
import { all, first, run } from '../../lib/db';
import { logger } from '../../lib/logger';
import { nowMs } from '../../lib/time';
import { serverHlc } from '../../domain/hlc';
import { loadAiConfig } from '../config';
import { assertFeatureAllowed } from '../budget';
import { BudgetError, KeyError } from '../errors';
import { image } from '../openrouter';
import { imagePrompt } from '../prompts';
import { getHouseKey } from '../../routes/ai';
import { notifyHouse } from '../../lib/realtime';
import { loadHouse } from './common';

export async function processPhoto(env: Env, canonicalKey: string, houseId?: string): Promise<void> {
  const catalog = await first<{
    canonical_key: string;
    name_en: string;
    photo_status: string;
    photo_subject: string | null;
    photo_attempts: number;
  }>(env.DB, 'SELECT * FROM catalog_items WHERE canonical_key=?', canonicalKey);
  if (!catalog) return;
  if (catalog.photo_status === 'ready' || catalog.photo_status === 'blocked_safe') return;

  const chargeHouseId = houseId ?? (await first<{ id: string }>(env.DB, 'SELECT id FROM houses LIMIT 1'))?.id;
  const house = chargeHouseId ? await loadHouse(env, chargeHouseId) : null;
  if (!house) {
    await run(env.DB, `UPDATE catalog_items SET photo_status='none' WHERE canonical_key=?`, canonicalKey);
    return;
  }
  const config = await loadAiConfig(env);
  try {
    await assertFeatureAllowed(env, house, 'photo', config);
  } catch (e) {
    if (e instanceof BudgetError) {
      await run(env.DB, `UPDATE catalog_items SET photo_status='none' WHERE canonical_key=?`, canonicalKey);
      return;
    }
    throw e;
  }
  const photoSubject = catalog.photo_subject?.trim() || catalog.name_en.trim();
  if (!photoSubject) {
    await run(env.DB, `UPDATE catalog_items SET photo_status='none' WHERE canonical_key=?`, canonicalKey);
    return;
  }

  try {
    const apiKey = await getHouseKey(env, house.id);
    const result = await image(
      env,
      { houseId: house.id, feature: 'photo', apiKey },
      { prompt: imagePrompt(photoSubject) },
      config,
    );
    const bytes = await resizeToWebp(env, result.bytes, config.image.size);
    await env.MEDIA.put(`img/${canonicalKey}.webp`, bytes, {
      httpMetadata: { contentType: 'image/webp', cacheControl: 'public, max-age=31536000, immutable' },
    });
    await run(
      env.DB,
      `UPDATE catalog_items SET photo_status='ready', photo_model=?, photo_attempts=photo_attempts+1 WHERE canonical_key=?`,
      result.model,
      canonicalKey,
    );
    const items = await all<{ id: string; house_id: string }>(
      env.DB,
      `SELECT id, house_id FROM items WHERE canonical_key=? AND deleted_at IS NULL AND (photo_source IS NULL OR photo_source<>'user')`,
      canonicalKey,
    );
    const touchedHouses = new Set<string>();
    for (const item of items) {
      const houseRow = await first<{ seq: number; clocks: string }>(
        env.DB,
        'SELECT seq, clocks FROM houses WHERE id=?',
        item.house_id,
      );
      if (!houseRow) continue;
      const seq = houseRow.seq + 1;
      await env.DB.batch([
        env.DB.prepare(
          `UPDATE items SET photo_key=?, photo_source='catalog', seq=?, updated_at=? WHERE id=? AND house_id=?`,
        ).bind(canonicalKey, seq, nowMs(), item.id, item.house_id),
        env.DB.prepare('UPDATE houses SET seq=?, updated_at=? WHERE id=?').bind(seq, nowMs(), item.house_id),
      ]);
      touchedHouses.add(item.house_id);
    }
    for (const hid of touchedHouses) {
      const row = await first<{ seq: number }>(env.DB, 'SELECT seq FROM houses WHERE id=?', hid);
      if (row) await notifyHouse(env, hid, { seq: row.seq });
    }
    logger.info('photo.ready', { canonicalKey, model: result.model });
  } catch (e) {
    const attempts = catalog.photo_attempts + 1;
    await run(
      env.DB,
      `UPDATE catalog_items SET photo_status='failed', photo_attempts=? WHERE canonical_key=?`,
      attempts,
      canonicalKey,
    );
    if (e instanceof KeyError) {
      await run(env.DB, `UPDATE houses SET ai_state='key_error' WHERE id=?`, house.id);
      await notifyHouse(env, house.id, { aiState: 'key_error' });
    }
    logger.warn('photo.failed', { canonicalKey, attempts, error: (e as Error).message });
  }
}

async function resizeToWebp(env: Env, bytes: Uint8Array, size: number): Promise<Uint8Array> {
  try {
    if (!env.IMAGES) return bytes;
    const output = await env.IMAGES.input(new Blob([bytes]).stream())
      .transform({ width: size, height: size, fit: 'cover' })
      .output({ format: 'image/webp', quality: 80 });
    const response = output.response();
    return new Uint8Array(await response.arrayBuffer());
  } catch (e) {
    logger.warn('photo.resize_failed', { error: (e as Error).message });
    return bytes;
  }
}

export function photoReadyKey(canonicalKey: string): string {
  return `img/${canonicalKey}.webp`;
}

export function clockForPhoto(): string {
  return serverHlc();
}
