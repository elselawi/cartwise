/**
 * Generates country constants from contracts/countries.tsv (parsed from the
 * GeoNames countryInfo.txt dump, CC-BY 4.0, plus ISO-4217 exponents).
 * Run: node tool/gen_countries.ts [--check]
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const check = process.argv.includes('--check');

interface Country {
  iso2: string;
  name: string;
  currency: string;
  currencyExp: number;
  languages: string[];
  timezone: string;
  flag: string;
  priceTier: 'A' | 'B';
}

const text = readFileSync(resolve(root, 'contracts/countries.tsv'), 'utf8');
const lines = text.split('\n').filter((l) => l.trim().length > 0);
const header = lines.shift()!.split('\t');
const idx = (name: string) => {
  const i = header.indexOf(name);
  if (i < 0) throw new Error(`countries.tsv is missing column ${name}`);
  return i;
};
const countries: Country[] = lines.map((line) => {
  const p = line.split('\t');
  const c: Country = {
    iso2: p[idx('iso2')],
    name: p[idx('name')],
    currency: p[idx('currency')],
    currencyExp: Number(p[idx('currency_exp')]),
    languages: JSON.parse(p[idx('languages')]) as string[],
    timezone: p[idx('timezone')],
    flag: p[idx('flag')],
    priceTier: p[idx('price_tier')] as 'A' | 'B',
  };
  if (!/^[A-Z]{2}$/.test(c.iso2)) throw new Error(`Bad ISO2 ${c.iso2}`);
  if (!/^[A-Z]{3}$/.test(c.currency)) throw new Error(`Bad currency ${c.currency}`);
  if (![0, 2, 3, 4].includes(c.currencyExp)) throw new Error(`Bad exponent for ${c.iso2}`);
  if (!c.languages.includes('en') || !c.languages.includes('ar')) {
    throw new Error(`Launch languages are en+ar (${c.iso2})`);
  }
  return c;
});
if (countries.length < 200) throw new Error('Country list looks truncated');
if (new Set(countries.map((c) => c.iso2)).size !== countries.length) {
  throw new Error('Duplicate ISO2 codes');
}

const q = (s: string) => `'${s.replace(/'/g, "''")}'`;
const dq = (s: string) => JSON.stringify(s);

const json = JSON.stringify(
  countries.map((c) => ({
    iso2: c.iso2,
    name: c.name,
    currency: c.currency,
    currencyExp: c.currencyExp,
    languages: c.languages,
    timezone: c.timezone,
    flag: c.flag,
    priceTier: c.priceTier,
  })),
  null,
  2,
);

const ts = `// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: contracts/countries.tsv (GeoNames countryInfo.txt, CC-BY 4.0).
// Regenerate with \`pnpm gen\`.

export interface CountryDef {
  readonly iso2: string;
  readonly name: string;
  readonly currency: string;
  readonly currencyExp: number;
  readonly languages: readonly string[];
  readonly timezone: string;
  readonly flag: string;
  readonly priceTier: 'A' | 'B';
}

export const COUNTRIES: readonly CountryDef[] = [
${countries
  .map(
    (c) =>
      `  { iso2: ${dq(c.iso2)}, name: ${dq(c.name)}, currency: ${dq(c.currency)}, currencyExp: ${
        c.currencyExp
      }, languages: ${JSON.stringify(c.languages)}, timezone: ${dq(c.timezone)}, flag: ${dq(
        c.flag,
      )}, priceTier: ${dq(c.priceTier)} },`,
  )
  .join('\n')}
] as const;

const BY_ISO = new Map<string, CountryDef>(COUNTRIES.map((c) => [c.iso2, c]));
export function countryDef(iso2: string): CountryDef | undefined {
  return BY_ISO.get(iso2.toUpperCase());
}
`;

const sql = `-- GENERATED from contracts/countries.tsv - do not edit by hand.
-- GeoNames countryInfo.txt (CC-BY 4.0) plus ISO-4217 minor-unit exponents.
INSERT OR REPLACE INTO countries (iso2, name, currency, currency_exp, languages, timezone, flag, price_tier) VALUES
${countries
  .map(
    (c) =>
      `  (${q(c.iso2)}, ${q(c.name)}, ${q(c.currency)}, ${c.currencyExp}, ${q(
        JSON.stringify(c.languages),
      )}, ${q(c.timezone)}, ${q(c.flag)}, ${q(c.priceTier)})`,
  )
  .join(',\n')};
`;

const outputs: Array<[string, string]> = [
  ['app/assets/data/countries.json', json + '\n'],
  ['worker/src/domain/countries.g.ts', ts],
  ['worker/migrations/0002_countries.sql', sql],
];

let failed = false;
for (const [rel, content] of outputs) {
  const path = resolve(root, rel);
  if (check) {
    let current = '';
    try {
      current = readFileSync(path, 'utf8');
    } catch {
      // missing counts as a diff
    }
    if (current !== content) {
      console.error(`gen_countries: ${rel} is out of date`);
      failed = true;
    }
  } else {
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, content);
    console.log(`wrote ${rel}`);
  }
}
if (failed) process.exit(1);
