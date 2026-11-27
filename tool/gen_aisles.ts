/**
 * Generates the aisle constants for Dart, TypeScript and the asset JSON from
 * contracts/aisles.yaml. Run: node tool/gen_aisles.ts [--check]
 */
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { parse } from 'yaml';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const check = process.argv.includes('--check');

interface Aisle {
  id: string;
  emoji: string;
  labels: Record<string, string>;
  criteria: string;
}

const parsed = parse(readFileSync(resolve(root, 'contracts/aisles.yaml'), 'utf8')) as {
  version: number;
  aisles: Aisle[];
};

if (!parsed?.aisles?.length || parsed.aisles.length !== 24) {
  throw new Error(`Expected 24 aisles, got ${parsed?.aisles?.length}`);
}
const ids = new Set<string>();
for (const a of parsed.aisles) {
  if (!/^[a-z][a-z0-9_]*$/.test(a.id)) throw new Error(`Bad aisle id ${a.id}`);
  if (ids.has(a.id)) throw new Error(`Duplicate aisle id ${a.id}`);
  ids.add(a.id);
  if (!a.labels.en || !a.labels.ar) throw new Error(`Aisle ${a.id} needs en+ar labels`);
  if (!a.emoji) throw new Error(`Aisle ${a.id} needs an emoji`);
}
if (!ids.has('other')) throw new Error('A missing `other` aisle breaks the fallback');

const q = (s: string) => `'${s.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;
const dq = (s: string) => JSON.stringify(s);

const dart = `// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: contracts/aisles.yaml. Regenerate with \`pnpm gen\`.

class Aisle {
  const Aisle({
    required this.id,
    required this.emoji,
    required this.labels,
    required this.criteria,
  });

  final String id;
  final String emoji;
  final Map<String, String> labels;
  final String criteria;

  String label(String locale) => labels[locale] ?? labels['en'] ?? id;
}

const int kAislesVersion = ${parsed.version};

const List<Aisle> kAisles = <Aisle>[
${parsed.aisles
  .map(
    (a) =>
      `  Aisle(id: ${dq(a.id)}, emoji: ${dq(a.emoji)}, labels: ${'<String, String>{' +
        Object.entries(a.labels)
          .map(([k, v]) => `${dq(k)}: ${dq(v)}`)
          .join(', ')}${'}'}, criteria: ${dq(a.criteria)}),`,
  )
  .join('\n')}
];

const List<String> kAisleIds = <String>[
${parsed.aisles.map((a) => `  ${dq(a.id)},`).join('\n')}
];

const Map<String, String> kAisleEmoji = <String, String>{
${parsed.aisles.map((a) => `  ${dq(a.id)}: ${dq(a.emoji)},`).join('\n')}
};

const String kDefaultAisleId = 'other';

String aisleLabel(String id, String locale) {
  for (final Aisle a in kAisles) {
    if (a.id == id) return a.label(locale);
  }
  return id;
}
`;

const ts = `// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: contracts/aisles.yaml. Regenerate with \`pnpm gen\`.

export const AISLES_VERSION = ${parsed.version} as const;

export interface AisleDef {
  readonly id: string;
  readonly emoji: string;
  readonly labels: { readonly en: string; readonly ar: string };
  readonly criteria: string;
}

export const AISLES = [
${parsed.aisles
  .map(
    (a) =>
      `  { id: ${dq(a.id)}, emoji: ${dq(a.emoji)}, labels: { en: ${dq(a.labels.en)}, ar: ${dq(
        a.labels.ar,
      )} }, criteria: ${dq(a.criteria)} },`,
  )
  .join('\n')}
] as const satisfies readonly AisleDef[];

export const AISLE_IDS = [
${parsed.aisles.map((a) => `  ${dq(a.id)},`).join('\n')}
] as const;

export type AisleId = (typeof AISLE_IDS)[number];

export const AISLE_CRITERIA: readonly string[] = AISLES.map((a) => a.criteria);

export const DEFAULT_AISLE: AisleId = 'other';

const BY_ID = new Map<string, AisleDef>(AISLES.map((a) => [a.id, a]));
export function isAisleId(value: unknown): value is AisleId {
  return typeof value === 'string' && BY_ID.has(value);
}
export function aisleDef(id: string): AisleDef | undefined {
  return BY_ID.get(id);
}
/** The 24 criteria in default walking order (cold items last, other last). */
export const DEFAULT_SECTION_ORDER: readonly AisleId[] = AISLE_IDS;
`;

const json = JSON.stringify(
  {
    version: parsed.version,
    aisles: parsed.aisles.map((a) => ({
      id: a.id,
      emoji: a.emoji,
      labels: a.labels,
      criteria: a.criteria,
    })),
  },
  null,
  2,
);

const outputs: Array<[string, string]> = [
  ['app/lib/core/generated/aisles.g.dart', dart],
  ['app/assets/data/aisles.json', json + '\n'],
  ['worker/src/domain/aisles.g.ts', ts],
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
      console.error(`gen_aisles: ${rel} is out of date`);
      failed = true;
    }
  } else {
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, content);
    console.log(`wrote ${rel}`);
  }
}
if (failed) process.exit(1);
