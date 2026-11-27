import app from './app';
import type { Env } from './env';
import { handleEnrichMessage, handlePhotoMessage } from './queues/handlers';
import { frequentCron } from './cron/frequent';
import { nightlyCron } from './cron/nightly';
import { logger } from './lib/logger';

export { HouseRoom } from './do/HouseRoom';

export default {
  fetch: app.fetch,

  async queue(batch: MessageBatch<unknown>, env: Env): Promise<void> {
    for (const message of batch.messages) {
      const body = message.body as { kind?: string } | null;
      if (body?.kind === 'photo') {
        await handlePhotoMessage(env, message as never);
      } else {
        await handleEnrichMessage(env, message as never);
      }
    }
  },

  async scheduled(controller: ScheduledController, env: Env, ctx: ExecutionContext): Promise<void> {
    logger.info('cron.tick', { cron: controller.cron });
    if (controller.cron.startsWith('10 3')) {
      ctx.waitUntil(nightlyCron(env));
    } else {
      ctx.waitUntil(frequentCron(env));
    }
  },
};
