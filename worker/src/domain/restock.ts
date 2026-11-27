import { median } from '../lib/money';

export interface PurchaseForRestock {
  canonicalKey: string;
  name: string;
  aisleId: string;
  boughtAt: number;
}

export interface RestockSuggestion {
  canonicalKey: string;
  name: string;
  aisleId: string;
  daysSinceLast: number;
  typicalIntervalDays: number;
  ratio: number;
}

/**
 * F10: an item is due when at least 3 purchases exist, the median interval is
 * between 2 and 120 days, and the elapsed time is at least 80% of it.
 */
export function restockSuggestions(
  rows: PurchaseForRestock[],
  opt: {
    now: number;
    openCanonicalKeys: Set<string>;
    recurring: Map<string, number | null>;
    limit?: number;
  },
): RestockSuggestion[] {
  const byItem = new Map<string, PurchaseForRestock[]>();
  for (const row of rows) {
    const list = byItem.get(row.canonicalKey) ?? [];
    list.push(row);
    byItem.set(row.canonicalKey, list);
  }
  const out: RestockSuggestion[] = [];
  for (const [key, purchases] of byItem) {
    if (purchases.length < 3) continue;
    if (opt.openCanonicalKeys.has(key)) continue;
    const recurring = opt.recurring.get(key);
    if (recurring != null && recurring < 0.7) continue;
    const days = [...new Set(purchases.map((p) => Math.floor(p.boughtAt / 86_400_000)))].sort(
      (a, b) => a - b,
    );
    if (days.length < 3) continue;
    const intervals: number[] = [];
    for (let i = 1; i < days.length; i++) intervals.push(days[i]! - days[i - 1]!);
    const interval = median(intervals);
    if (interval < 2 || interval > 120) continue;
    const lastDay = days[days.length - 1]!;
    const today = Math.floor(opt.now / 86_400_000);
    const sinceLast = Math.max(0, today - lastDay);
    if (sinceLast < 0.8 * interval) continue;
    const latest = purchases.reduce((a, b) => (b.boughtAt > a.boughtAt ? b : a));
    out.push({
      canonicalKey: key,
      name: latest.name,
      aisleId: latest.aisleId,
      daysSinceLast: sinceLast,
      typicalIntervalDays: Math.round(interval * 10) / 10,
      ratio: sinceLast / interval,
    });
  }
  out.sort((a, b) => b.ratio - a.ratio);
  return out.slice(0, opt.limit ?? 5);
}

export interface BasketRow {
  tripId: string;
  canonicalKey: string;
  name: string;
  aisleId: string;
}

export interface Nudge {
  canonicalKey: string;
  name: string;
  aisleId: string;
  because: string;
  confidence: number;
}

/**
 * F17: pairs bought together at least 3 times with P(B|A) >= 0.6.
 * Returns at most one suggestion per aisle for items not currently listed.
 */
export function boughtTogetherSuggestions(
  baskets: BasketRow[],
  opt: { openCanonicalKeys: Set<string>; aisleId?: string; limit?: number },
): Nudge[] {
  const trips = new Map<string, Set<string>>();
  const names = new Map<string, { name: string; aisleId: string }>();
  for (const row of baskets) {
    const set = trips.get(row.tripId) ?? new Set<string>();
    set.add(row.canonicalKey);
    trips.set(row.tripId, set);
    if (!names.has(row.canonicalKey)) names.set(row.canonicalKey, { name: row.name, aisleId: row.aisleId });
  }
  const pairCounts = new Map<string, number>();
  const aCounts = new Map<string, number>();
  for (const set of trips.values()) {
    const keys = [...set];
    for (const a of keys) {
      aCounts.set(a, (aCounts.get(a) ?? 0) + 1);
      for (const b of keys) {
        if (a === b) continue;
        const key = `${a}|${b}`;
        pairCounts.set(key, (pairCounts.get(key) ?? 0) + 1);
      }
    }
  }
  const best = new Map<string, Nudge>();
  for (const [key, count] of pairCounts) {
    const [a, b] = key.split('|') as [string, string];
    if (!opt.openCanonicalKeys.has(a)) continue;
    if (opt.openCanonicalKeys.has(b)) continue;
    if (count < 3) continue;
    const probability = count / (aCounts.get(a) ?? 1);
    if (probability < 0.6) continue;
    const info = names.get(b);
    if (!info) continue;
    if (opt.aisleId && info.aisleId !== opt.aisleId) continue;
    const existing = best.get(info.aisleId);
    if (!existing || probability > existing.confidence) {
      best.set(info.aisleId, {
        canonicalKey: b,
        name: info.name,
        aisleId: info.aisleId,
        because: names.get(a)?.name ?? a,
        confidence: probability,
      });
    }
  }
  return [...best.values()].slice(0, opt.limit ?? 5);
}
