import { roundSig, toMinor } from '../lib/money';
import { family, toBase, type Unit } from './units';

export interface Basis {
  value: number;
  unit: Unit;
}

/**
 * How many purchase-units a line represents. Identical implementation lives in
 * app/lib/core/units.dart; vectors in contracts/fixtures/price_vectors.json.
 */
export function lineMultiplier(
  qty: number | null,
  unit: Unit | null,
  basis: Basis,
  pieceG: number | null,
): number {
  if (qty == null) return 1;
  const u: Unit = unit ?? 'pcs';
  if (family(u) === family(basis.unit)) {
    return (qty * toBase(u)) / (basis.value * toBase(basis.unit));
  }
  if (family(u) === 'count' && family(basis.unit) !== 'count' && pieceG && pieceG > 0) {
    return (qty * toBase(u) * pieceG) / (basis.value * toBase(basis.unit));
  }
  return qty;
}

export interface LineValues {
  typ: number;
  low: number;
  high: number;
}

/** Rounded minor-unit line values for one item. */
export function lineValues(
  priceTypMinor: number | null,
  priceLowMinor: number | null,
  priceHighMinor: number | null,
  multiplier: number,
): LineValues | null {
  if (priceTypMinor == null) return null;
  const mul = Number.isFinite(multiplier) && multiplier > 0 ? multiplier : 1;
  return {
    typ: Math.round(priceTypMinor * mul),
    low: Math.round((priceLowMinor ?? priceTypMinor) * mul),
    high: Math.round((priceHighMinor ?? priceTypMinor) * mul),
  };
}

export interface MarketSanityInput {
  low: number;
  typical: number;
  high: number;
}

/**
 * Validates a model's price estimate (in major units). Returns the corrected
 * numbers or null when the estimate must be dropped.
 */
export function saneMarket(input: MarketSanityInput): MarketSanityInput | null {
  let { low, typical, high } = input;
  if (![low, typical, high].every((n) => Number.isFinite(n) && n > 0)) return null;
  low = roundSig(low, 2);
  typical = roundSig(typical, 2);
  high = roundSig(high, 2);
  if (typical < low) [low, typical] = [typical, low];
  if (high < typical) [typical, high] = [high, typical];
  if (!(low <= typical && typical <= high)) return null;
  if (high > 3 * low) {
    low = roundSig(typical * 0.8, 2);
    high = roundSig(typical * 1.25, 2);
    if (!(low <= typical && typical <= high)) return null;
  }
  if (high > 3 * low) return null;
  return { low, typical, high };
}

export function marketToMinor(
  input: MarketSanityInput,
  exp: number,
): { lowMinor: number; typMinor: number; highMinor: number } {
  return {
    lowMinor: toMinor(input.low, exp),
    typMinor: toMinor(input.typical, exp),
    highMinor: toMinor(input.high, exp),
  };
}

/**
 * Converts an actual line price to the price per basis unit, so it can be
 * compared with the AI estimate. Returns null when units are incompatible.
 */
export function normalizePaidToBasis(
  paidLineMinor: number,
  qty: number | null,
  unit: Unit | null,
  basis: Basis,
  pieceG: number | null,
): number | null {
  const multiplier = lineMultiplier(qty, unit, basis, pieceG);
  if (!Number.isFinite(multiplier) || multiplier <= 0) return null;
  return Math.round(paidLineMinor / multiplier);
}
