import { median } from '../lib/money';

export type BudgetState = 'ok' | 'degraded' | 'paused';

export interface BudgetGate {
  state: BudgetState;
  pct: number;
  spendMicros: number;
  budgetMicros: number;
}

export function budgetGate(spendMicros: number, budgetMicros: number): BudgetGate {
  if (budgetMicros <= 0) {
    return { state: spendMicros > 0 ? 'paused' : 'ok', pct: spendMicros > 0 ? 1 : 0, spendMicros, budgetMicros };
  }
  const pct = spendMicros / budgetMicros;
  const state: BudgetState = pct >= 1 ? 'paused' : pct >= 0.9 ? 'degraded' : 'ok';
  return { state, pct, spendMicros, budgetMicros };
}

/** Features paused automatically when the house reaches the degrade threshold. */
export function featureAllowed(
  gate: BudgetGate,
  feature:
    | 'enrich'
    | 'market'
    | 'jev'
    | 'photo'
    | 'autocomplete'
    | 'alt'
    | 'meal'
    | 'substitutes'
    | 'receipt'
    | 'fridge',
): boolean {
  if (gate.state === 'paused') return false;
  if (gate.state === 'degraded') {
    return (
      feature === 'enrich' ||
      feature === 'market' ||
      feature === 'jev' ||
      feature === 'meal' ||
      feature === 'substitutes' ||
      feature === 'receipt' ||
      feature === 'fridge'
    );
  }
  return true;
}

export interface FitItem {
  id: string;
  level: 'nice' | 'should' | 'must';
  lineTypMinor: number | null;
}

export interface FitPlan {
  defer: string[];
  deferredTotalMinor: number;
  totalMinor: number;
  mustTotalMinor: number;
  fits: boolean;
  overByMinor: number;
}

const WEIGHTS: Record<FitItem['level'], number> = { must: 3, should: 2, nice: 1 };

/**
 * Deterministic "fit to budget": defer the worst value-per-importance items
 * until the total fits. Must items are only deferred when `allowMust` is set.
 */
export function fitToBudget(items: FitItem[], budgetMinor: number, allowMust = false): FitPlan {
  const prices = new Map(items.map((i) => [i.id, i.lineTypMinor ?? 0]));
  const total = () => [...prices.values()].reduce((a, b) => a + b, 0);
  const mustTotal = items
    .filter((i) => i.level === 'must')
    .reduce((a, i) => a + (i.lineTypMinor ?? 0), 0);

  const defer: string[] = [];
  const candidates = items
    .filter((i) => (allowMust ? true : i.level !== 'must'))
    .filter((i) => (i.lineTypMinor ?? 0) > 0);

  while (total() > budgetMinor && candidates.length > 0) {
    let bestIdx = 0;
    let bestScore = -Infinity;
    candidates.forEach((item, idx) => {
      const score = (item.lineTypMinor ?? 0) / WEIGHTS[item.level];
      if (score > bestScore) {
        bestScore = score;
        bestIdx = idx;
      }
    });
    const chosen = candidates.splice(bestIdx, 1)[0]!;
    defer.push(chosen.id);
    prices.set(chosen.id, 0);
  }

  const remaining = total();
  return {
    defer,
    deferredTotalMinor: items
      .filter((i) => defer.includes(i.id))
      .reduce((a, i) => a + (i.lineTypMinor ?? 0), 0),
    totalMinor: remaining,
    mustTotalMinor: mustTotal,
    fits: remaining <= budgetMinor,
    overByMinor: Math.max(0, remaining - budgetMinor),
  };
}

export interface HistoryRow {
  canonicalKey: string;
  name: string;
  aisleId: string;
  tripId: string | null;
  boughtAt: number;
  quantity: number | null;
  unit: string | null;
  pricePaidMinor: number | null;
}

/** Median days between distinct purchase days. */
export function purchaseIntervalDays(boughtAtMs: number[]): number | null {
  const days = [...new Set(boughtAtMs.map((ms) => Math.floor(ms / 86_400_000)))].sort((a, b) => a - b);
  if (days.length < 2) return null;
  const intervals: number[] = [];
  for (let i = 1; i < days.length; i++) intervals.push(days[i]! - days[i - 1]!);
  return median(intervals);
}
