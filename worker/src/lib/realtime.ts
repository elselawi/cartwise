import type { Env } from '../env';
import { logger } from './logger';

/** Fire-and-forget notification to every connected device of a house. */
export async function notifyHouse(
  env: Env,
  houseId: string,
  opts: { seq?: number; aiState?: string } = {},
): Promise<void> {
  try {
    const stub = env.HOUSE_ROOM.get(env.HOUSE_ROOM.idFromName(houseId));
    const body = JSON.stringify({
      seq: opts.seq ?? null,
      aiState: opts.aiState ?? null,
    });
    await stub.fetch(
      new Request('https://house-room/notify', {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-house-id': houseId },
        body,
      }),
    );
  } catch (e) {
    logger.warn('realtime.notify_failed', { houseId, error: (e as Error).message });
  }
}
