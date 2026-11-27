import { describe, expect, it } from 'vitest';
import {
  toMinor,
  fromMinor,
  roundSig,
  median,
  parseMoneyToMinor,
} from '../src/lib/money';
import { parseQuantityPrefix, splitMultiAdd } from '../src/domain/quantity';
import { canonicalKeyFor, normalizeText, sanitizeRawText } from '../src/domain/normalize';
import { lineMultiplier, lineValues, saneMarket, normalizePaidToBasis } from '../src/domain/price';
import { budgetGate, featureAllowed, fitToBudget } from '../src/domain/budget';
import { restockSuggestions, boughtTogetherSuggestions } from '../src/domain/restock';
import { learnSectionOrder } from '../src/domain/layout';
import { clampClientHlc, hlcWins, makeHlc, parseHlc } from '../src/domain/hlc';
import { DEFAULT_SECTION_ORDER } from '../src/domain/aisles.g';

describe('money', () => {
  it('converts major to minor with the currency exponent', () => {
    expect(toMinor(2.5, 2)).toBe(250);
    expect(toMinor(3.49, 3)).toBe(3490);
    expect(toMinor(1000, 3)).toBe(1_000_000);
    expect(toMinor(1000, 0)).toBe(1000);
    expect(fromMinor(349, 2)).toBe(3.49);
  });

  it('rounds AI estimates to two significant digits', () => {
    expect(roundSig(3.456)).toBe(3.5);
    expect(roundSig(0.0001234)).toBe(0.00012);
    expect(roundSig(0)).toBe(0);
    expect(roundSig(84)).toBe(84);
  });

  it('parses user-entered amounts', () => {
    expect(parseMoneyToMinor('2.50', 2)).toBe(250);
    expect(parseMoneyToMinor('2,50', 2)).toBe(250);
    expect(parseMoneyToMinor('-1', 2)).toBeNull();
    expect(parseMoneyToMinor('abc', 2)).toBeNull();
  });

  it('computes a median', () => {
    expect(median([3, 1, 2])).toBe(2);
    expect(median([4, 1, 3, 2])).toBe(2.5);
  });
});

describe('quantity parser', () => {
  const cases: Array<[string, { quantity: number | null; unit: string | null; text: string }]> = [
    ['2 kg tomatoes', { quantity: 2, unit: 'kg', text: 'tomatoes' }],
    ['1.5 l milk', { quantity: 1.5, unit: 'l', text: 'milk' }],
    ['1,5 l milk', { quantity: 1.5, unit: 'l', text: 'milk' }],
    ['½ dozen eggs', { quantity: 0.5, unit: 'dozen', text: 'eggs' }],
    ['1/2 kg rice', { quantity: 0.5, unit: 'kg', text: 'rice' }],
    ['3x yogurt', { quantity: 3, unit: 'pcs', text: 'yogurt' }],
    ['3 × yogurt', { quantity: 3, unit: 'pcs', text: 'yogurt' }],
    ['x3 yogurt', { quantity: 3, unit: 'pcs', text: 'yogurt' }],
    ['2kg tomatos', { quantity: 2, unit: 'kg', text: 'tomatos' }],
    ['2 dozen eggs', { quantity: 2, unit: 'dozen', text: 'eggs' }],
    ['2 kg of tomatoes', { quantity: 2, unit: 'kg', text: 'tomatoes' }],
    ['yogurt x3', { quantity: 3, unit: 'pcs', text: 'yogurt' }],
    ['3 tomatoes', { quantity: 3, unit: null, text: 'tomatoes' }],
    ['7up', { quantity: null, unit: null, text: '7up' }],
    ['milk', { quantity: null, unit: null, text: 'milk' }],
  ];
  for (const [input, expected] of cases) {
    it(`parses ${JSON.stringify(input)}`, () => {
      expect(parseQuantityPrefix(input)).toEqual(expected);
    });
  }

  it('splits multi-add input', () => {
    expect(splitMultiAdd('milk, 2 dozen eggs; bread\nbutter، jam')).toEqual([
      'milk',
      '2 dozen eggs',
      'bread',
      'butter',
      'jam',
    ]);
  });
});

describe('normalization and keys', () => {
  it('normalizes unicode and punctuation', () => {
    expect(normalizeText('  Whole   MILK!! ')).toBe('whole milk');
    expect(normalizeText('Café’s')).toBe('cafés');
  });
  it('produces stable canonical keys', () => {
    expect(canonicalKeyFor('Whole Milk')).toBe(canonicalKeyFor('whole  milk'));
    expect(canonicalKeyFor('whole milk')).toHaveLength(16);
    expect(canonicalKeyFor('whole milk')).not.toBe(canonicalKeyFor('skim milk'));
  });
  it('sanitizes raw text to 160 characters', () => {
    expect(sanitizeRawText('a'.repeat(200))).toHaveLength(160);
    expect(sanitizeRawText('a\u0000b')).toBe('a b');
  });
});

describe('price math', () => {
  it('converts within a family', () => {
    expect(lineMultiplier(2, 'kg', { value: 1, unit: 'kg' }, null)).toBe(2);
    expect(lineMultiplier(500, 'g', { value: 1, unit: 'kg' }, null)).toBe(0.5);
    expect(lineMultiplier(1.5, 'l', { value: 1, unit: 'l' }, null)).toBe(1.5);
  });
  it('treats a null quantity as one purchase unit', () => {
    expect(lineMultiplier(null, null, { value: 1, unit: 'pack' }, null)).toBe(1);
  });
  it('uses piece weight for count items priced by weight', () => {
    expect(lineMultiplier(3, 'pcs', { value: 1, unit: 'kg' }, 120)).toBeCloseTo(0.36, 6);
    expect(lineMultiplier(6, 'pcs', { value: 1, unit: 'kg' }, 120)).toBeCloseTo(0.72, 6);
  });
  it('counts packs when families differ without piece weight', () => {
    expect(lineMultiplier(3, 'pack', { value: 1, unit: 'kg' }, null)).toBe(3);
  });
  it('computes rounded line values', () => {
    expect(lineValues(250, 200, 300, 2)).toEqual({ typ: 500, low: 400, high: 600 });
    expect(lineValues(null, null, null, 1)).toBeNull();
  });
  it('sanity-checks market estimates', () => {
    expect(saneMarket({ low: 2.2, typical: 3, high: 4.2 })).toEqual({ low: 2.2, typical: 3, high: 4.2 });
    const clamped = saneMarket({ low: 1, typical: 3, high: 100 })!;
    expect(clamped.high).toBeLessThanOrEqual(clamped.low * 3);
    expect(saneMarket({ low: 5, typical: 3, high: 4 })).not.toBeNull();
    expect(saneMarket({ low: 0, typical: 3, high: 4 })).toBeNull();
    expect(saneMarket({ low: 5, typical: 5, high: 5 })).not.toBeNull();
  });
  it('normalizes a paid line price to the basis', () => {
    expect(normalizePaidToBasis(600, 2, 'kg', { value: 1, unit: 'kg' }, null)).toBe(300);
    expect(normalizePaidToBasis(240, 2, 'pack', { value: 1, unit: 'pack' }, null)).toBe(120);
  });
});

describe('budget', () => {
  it('has the three documented states', () => {
    expect(budgetGate(0, 3_000_000).state).toBe('ok');
    expect(budgetGate(2_400_000, 3_000_000).state).toBe('ok');
    expect(budgetGate(2_700_000, 3_000_000).state).toBe('degraded');
    expect(budgetGate(3_000_000, 3_000_000).state).toBe('paused');
  });
  it('pauses polish features at the degrade threshold', () => {
    const gate = budgetGate(2_700_000, 3_000_000);
    expect(featureAllowed(gate, 'enrich')).toBe(true);
    expect(featureAllowed(gate, 'photo')).toBe(false);
    expect(featureAllowed(gate, 'autocomplete')).toBe(false);
    expect(featureAllowed(gate, 'alt')).toBe(false);
  });
  it('defers the worst value per importance and never must items', () => {
    const plan = fitToBudget(
      [
        { id: 'a', level: 'must', lineTypMinor: 500 },
        { id: 'b', level: 'nice', lineTypMinor: 900 },
        { id: 'c', level: 'should', lineTypMinor: 300 },
      ],
      1000,
    );
    expect(plan.defer).toEqual(['b']);
    expect(plan.totalMinor).toBe(800);
    expect(plan.fits).toBe(true);
  });
  it('reports when even essentials exceed the budget', () => {
    const plan = fitToBudget([{ id: 'a', level: 'must', lineTypMinor: 500 }], 400);
    expect(plan.fits).toBe(false);
    expect(plan.overByMinor).toBe(100);
    expect(plan.defer).toEqual([]);
  });
});

describe('restock and nudges', () => {
  const now = Date.UTC(2026, 10, 27);
  it('suggests an item that is due', () => {
    const rows = [40, 26, 12].map((days) => ({
      canonicalKey: 'milk',
      name: 'milk',
      aisleId: 'dairy_eggs',
      boughtAt: now - days * 86_400_000,
    }));
    const out = restockSuggestions(rows, {
      now,
      openCanonicalKeys: new Set(),
      recurring: new Map([['milk', 0.9]]),
    });
    expect(out).toHaveLength(1);
    expect(out[0]!.typicalIntervalDays).toBe(14);
  });
  it('ignores an item that is already listed or not recurring', () => {
    const rows = [40, 26, 12].map((days) => ({
      canonicalKey: 'milk',
      name: 'milk',
      aisleId: 'dairy_eggs',
      boughtAt: now - days * 86_400_000,
    }));
    expect(
      restockSuggestions(rows, { now, openCanonicalKeys: new Set(['milk']), recurring: new Map() }),
    ).toHaveLength(0);
    expect(
      restockSuggestions(rows, {
        now,
        openCanonicalKeys: new Set(),
        recurring: new Map([['milk', 0.2]]),
      }),
    ).toHaveLength(0);
  });
  it('finds frequently bought-together items', () => {
    const baskets = ['t1', 't2', 't3'].flatMap((tripId) => [
      { tripId, canonicalKey: 'bread', name: 'bread', aisleId: 'bakery' },
      { tripId, canonicalKey: 'butter', name: 'butter', aisleId: 'dairy_eggs' },
    ]);
    const out = boughtTogetherSuggestions(baskets, {
      openCanonicalKeys: new Set(['bread']),
    });
    expect(out[0]?.canonicalKey).toBe('butter');
  });
});

describe('layout learning', () => {
  it('moves visited aisles toward the observed order', () => {
    const order = ['a', 'b', 'c', 'd', 'e', 'f'];
    const learned = learnSectionOrder(
      order,
      [
        { aisle: 'f', at: 1 },
        { aisle: 'e', at: 2 },
        { aisle: 'd', at: 3 },
      ],
      5,
    );
    expect(learned).toEqual(['a', 'b', 'c', 'f', 'e', 'd']);
  });
  it('keeps unvisited aisles in their slots', () => {
    const learned = learnSectionOrder(DEFAULT_SECTION_ORDER as unknown as string[], [
      { aisle: 'produce', at: 1 },
      { aisle: 'dairy_eggs', at: 2 },
    ], 0);
    expect(learned).toHaveLength(24);
    expect(new Set(learned).size).toBe(24);
    expect(learned.indexOf('produce')).toBeLessThan(learned.indexOf('dairy_eggs'));
  });
});

describe('hlc', () => {
  it('formats and compares', () => {
    const early = makeHlc(1000, 0, 'aaaa');
    const late = makeHlc(1000, 1, 'aaaa');
    expect(parseHlc(early)?.ms).toBe(1000);
    expect(hlcWins(late, early)).toBe(true);
    expect(hlcWins(early, late)).toBe(false);
  });
  it('clamps clocks more than 24h ahead', () => {
    const now = 1_764_230_400_000;
    const future = makeHlc(now + 48 * 3600_000, 0, 'abcd');
    const clamped = clampClientHlc(future, now)!;
    expect(parseHlc(clamped)!.ms).toBe(now + 24 * 3600_000);
    expect(clampClientHlc('not-an-hlc', now)).toBeNull();
  });
});
