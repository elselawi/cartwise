import type { Env, EnrichMessage, PhotoMessage } from '../env';
import { logger } from '../lib/logger';
import { enrichItem } from '../ai/pipeline/enrich';
import { processPhoto } from '../ai/pipeline/photo';

export interface QueueMessageLike<T> {
  body: T;
  attempts?: number;
  ack(): void;
  retry(options?: { delaySeconds?: number }): void;
}

export async function handleEnrichMessage(
  env: Env,
  message: QueueMessageLike<EnrichMessage>,
): Promise<void> {
  const body = message.body;
  if (!body || body.kind !== 'enrich' || !body.houseId || !body.itemId) {
    message.ack();
    return;
  }
  try {
    const outcome = await enrichItem(env, body.houseId, body.itemId);
    if (outcome === 'retry') {
      const attempt = message.attempts ?? 1;
      message.retry({ delaySeconds: Math.min(300, 5 * 2 ** attempt) });
      return;
    }
    message.ack();
  } catch (e) {
    logger.error('queue.enrich_failed', {
      houseId: body.houseId,
      itemId: body.itemId,
      error: (e as Error).message,
    });
    const attempt = message.attempts ?? 1;
    message.retry({ delaySeconds: Math.min(300, 5 * 2 ** attempt) });
  }
}

export async function handlePhotoMessage(
  env: Env,
  message: QueueMessageLike<PhotoMessage>,
): Promise<void> {
  const body = message.body;
  if (!body || body.kind !== 'photo' || !body.canonicalKey) {
    message.ack();
    return;
  }
  try {
    await processPhoto(env, body.canonicalKey, body.houseId);
    message.ack();
  } catch (e) {
    logger.error('queue.photo_failed', {
      canonicalKey: body.canonicalKey,
      error: (e as Error).message,
    });
    const attempt = message.attempts ?? 1;
    if (attempt >= 3) message.ack();
    else message.retry({ delaySeconds: Math.min(600, 10 * 2 ** attempt) });
  }
}
