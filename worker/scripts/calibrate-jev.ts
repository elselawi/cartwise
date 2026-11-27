/**
 * Runs the aisle golden set against Jev and sweeps the acceptance threshold.
 * Usage: SERVICE_OPENROUTER_KEY=... tsx scripts/calibrate-jev.ts [--limit=200] [--write]
 */
import { readFileSync, writeFileSync, mkdtempSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { AISLE_CRITERIA } from '../src/domain/aisles.g';

const key = process.env.SERVICE_OPENROUTER_KEY;
if (!key) throw new Error('SERVICE_OPENROUTER_KEY is required');
const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '../..');
const limitArg = process.argv.find((a) => a.startsWith('--limit='));
const limit = limitArg ? Number(limitArg.split('=')[1]) : Infinity;
const write = process.argv.includes('--write');
const model = process.env.JEV_MODEL ?? 'typesafe/jev-1.14';

interface Golden {
  item: string;
  aisle: string;
}

const rows: Golden[] = readFileSync(join(root, 'contracts/ai-evals/aisle_200.jsonl'), 'utf8')
  .split('\n')
  .filter(Boolean)
  .slice(0, limit)
  .map((line) => JSON.parse(line) as Golden);

async function decide(item: string): Promise<{ choice: string; confidence: number } | null> {
  const body = {
    model,
    state: { item, note: null, household: { adults: 2, children: 0, babies: 0, pets: 0, diet: [] } },
    questions: {
      aisle: {
        type: 'choice',
        instructions:
          'In a typical supermarket or pharmacy chain, in which section would a shopper find `item`? Judge the product itself; ignore brand names and quantities.',
        criteria: [...AISLE_CRITERIA],
      },
    },
  };
  for (const path of ['/api/alpha/decisions', '/api/v1/systemone']) {
    const res = await fetch(`https://openrouter.ai${path}`, {
      method: 'POST',
      headers: {
        authorization: `Bearer ${key}`,
        'content-type': 'application/json',
        'HTTP-Referer': 'https://cartwise.example',
        'X-Title': 'Cartwise calibration',
      },
      body: JSON.stringify(body),
    });
    if (res.status === 404 || res.status === 410) continue;
    if (!res.ok) throw new Error(`Jev ${res.status}: ${await res.text()}`);
    const json = (await res.json()) as {
      answers?: { aisle?: { choice?: string; confidence?: number; probabilities?: Record<string, number> } };
    };
    const answer = json.answers?.aisle;
    if (!answer?.choice) return null;
    return {
      choice: answer.choice,
      confidence: answer.confidence ?? answer.probabilities?.[answer.choice] ?? 0,
    };
  }
  return null;
}

async function main() {
  const results: Array<Golden & { choice: string | null; confidence: number }> = [];
  let done = 0;
  for (const row of rows) {
    try {
      const answer = await decide(row.item);
      results.push({ ...row, choice: answer?.choice ?? null, confidence: answer?.confidence ?? 0 });
    } catch (e) {
      console.error(`failed ${row.item}: ${(e as Error).message}`);
      results.push({ ...row, choice: null, confidence: 0 });
    }
    done++;
    if (done % 20 === 0) console.log(`${done}/${rows.length}`);
  }
  let best = { threshold: 0.6, accuracy: 0, coverage: 0 };
  for (let t = 0.3; t <= 0.9001; t += 0.05) {
    const accepted = results.filter((r) => r.confidence >= t);
    const correct = accepted.filter((r) => r.choice === r.aisle).length;
    const accuracy = accepted.length ? correct / accepted.length : 0;
    const coverage = results.length ? accepted.length / results.length : 0;
    console.log(`threshold ${t.toFixed(2)} accuracy ${(accuracy * 100).toFixed(1)}% coverage ${(coverage * 100).toFixed(1)}%`);
    if (accuracy > best.accuracy && coverage >= 0.85) best = { threshold: t, accuracy, coverage };
  }
  console.log(`recommended threshold ${best.threshold.toFixed(2)} (accuracy ${(best.accuracy * 100).toFixed(1)}%, coverage ${(best.coverage * 100).toFixed(1)}%)`);
  if (write) {
    const dir = mkdtempSync(join(tmpdir(), 'cartwise-calibration-'));
    const file = join(dir, 'thresholds.sql');
    writeFileSync(
      file,
      `UPDATE ai_config SET value_json = json_set(value_json, '$.thresholds.aisleAccept', ${best.threshold.toFixed(2)}), updated_at = ${Date.now()} WHERE key='jev';\n`,
    );
    execFileSync('pnpm', ['exec', 'wrangler', 'd1', 'execute', 'DB', '--remote', `--file=${file}`, '-y'], {
      stdio: 'inherit',
      cwd: join(root, 'worker'),
    });
  }
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
