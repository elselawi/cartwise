import type { Env } from '../env';
import { run } from '../lib/db';
import { ulid } from '../lib/ids';

export async function audit(
  env: Env,
  houseId: string | null,
  actorUserId: string | null,
  kind: string,
  payload: Record<string, unknown>,
): Promise<void> {
  try {
    await run(
      env.DB,
      `INSERT INTO audit_events (id, house_id, actor_user_id, kind, payload_json, created_at)
       VALUES (?, ?, ?, ?, ?, ?)`,
      ulid(),
      houseId,
      actorUserId,
      kind,
      JSON.stringify(payload),
      Date.now(),
    );
  } catch {
    // Auditing must never break the request.
  }
}
