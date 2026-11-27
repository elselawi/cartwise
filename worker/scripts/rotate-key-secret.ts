/**
 * Re-encrypts every house key with the current KEY_ENC_SECRET.
 * Runbook: set KEY_ENC_SECRET_PREV to the old value, deploy, run this script,
 * verify, then delete KEY_ENC_SECRET_PREV.
 *
 * Env: CLOUDFLARE_ACCOUNT_ID, CLOUDFLARE_API_TOKEN, D1_DATABASE_ID,
 *      KEY_ENC_SECRET (new), KEY_ENC_SECRET_PREV (old)
 */
import { decryptHouseKey, encryptHouseKey } from '../src/lib/crypto';

const account = process.env.CLOUDFLARE_ACCOUNT_ID;
const token = process.env.CLOUDFLARE_API_TOKEN;
const database = process.env.D1_DATABASE_ID;
const nextSecret = process.env.KEY_ENC_SECRET;
const previousSecret = process.env.KEY_ENC_SECRET_PREV;
if (!account || !token || !database || !nextSecret) {
  throw new Error('CLOUDFLARE_ACCOUNT_ID, CLOUDFLARE_API_TOKEN, D1_DATABASE_ID and KEY_ENC_SECRET are required');
}
const dryRun = process.argv.includes('--dry-run');

const endpoint = `https://api.cloudflare.com/client/v4/accounts/${account}/d1/database/${database}/query`;

async function sql<T>(query: string, params: unknown[] = []): Promise<T[]> {
  const res = await fetch(endpoint, {
    method: 'POST',
    headers: { authorization: `Bearer ${token}`, 'content-type': 'application/json' },
    body: JSON.stringify({ sql: query, params }),
  });
  if (!res.ok) throw new Error(`D1 ${res.status}: ${await res.text()}`);
  const json = (await res.json()) as { result?: Array<{ results?: T[] }>; errors?: unknown };
  if (json.errors) throw new Error(JSON.stringify(json.errors));
  return json.result?.[0]?.results ?? [];
}

interface SecretRow {
  house_id: string;
  key_ciphertext: string;
  key_version: number;
}

function bytesFrom(value: string): Uint8Array {
  if (value.startsWith('\\x')) {
    const hex = value.slice(2);
    return Uint8Array.from(hex.match(/.{2}/g)?.map((b) => parseInt(b, 16)) ?? []);
  }
  const binary = Buffer.from(value, 'base64');
  return new Uint8Array(binary);
}

async function main() {
  const newSecret = nextSecret as string;
  const rows = await sql<SecretRow>('SELECT house_id, key_ciphertext, key_version FROM house_secrets');
  let rotated = 0;
  let failed = 0;
  for (const row of rows) {
    const blob = bytesFrom(row.key_ciphertext);
    let plaintext: string | null = null;
    if (previousSecret) {
      try {
        plaintext = await decryptHouseKey(previousSecret, row.house_id, blob);
      } catch {
        // Maybe already rotated.
      }
    }
    if (plaintext === null) {
      try {
        plaintext = await decryptHouseKey(newSecret, row.house_id, blob);
        console.log(`skip ${row.house_id}: already on the current secret`);
        continue;
      } catch {
        failed++;
        console.error(`FAILED ${row.house_id}: cannot decrypt with either secret`);
        continue;
      }
    }
    const next = await encryptHouseKey(newSecret, row.house_id, plaintext);
    if (!dryRun) {
      await sql(
        'UPDATE house_secrets SET key_ciphertext = ?, key_version = key_version + 1, validated_at = ? WHERE house_id = ?',
        [Array.from(next), Date.now(), row.house_id],
      );
    }
    rotated++;
  }
  console.log(`${dryRun ? 'Would rotate' : 'Rotated'} ${rotated}/${rows.length} keys; ${failed} could not be decrypted.`);
  if (failed > 0) process.exitCode = 1;
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
