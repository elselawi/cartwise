/**
 * Builds starter golden sets from the curated catalog seed. These are a
 * starting point: review and extend labels by hand before trusting the
 * nightly gates (see plan §9.6).
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const outDir = resolve(root, 'contracts/ai-evals');
mkdirSync(outDir, { recursive: true });
const seed = JSON.parse(readFileSync(resolve(root, 'app/assets/data/catalog_seed.json'), 'utf8')) as Array<{
  n: string;
  a: string;
  k: string;
}>;

const write = (name: string, rows: unknown[]) =>
  writeFileSync(resolve(outDir, name), rows.map((r) => JSON.stringify(r)).join('\n') + '\n');

// 1. Aisle accuracy — 200 curated items spread across all 24 aisles.
const byAisle = new Map<string, typeof seed>();
for (const item of seed) {
  const list = byAisle.get(item.a) ?? [];
  list.push(item);
  byAisle.set(item.a, list);
}
const aisleRows: Array<{ item: string; aisle: string }> = [];
let cursor = 0;
const aisleKeys = [...byAisle.keys()];
while (aisleRows.length < 200) {
  const list = byAisle.get(aisleKeys[cursor % aisleKeys.length]!)!;
  const item = list[Math.floor(cursor / aisleKeys.length)];
  if (!item) break;
  aisleRows.push({ item: item.n, aisle: item.a });
  cursor++;
}
write('aisle_200.jsonl', aisleRows);

// 2. Importance — household context and notes.
const households = [
  { adults: 2, children: 1, babies: 1, pets: 0, diet: [] },
  { adults: 2, children: 2, babies: 0, pets: 1, diet: ['halal'] },
  { adults: 1, children: 0, babies: 0, pets: 0, diet: ['vegetarian'] },
  { adults: 4, children: 0, babies: 0, pets: 2, diet: [] },
];
const importanceRows = seed.slice(0, 100).map((item, index) => {
  const must = ['baby', 'health_pharmacy'].includes(item.a);
  const should = ['produce', 'dairy_eggs', 'pantry', 'bakery', 'household_cleaning', 'personal_care'].includes(item.a);
  const level = must ? (index % 3 === 0 ? 'must' : 'must') : should ? (index % 5 === 0 ? 'must' : 'should') : index % 4 === 0 ? 'should' : 'nice';
  return {
    item: item.n,
    household: households[index % households.length],
    note: index % 7 === 0 ? 'urgent, we ran out' : index % 11 === 0 ? 'for the weekend' : null,
    level,
  };
});
write('importance_100.jsonl', importanceRows);

// 3. Duplicate pairs — same product variants and hard negatives.
const pairs: Array<{ a: string; b: string; same: boolean }> = [];
for (const item of seed) {
  const words = item.n.split(' ');
  if (words.length > 1) pairs.push({ a: item.n, b: words.slice(-1)[0]!, same: true });
  if (pairs.length >= 60) break;
}
for (let i = 0; i < 40; i++) {
  const a = seed[i * 3];
  const b = seed[i * 3 + 1];
  if (a && b && a.a === b.a && a.n !== b.n) pairs.push({ a: a.n, b: b.n, same: false });
}
write('dup_pairs_100.jsonl', pairs.slice(0, 100));

// 4. Substitute pairs — same aisle, different products.
const subst: Array<{ original: string; alternative: string; substitutable: boolean; diet: string[] }> = [];
for (const [aisle, list] of byAisle) {
  for (let i = 0; i + 1 < list.length && subst.length < 70; i += 2) {
    subst.push({ original: list[i]!.n, alternative: list[i + 1]!.n, substitutable: true, diet: [] });
  }
}
for (let i = 0; i < 30; i++) {
  const a = seed[i];
  const b = seed[seed.length - 1 - i];
  if (a && b) subst.push({ original: a.n, alternative: b.n, substitutable: false, diet: [] });
}
write('subst_pairs_100.jsonl', subst.slice(0, 100));

// 5. Enrichment — raw text variants across three countries.
const prefixes = ['', '2 kg ', '3x ', '1 l ', '500 g ', '½ dozen ', '6 ', '1 pack ', 'x2 ', '2,5 kg '];
const contexts = [
  { country: 'DE', city: 'Berlin', currency: 'EUR', language: 'de' },
  { country: 'AE', city: 'Dubai', currency: 'AED', language: 'ar' },
  { country: 'US', city: 'New York', currency: 'USD', language: 'en' },
];
const enrich: Array<Record<string, unknown>> = [];
for (let i = 0; i < 150; i++) {
  const item = seed[(i * 7) % seed.length]!;
  const prefix = prefixes[i % prefixes.length]!;
  enrich.push({
    raw_text: `${prefix}${item.n}`,
    context: contexts[i % contexts.length],
    expect_name_en: item.n,
    expect_aisle: item.a,
  });
}
write('enrich_150.jsonl', enrich);

console.log('wrote contract golden sets');
