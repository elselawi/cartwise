/**
 * Seeds the global catalog with common supermarket items, one LLM call per
 * aisle. Requires SERVICE_OPENROUTER_KEY. Photos are generated lazily by the
 * photo queue when a house first needs them (same shared cache, lower up-front
 * spend); this script can run before or after launch.
 *
 * Usage: SERVICE_OPENROUTER_KEY=... tsx scripts/seed-catalog.ts [--remote] [--dry-run]
 */
import { execFileSync } from 'node:child_process';
import { mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { createHash } from 'node:crypto';
import { AISLES } from '../src/domain/aisles.g';

const key = process.env.SERVICE_OPENROUTER_KEY;
if (!key) throw new Error('SERVICE_OPENROUTER_KEY is required');
const remote = process.argv.includes('--remote');
const dryRun = process.argv.includes('--dry-run');
const model = process.env.SEED_MODEL ?? 'deepseek/deepseek-v4.1-flash-20261017';
const CROCKFORD = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

function base32(bytes: Buffer): string {
  let bits = 0;
  let value = 0;
  let out = '';
  for (const byte of bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out += CROCKFORD[(value >>> (bits - 5)) & 31];
      bits -= 5;
    }
  }
  if (bits > 0) out += CROCKFORD[(value << (5 - bits)) & 31];
  return out;
}

function normalize(text: string): string {
  return text.normalize('NFKC').toLowerCase().trim().replace(/[^\p{L}\p{N}\s+'-]/gu, '').replace(/\s+/g, ' ').trim();
}

function canonicalKey(name: string): string {
  return base32(createHash('sha256').update(normalize(name), 'utf8').digest()).slice(0, 16);
}

const q = (value: string) => `'${value.replace(/'/g, "''")}'`;

async function listItems(aisleId: string, criteria: string): Promise<string[]> {
  const body = {
    model,
    messages: [
      {
        role: 'system',
        content:
          'You list supermarket products. Return JSON only: {"items":["generic english name", ...]}. ' +
          'Names are singular or mass nouns, lowercase, brand-free, no quantities. Exactly 50 distinct items.',
      },
      {
        role: 'user',
        content: `Aisle: ${aisleId}. Criteria: ${criteria}. List the 50 most common products a household buys worldwide in this aisle.`,
      },
    ],
    response_format: { type: 'json_object' },
    reasoning: { enabled: false },
    temperature: 0.3,
    max_tokens: 900,
  };
  for (let attempt = 0; attempt < 2; attempt++) {
    const res = await fetch('https://openrouter.ai/api/v1/chat/completions', {
      method: 'POST',
      headers: {
        authorization: `Bearer ${key}`,
        'content-type': 'application/json',
        'HTTP-Referer': 'https://cartwise.example',
        'X-Title': 'Cartwise seeding',
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) throw new Error(`OpenRouter ${res.status}: ${await res.text()}`);
    const json = (await res.json()) as { choices?: Array<{ message?: { content?: string } }> };
    const content = json.choices?.[0]?.message?.content ?? '';
    try {
      const parsed = JSON.parse(content.replace(/^```(?:json)?\s*/i, '').replace(/```$/, '')) as { items?: unknown };
      const rawItems = (parsed.items as unknown[] | undefined) ?? [];
      const items = rawItems.filter((x): x is string => typeof x === 'string');
      if (items.length > 0) return items.slice(0, 50);
    } catch {
      // retry once
    }
  }
  throw new Error(`No items returned for ${aisleId}`);
}

async function main() {
  const statements: string[] = [];
  let total = 0;
  for (const aisle of AISLES) {
    const names = await listItems(aisle.id, aisle.criteria);
    for (const name of names) {
      const clean = name.normalize('NFKC').toLowerCase().trim().slice(0, 80);
      if (!clean) continue;
      const keyValue = canonicalKey(clean);
      statements.push(
        `INSERT INTO catalog_items (canonical_key,name_en,aisle_id,aisle_conf,aisle_source,photo_status,created_at,last_used_at)
         VALUES (${q(keyValue)},${q(clean)},${q(aisle.id)},0.9,'jev','none',${Date.now()},${Date.now()})
         ON CONFLICT(canonical_key) DO UPDATE SET aisle_id=excluded.aisle_id, aisle_conf=excluded.aisle_conf;`,
      );
      statements.push(`DELETE FROM catalog_fts WHERE canonical_key=${q(keyValue)};`);
      statements.push(`INSERT INTO catalog_fts (name_en, canonical_key) VALUES (${q(clean)},${q(keyValue)});`);
      total++;
    }
    console.log(`${aisle.id}: ${names.length} items`);
  }
  if (dryRun) {
    console.log(`${total} items prepared (dry run)`);
    return;
  }
  const dir = mkdtempSync(join(tmpdir(), 'cartwise-catalog-'));
  for (let i = 0; i < statements.length; i += 4000) {
    const file = join(dir, `catalog-${i / 4000}.sql`);
    writeFileSync(file, statements.slice(i, i + 4000).join('\n'));
    execFileSync(
      'pnpm',
      ['exec', 'wrangler', 'd1', 'execute', 'DB', remote ? '--remote' : '--local', `--file=${file}`, '-y'],
      { stdio: 'inherit', cwd: join(import.meta.dirname, '..') },
    );
  }
  console.log(`Seeded ${total} catalog items.`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
