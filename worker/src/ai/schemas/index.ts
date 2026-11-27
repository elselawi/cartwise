import { z } from 'zod';
import { AISLE_IDS } from '../../domain/aisles.g';

export const UNITS = [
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
] as const;

export const AisleEnum = z.enum(AISLE_IDS);
export const UnitEnum = z.enum(UNITS);

export const AltSchema = z.object({
  name: z.string().min(1).max(120),
  name_en: z.string().min(1).max(120),
  saving_pct_low: z.number().min(0).max(100),
  saving_pct_high: z.number().min(0).max(100),
  reason: z.string().min(1).max(160),
  confidence: z.number().min(0).max(1),
});

export const MarketSchema = z.object({
  basis_value: z.number().positive(),
  basis_unit: UnitEnum,
  piece_g: z.number().positive().nullable(),
  low: z.number().positive(),
  typical: z.number().positive(),
  high: z.number().positive(),
  confidence: z.number().min(0).max(1),
  alternatives: z.array(AltSchema).max(2),
});

export const EnrichItemSchema = z.object({
  display_name: z.string().min(1).max(80),
  name_en: z.string().min(1).max(80),
  brand: z.string().max(80).nullable(),
  quantity: z.number().positive().nullable(),
  unit: UnitEnum.nullable(),
  note: z.string().max(200).nullable(),
  aisle_guess: AisleEnum,
  photo_subject: z.string().min(1).max(80),
  photo_safe: z.boolean(),
  is_shoppable: z.boolean(),
  market: MarketSchema,
});

export const EnrichOut = z.object({ items: z.array(EnrichItemSchema).min(1).max(8) });
export const MarketOut = z.object({ market: MarketSchema });

export const AutocompleteOut = z.object({
  suggestions: z
    .array(
      z.object({
        display_name: z.string().min(1).max(80),
        name_en: z.string().min(1).max(80),
        aisle_guess: AisleEnum,
        local_specialty: z.boolean(),
      }),
    )
    .max(6),
});

export const MealOut = z.object({
  title: z.string().min(1).max(120),
  servings: z.number().positive().max(100),
  ingredients: z
    .array(
      z.object({
        display_name: z.string().min(1).max(80),
        name_en: z.string().min(1).max(80),
        quantity: z.number().positive().nullable(),
        unit: UnitEnum.nullable(),
        aisle_guess: AisleEnum,
        pantry_staple: z.boolean(),
      }),
    )
    .max(40),
});

export const ReceiptItemSchema = z.object({
  display_name: z.string().min(1).max(120),
  name_en: z.string().min(1).max(120),
  quantity: z.number().positive().nullable(),
  unit: UnitEnum.nullable(),
  total_price: z.number().positive(),
  confidence: z.number().min(0).max(1),
});

export const ReceiptOut = z.object({
  store_name: z.string().max(80).nullable(),
  purchased_at: z.string().max(40).nullable(),
  currency: z.string().max(3).nullable(),
  total: z.number().positive().nullable(),
  items: z.array(ReceiptItemSchema).min(1).max(60),
});

export const FridgeMealsOut = z.object({
  meals: z
    .array(
      z.object({
        title: z.string().min(1).max(120),
        time_minutes: z.number().int().min(1).max(240),
        difficulty: z.enum(['easy', 'medium', 'hard']),
        ingredients_have: z.array(z.string().max(80)).max(20),
        ingredients_missing: z
          .array(
            z.object({
              display_name: z.string().min(1).max(80),
              name_en: z.string().min(1).max(80),
              quantity: z.number().positive().nullable(),
              unit: UnitEnum.nullable(),
              aisle_guess: AisleEnum,
            }),
          )
          .max(20),
        steps: z.array(z.string().max(240)).max(10),
      }),
    )
    .min(1)
    .max(5),
});

export const SubstitutesOut = z.object({
  options: z
    .array(
      z.object({
        display_name: z.string().min(1).max(80),
        name_en: z.string().min(1).max(80),
        reason: z.string().min(1).max(160),
        price_relation: z.enum(['cheaper', 'similar', 'pricier']),
      }),
    )
    .max(3),
});

/** JSON shape the LLM fallback adapter returns in place of Jev answers. */
export const LlmDecisionOut = z.object({
  aisle: z.object({ id: AisleEnum, confidence: z.number().min(0).max(1) }).nullable(),
  importance: z.object({ level: z.enum(['nice', 'should', 'must']), confidence: z.number().min(0).max(1) }),
  recurring: z.number().min(0).max(1).nullable(),
  vague: z.number().min(0).max(1),
  diet_conflict: z.number().min(0).max(1).nullable(),
});

export const LlmPairOut = z.object({
  probability: z.number().min(0).max(1),
  diet_conflict: z.number().min(0).max(1).nullable(),
});

export type EnrichOutT = z.infer<typeof EnrichOut>;
export type MarketOutT = z.infer<typeof MarketOut>;
export type AutocompleteOutT = z.infer<typeof AutocompleteOut>;
export type MealOutT = z.infer<typeof MealOut>;
export type SubstitutesOutT = z.infer<typeof SubstitutesOut>;
export type ReceiptOutT = z.infer<typeof ReceiptOut>;
export type FridgeMealsOutT = z.infer<typeof FridgeMealsOut>;
