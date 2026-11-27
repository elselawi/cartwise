import { isUnit, type Unit } from '../../domain/units';
import { lineMultiplier, lineValues } from '../../domain/price';
import type { ItemDb } from '../../domain/types';

export function itemLineTyp(item: ItemDb): number {
  if (item.price_typ_minor == null) return 0;
  const basisValue = item.price_basis_value ?? 1;
  const basisUnit: Unit = isUnit(item.price_basis_unit) ? item.price_basis_unit : 'pcs';
  const unit: Unit | null = isUnit(item.unit) ? item.unit : null;
  const multiplier = lineMultiplier(item.quantity, unit, { value: basisValue, unit: basisUnit }, item.price_piece_g);
  return lineValues(item.price_typ_minor, item.price_low_minor, item.price_high_minor, multiplier)?.typ ?? 0;
}
