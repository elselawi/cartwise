export interface Visit {
  aisle: string;
  at: number;
}

/**
 * F13 store layout learning. Visited aisles are re-ordered inside the slots
 * they already occupy; unvisited aisles never move.
 */
export function learnSectionOrder(
  currentOrder: string[],
  visits: Visit[],
  tripsLearned: number,
): string[] {
  const firstVisit = new Map<string, number>();
  for (const v of visits) {
    if (!currentOrder.includes(v.aisle)) continue;
    const prev = firstVisit.get(v.aisle);
    if (prev === undefined || v.at < prev) firstVisit.set(v.aisle, v.at);
  }
  if (firstVisit.size < 2) return currentOrder;
  const visited = [...firstVisit.entries()].sort((a, b) => a[1] - b[1]).map(([aisle]) => aisle);
  const slots: number[] = [];
  currentOrder.forEach((aisle, idx) => {
    if (firstVisit.has(aisle)) slots.push(idx);
  });
  const alpha = tripsLearned < 2 ? 0.5 : 0.3;
  // `alpha` is inertia: 0.5 on the first two trips, 0.3 afterwards.
  // Ranks are relative to visited aisles so unrelated sections never bias the result.
  const currentVisited = currentOrder.filter((aisle) => firstVisit.has(aisle));
  const currentRank = new Map(currentVisited.map((aisle, index) => [aisle, index]));
  const scored = visited.map((aisle, observedRank) => ({
    aisle,
    observedRank,
    score: alpha * (currentRank.get(aisle) ?? 0) + (1 - alpha) * observedRank,
  }));
  scored.sort((a, b) => a.score - b.score || a.observedRank - b.observedRank);
  const out = [...currentOrder];
  slots.forEach((slotIdx, i) => {
    out[slotIdx] = scored[i]!.aisle;
  });
  return out;
}
