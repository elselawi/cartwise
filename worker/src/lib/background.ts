import type { Context } from 'hono';

/** Runs work after the response without failing the request in tests. */
export function background(c: Context, task: Promise<unknown>): void {
  const guarded = task.catch(() => undefined);
  try {
    c.executionCtx.waitUntil(guarded);
  } catch {
    void guarded;
  }
}
