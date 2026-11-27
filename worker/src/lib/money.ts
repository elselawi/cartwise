/** Money is always integer minor units. This module is the only converter. */

export function toMinor(major: number, exp: number): number {
  if (!Number.isFinite(major)) return 0;
  return Math.round(major * 10 ** exp);
}

export function fromMinor(minor: number, exp: number): number {
  return minor / 10 ** exp;
}

/** Round to `digits` significant digits (used for AI price estimates). */
export function roundSig(value: number, digits = 2): number {
  if (!Number.isFinite(value) || value === 0) return 0;
  const d = Math.ceil(Math.log10(Math.abs(value)));
  const power = digits - d;
  const magnitude = 10 ** power;
  return Math.round(value * magnitude) / magnitude;
}

export function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}

export function median(values: number[]): number {
  if (values.length === 0) return 0;
  const sorted = [...values].sort((a, b) => a - b);
  const mid = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 0 ? (sorted[mid - 1]! + sorted[mid]!) / 2 : sorted[mid]!;
}

export function formatMinor(
  minor: number,
  currency: string,
  exp: number,
  locale = 'en',
): string {
  try {
    return new Intl.NumberFormat(locale, { style: 'currency', currency }).format(
      fromMinor(minor, exp),
    );
  } catch {
    return `${fromMinor(minor, exp).toFixed(exp)} ${currency}`;
  }
}

/** Parse a user-entered major amount (accepts "," decimal separators). */
export function parseMoneyToMinor(input: string, exp: number): number | null {
  const cleaned = input.trim().replace(/\s/g, '').replace(',', '.');
  if (!/^\d+(\.\d+)?$/.test(cleaned)) return null;
  const value = Number(cleaned);
  if (!Number.isFinite(value) || value < 0 || value > 1_000_000) return null;
  return toMinor(value, exp);
}

export const MAX_BUDGET_USD_MICROS = 50_000_000;
export const MIN_BUDGET_USD_MICROS = 0;

export function usdToMicros(usd: number): number {
  return Math.round(usd * 1_000_000);
}

export function microsToUsd(micros: number): number {
  return micros / 1_000_000;
}
