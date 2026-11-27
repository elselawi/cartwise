export function nowMs(): number {
  return Date.now();
}

export function ymUtc(ms: number = Date.now()): string {
  const d = new Date(ms);
  return `${d.getUTCFullYear()}-${String(d.getUTCMonth() + 1).padStart(2, '0')}`;
}

export function monthsAgoMs(months: number, from: number = Date.now()): number {
  const d = new Date(from);
  d.setUTCMonth(d.getUTCMonth() - months);
  return d.getTime();
}

export function daysMs(days: number): number {
  return days * 24 * 60 * 60 * 1000;
}

export function startOfUtcDay(ms: number = Date.now()): number {
  const d = new Date(ms);
  return Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate());
}

export function isoDate(ms: number): string {
  return new Date(ms).toISOString().slice(0, 10);
}
