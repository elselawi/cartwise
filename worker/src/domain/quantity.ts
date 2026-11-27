import { unitFromSynonym, type Unit } from './units';

export interface ParsedQuantity {
  quantity: number | null;
  unit: Unit | null;
  text: string;
}


const ARABIC_DIGITS = '٠١٢٣٤٥٦٧٨٩';

function normalizeDigits(value: string): string {
  return value
    .replace(/[٠-٩]/g, (d) => String(ARABIC_DIGITS.indexOf(d)))
    .replace(/[۰-۹]/g, (d) => String('۰۱۲۳۴۵۶۷۸۹'.indexOf(d)))
    .replace(/٫/g, '.');
}

const FRACTIONS: Record<string, number> = {
  '½': 0.5,
  '¼': 0.25,
  '¾': 0.75,
  '⅓': 1 / 3,
  '⅔': 2 / 3,
  '⅕': 0.2,
  '⅖': 0.4,
  '⅗': 0.6,
  '⅘': 0.8,
  '⅙': 1 / 6,
  '⅚': 5 / 6,
  '⅛': 0.125,
  '⅜': 0.375,
  '⅝': 0.625,
  '⅞': 0.875,
};

const FRACTION_CHARS = Object.keys(FRACTIONS).join('');
const NUMBER_RE = new RegExp(
  `^(\\d+\\s*\\/\\s*\\d+|\\d+(?:[.,]\\d+)?|[${FRACTION_CHARS}])(\\s*[x×])?`,
);

function parseNumber(token: string): number | null {
  if (FRACTIONS[token] !== undefined) return FRACTIONS[token]!;
  if (token.includes('/')) {
    const [a, b] = token.split('/').map((value) => Number(value.trim()));
    if (!a || !b) return null;
    return a / b;
  }
  const n = Number(token.replace(',', '.'));
  return Number.isFinite(n) ? n : null;
}

/**
 * Parses a leading (or trailing) quantity and optional unit.
 * Shared vectors live in contracts/fixtures/quantity_vectors.json.
 */
export function parseQuantityPrefix(input: string): ParsedQuantity {
  const original = normalizeDigits(input.trim());
  if (!original) return { quantity: null, unit: null, text: '' };

  const xLead = original.match(/^[x×]\s*(\d+(?:[.,]\d+)?)\s+/i);
  if (xLead) {
    const quantity = Number(xLead[1]!.replace(',', '.'));
    if (Number.isFinite(quantity) && quantity > 0) {
      return { quantity, unit: 'pcs', text: original.slice(xLead[0].length).trim() };
    }
  }

  const m = original.match(NUMBER_RE);
  if (m) {
    const quantity = parseNumber(m[1]!);
    if (quantity === null || quantity <= 0 || quantity >= 1_000_000) {
      return { quantity: null, unit: null, text: original };
    }
    const hasX = Boolean(m[2]);
    const afterNumber = original.slice(m[0].length);
    let unit: Unit | null = hasX ? 'pcs' : null;
    let rest = afterNumber;

    if (!hasX) {
      if (afterNumber.length > 0 && /^[\p{L}]/u.test(afterNumber)) {
        // A unit glued to the number is accepted only if it really is a unit:
        // "2kg tomatoes" parses; "7up" does not.
        const glued = afterNumber.match(/^([\p{L}]+)(?:\s+|$)/u);
        const gluedUnit = glued ? unitFromSynonym(glued[1]!) : null;
        if (!gluedUnit) return { quantity: null, unit: null, text: original };
        unit = gluedUnit;
        rest = afterNumber.slice(glued![0].length);
      } else {
        rest = afterNumber.trimStart();
        const word = rest.match(/^([\p{L}]+)(?:\s+|$)/u);
        const wordUnit = word ? unitFromSynonym(word[1]!) : null;
        if (wordUnit) {
          unit = wordUnit;
          rest = rest.slice(word![0].length);
        }
      }
    } else {
      rest = afterNumber.trimStart();
    }

    rest = rest.replace(/^of\s+/i, '').trim();
    if (!rest) return { quantity: null, unit: null, text: original };
    return { quantity, unit, text: rest };
  }

  const trail = original.match(/^(.*\S)\s+[x×]\s*(\d+(?:[.,]\d+)?)$/i);
  if (trail) {
    const quantity = Number(trail[2]!.replace(',', '.'));
    if (Number.isFinite(quantity) && quantity > 0) {
      return { quantity, unit: 'pcs', text: trail[1]!.trim() };
    }
  }

  return { quantity: null, unit: null, text: original };
}

/** Splits multi-add input on newlines, ";", Arabic comma and "、". Not on "," alone. */
export function splitMultiAdd(input: string): string[] {
  return input
    .split(/[\n;،、]+|,\s+/g)
    .map((s) => s.trim())
    .filter((s) => s.length > 0)
    .slice(0, 20);
}
