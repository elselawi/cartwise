import type { Env } from '../env';
import { run } from '../lib/db';
import { nowMs, monthsAgoMs } from '../lib/time';
import { loadAiConfig } from '../ai/config';
import { missingModelSlugs } from '../ai/openrouter';
import { runJevCanary } from '../ai/jev';
import { logger } from '../lib/logger';

/** Runs daily at 03:10 UTC. */
export async function nightlyCron(env: Env): Promise<void> {
  const now = nowMs();
  const tombstoneCutoff = now - 90 * 86_400_000;
  try {
    for (const table of ['items', 'lists', 'stores', 'trips']) {
      await run(
        env.DB,
        `DELETE FROM ${table} WHERE deleted_at IS NOT NULL AND deleted_at<?`,
        tombstoneCutoff,
      );
    }
    await run(env.DB, 'DELETE FROM purchase_history WHERE bought_at<?', monthsAgoMs(24, now));
    await run(env.DB, 'DELETE FROM ai_usage WHERE created_at<?', monthsAgoMs(13, now));
    await run(env.DB, 'DELETE FROM audit_events WHERE created_at<?', monthsAgoMs(24, now));
    await run(env.DB, 'DELETE FROM sessions WHERE expires_at<?', now);
    await run(env.DB, 'DELETE FROM auth_tokens WHERE expires_at<? OR (used_at IS NOT NULL AND used_at<?)', now, monthsAgoMs(1, now));
    await run(
      env.DB,
      'DELETE FROM house_invites WHERE expires_at<? AND expires_at<?',
      now,
      now - 30 * 86_400_000,
    );
    logger.info('cron.nightly_cleanup', {});
  } catch (e) {
    logger.error('cron.nightly_cleanup_failed', { error: (e as Error).message });
  }

  const config = await loadAiConfig(env);
  try {
    const slugs = [
      ...config.llm.chain,
      ...config.image.chain,
      config.jev.model,
      config.jev.fallbackModel,
    ];
    const missing = await missingModelSlugs([...new Set(slugs)]);
    if (missing.length > 0) {
      logger.error('cron.model_slugs_missing', { missing });
    } else {
      logger.info('cron.model_slugs_ok', { count: slugs.length });
    }
  } catch (e) {
    logger.warn('cron.model_check_failed', { error: (e as Error).message });
  }

  try {
    const result = await runJevCanary(env, config);
    logger.info('cron.jev_canary', { ...result });
  } catch (e) {
    logger.error('cron.jev_canary_failed', { error: (e as Error).message });
  }
}
