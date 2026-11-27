import { AISLE_IDS, type AisleId } from './aisles.g';

export type Unit =
  | 'pcs'
  | 'g'
  | 'kg'
  | 'ml'
  | 'l'
  | 'pack'
  | 'dozen'
  | 'box'
  | 'bottle'
  | 'can'
  | 'jar'
  | 'bag'
  | 'roll'
  | 'bunch'
  | 'loaf'
  | 'tray'
  | 'tube';

export const UNITS: readonly Unit[] = [
  'pcs',
  'g',
  'kg',
  'ml',
  'l',
  'pack',
  'dozen',
  'box',
  'bottle',
  'can',
  'jar',
  'bag',
  'roll',
  'bunch',
  'loaf',
  'tray',
  'tube',
];

const UNIT_SYNONYMS: Record<string, Unit> = {
  kg: 'kg',
  kilo: 'kg',
  kilos: 'kg',
  kilogram: 'kg',
  kilograms: 'kg',
  g: 'g',
  gr: 'g',
  gram: 'g',
  grams: 'g',
  l: 'l',
  lt: 'l',
  ltr: 'l',
  liter: 'l',
  litre: 'l',
  liters: 'l',
  litres: 'l',
  ml: 'ml',
  milliliter: 'ml',
  millilitre: 'ml',
  milliliters: 'ml',
  millilitres: 'ml',
  pcs: 'pcs',
  pc: 'pcs',
  piece: 'pcs',
  pieces: 'pcs',
  pack: 'pack',
  pk: 'pack',
  packet: 'pack',
  packets: 'pack',
  dozen: 'dozen',
  doz: 'dozen',
  box: 'box',
  boxes: 'box',
  bottle: 'bottle',
  bottles: 'bottle',
  can: 'can',
  cans: 'can',
  tin: 'can',
  tins: 'can',
  jar: 'jar',
  jars: 'jar',
  bag: 'bag',
  bags: 'bag',
  roll: 'roll',
  rolls: 'roll',
  bunch: 'bunch',
  bunches: 'bunch',
  loaf: 'loaf',
  loaves: 'loaf',
  tray: 'tray',
  trays: 'tray',
  tube: 'tube',
  tubes: 'tube',
  // Arabic units (MSA with common Gulf/Levant spellings).
  كجم: 'kg',
  كغ: 'kg',
  كيلو: 'kg',
  كيلوغرام: 'kg',
  كيلوغرامات: 'kg',
  غ: 'g',
  غرام: 'g',
  غرامات: 'g',
  جرام: 'g',
  جرامات: 'g',
  ل: 'l',
  لتر: 'l',
  لترات: 'l',
  ليتر: 'l',
  مل: 'ml',
  مليلتر: 'ml',
  حبة: 'pcs',
  حبات: 'pcs',
  قطعة: 'pcs',
  قطع: 'pcs',
  باكيت: 'pack',
  عبوة: 'pack',
  علبة: 'pack',
  علب: 'pack',
  كرتون: 'box',
  زجاجة: 'bottle',
  قارورة: 'bottle',
  معلبة: 'can',
  معلب: 'can',
  كيس: 'bag',
  أكياس: 'bag',
  رول: 'roll',
  لفة: 'roll',
  رغيف: 'loaf',
  أرغفة: 'loaf',
  صينية: 'tray',
  أنبوب: 'tube',
  دزينة: 'dozen',
  دستة: 'dozen',
  حزمة: 'bunch',
};

export function isUnit(value: unknown): value is Unit {
  return typeof value === 'string' && (UNITS as readonly string[]).includes(value);
}

export function unitFromSynonym(value: string): Unit | null {
  return UNIT_SYNONYMS[value.toLowerCase()] ?? null;
}

export function isAisle(value: unknown): value is AisleId {
  return typeof value === 'string' && (AISLE_IDS as readonly string[]).includes(value);
}

export function toBase(unit: Unit | null | undefined): number {
  switch (unit) {
    case 'g':
      return 1;
    case 'kg':
      return 1000;
    case 'ml':
      return 1;
    case 'l':
      return 1000;
    case 'dozen':
      return 12;
    default:
      return 1;
  }
}

export type Family = 'mass' | 'vol' | 'count';

export function family(unit: Unit | null | undefined): Family {
  if (unit === 'g' || unit === 'kg') return 'mass';
  if (unit === 'ml' || unit === 'l') return 'vol';
  return 'count';
}
