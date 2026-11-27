// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: contracts/aisles.yaml. Regenerate with `pnpm gen`.

export const AISLES_VERSION = 1 as const;

export interface AisleDef {
  readonly id: string;
  readonly emoji: string;
  readonly labels: { readonly en: string; readonly ar: string };
  readonly criteria: string;
}

export const AISLES = [
  { id: "produce", emoji: "🥬", labels: { en: "Produce", ar: "خضار وفواكه" }, criteria: "Fresh fruit, vegetables, fresh herbs, salad, mushrooms" },
  { id: "bakery", emoji: "🥖", labels: { en: "Bakery", ar: "مخبوزات" }, criteria: "Fresh bread, rolls, pastries, tortillas, cakes, fresh bakery counter" },
  { id: "deli_cheese", emoji: "🧀", labels: { en: "Deli & cheese", ar: "أجبان ومقبلات" }, criteria: "Deli meats, sliced cheese, olives, prepared salads, dips, rotisserie" },
  { id: "meat_poultry", emoji: "🥩", labels: { en: "Meat & poultry", ar: "لحوم ودواجن" }, criteria: "Fresh or chilled beef, lamb, chicken, minced meat, sausages" },
  { id: "seafood", emoji: "🐟", labels: { en: "Fish & seafood", ar: "أسماك ومأكولات بحرية" }, criteria: "Fresh or chilled fish, shrimp, shellfish, smoked fish" },
  { id: "pantry", emoji: "🥫", labels: { en: "Pantry", ar: "مؤونة" }, criteria: "Rice, pasta, flour, cooking oil, canned goods, legumes, dry goods, noodles" },
  { id: "breakfast", emoji: "🥣", labels: { en: "Breakfast", ar: "إفطار" }, criteria: "Cereal, oats, jam, honey, spreads, syrup, breakfast bars" },
  { id: "baking", emoji: "🧁", labels: { en: "Baking", ar: "خبز وحلويات" }, criteria: "Baking powder, yeast, sugar, chocolate chips, cake mixes, icing, dessert mixes" },
  { id: "condiments_spices", emoji: "🧂", labels: { en: "Condiments & spices", ar: "صلصات وتوابل" }, criteria: "Sauces, ketchup, mayonnaise, vinegar, spices, salt, pickles, stock cubes" },
  { id: "international", emoji: "🌍", labels: { en: "International foods", ar: "أطعمة عالمية" }, criteria: "Imported or ethnic specialty foods not stocked in their usual aisle" },
  { id: "snacks_sweets", emoji: "🍫", labels: { en: "Snacks & sweets", ar: "وجبات خفيفة وحلويات" }, criteria: "Chips, biscuits, chocolate, candy, nuts, popcorn" },
  { id: "beverages", emoji: "🥤", labels: { en: "Drinks", ar: "مشروبات" }, criteria: "Water, juice, soda, coffee, tea, energy drinks, drink mixes" },
  { id: "household_cleaning", emoji: "🧽", labels: { en: "Cleaning & laundry", ar: "تنظيف وغسيل" }, criteria: "Detergent, dish soap, surface cleaners, bleach, trash bags, laundry products" },
  { id: "paper_goods", emoji: "🧻", labels: { en: "Paper & disposables", ar: "ورقيات ومستلزمات" }, criteria: "Toilet paper, tissues, kitchen roll, foil, cling film, disposable plates" },
  { id: "personal_care", emoji: "🧴", labels: { en: "Personal care", ar: "عناية شخصية" }, criteria: "Shampoo, soap, toothpaste, deodorant, razors, cosmetics, feminine care" },
  { id: "health_pharmacy", emoji: "💊", labels: { en: "Health & pharmacy", ar: "صحة وصيدلية" }, criteria: "Over-the-counter medicine, vitamins, first aid, thermometers, supplements" },
  { id: "baby", emoji: "👶", labels: { en: "Baby", ar: "مستلزمات أطفال" }, criteria: "Infant formula, baby food, diapers, wipes, bottles, pacifiers, baby care" },
  { id: "pet", emoji: "🐾", labels: { en: "Pet", ar: "مستلزمات حيوانات" }, criteria: "Pet food, litter, treats, pet care" },
  { id: "kitchen_home", emoji: "🍳", labels: { en: "Home & kitchen", ar: "منزل ومطبخ" }, criteria: "Cookware, storage containers, light bulbs, batteries-free home items, cleaning tools" },
  { id: "electronics", emoji: "🔌", labels: { en: "Electronics", ar: "إلكترونيات" }, criteria: "Batteries, chargers, cables, headphones, small electronics" },
  { id: "school_office", emoji: "✏️", labels: { en: "School & office", ar: "مدرسة ومكتب" }, criteria: "Pens, paper, notebooks, printer supplies, school supplies, gift wrap" },
  { id: "frozen", emoji: "🧊", labels: { en: "Frozen", ar: "مجمدات" }, criteria: "Frozen vegetables, frozen meals, pizza, ice cream, frozen pastry" },
  { id: "dairy_eggs", emoji: "🥛", labels: { en: "Dairy & eggs", ar: "ألبان وبيض" }, criteria: "Milk, yogurt, butter, cream, eggs, plant milks, chilled desserts" },
  { id: "other", emoji: "📦", labels: { en: "Other", ar: "أخرى" }, criteria: "Anything that does not fit the other sections" },
] as const satisfies readonly AisleDef[];

export const AISLE_IDS = [
  "produce",
  "bakery",
  "deli_cheese",
  "meat_poultry",
  "seafood",
  "pantry",
  "breakfast",
  "baking",
  "condiments_spices",
  "international",
  "snacks_sweets",
  "beverages",
  "household_cleaning",
  "paper_goods",
  "personal_care",
  "health_pharmacy",
  "baby",
  "pet",
  "kitchen_home",
  "electronics",
  "school_office",
  "frozen",
  "dairy_eggs",
  "other",
] as const;

export type AisleId = (typeof AISLE_IDS)[number];

export const AISLE_CRITERIA: readonly string[] = AISLES.map((a) => a.criteria);

export const DEFAULT_AISLE: AisleId = 'other';

const BY_ID = new Map<string, AisleDef>(AISLES.map((a) => [a.id, a]));
export function isAisleId(value: unknown): value is AisleId {
  return typeof value === 'string' && BY_ID.has(value);
}
export function aisleDef(id: string): AisleDef | undefined {
  return BY_ID.get(id);
}
/** The 24 criteria in default walking order (cold items last, other last). */
export const DEFAULT_SECTION_ORDER: readonly AisleId[] = AISLE_IDS;
