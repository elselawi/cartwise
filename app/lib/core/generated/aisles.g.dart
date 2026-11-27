// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: contracts/aisles.yaml. Regenerate with `pnpm gen`.

class Aisle {
  const Aisle({
    required this.id,
    required this.emoji,
    required this.labels,
    required this.criteria,
  });

  final String id;
  final String emoji;
  final Map<String, String> labels;
  final String criteria;

  String label(String locale) => labels[locale] ?? labels['en'] ?? id;
}

const int kAislesVersion = 1;

const List<Aisle> kAisles = <Aisle>[
  Aisle(id: "produce", emoji: "🥬", labels: <String, String>{"en": "Produce", "ar": "خضار وفواكه"}, criteria: "Fresh fruit, vegetables, fresh herbs, salad, mushrooms"),
  Aisle(id: "bakery", emoji: "🥖", labels: <String, String>{"en": "Bakery", "ar": "مخبوزات"}, criteria: "Fresh bread, rolls, pastries, tortillas, cakes, fresh bakery counter"),
  Aisle(id: "deli_cheese", emoji: "🧀", labels: <String, String>{"en": "Deli & cheese", "ar": "أجبان ومقبلات"}, criteria: "Deli meats, sliced cheese, olives, prepared salads, dips, rotisserie"),
  Aisle(id: "meat_poultry", emoji: "🥩", labels: <String, String>{"en": "Meat & poultry", "ar": "لحوم ودواجن"}, criteria: "Fresh or chilled beef, lamb, chicken, minced meat, sausages"),
  Aisle(id: "seafood", emoji: "🐟", labels: <String, String>{"en": "Fish & seafood", "ar": "أسماك ومأكولات بحرية"}, criteria: "Fresh or chilled fish, shrimp, shellfish, smoked fish"),
  Aisle(id: "pantry", emoji: "🥫", labels: <String, String>{"en": "Pantry", "ar": "مؤونة"}, criteria: "Rice, pasta, flour, cooking oil, canned goods, legumes, dry goods, noodles"),
  Aisle(id: "breakfast", emoji: "🥣", labels: <String, String>{"en": "Breakfast", "ar": "إفطار"}, criteria: "Cereal, oats, jam, honey, spreads, syrup, breakfast bars"),
  Aisle(id: "baking", emoji: "🧁", labels: <String, String>{"en": "Baking", "ar": "خبز وحلويات"}, criteria: "Baking powder, yeast, sugar, chocolate chips, cake mixes, icing, dessert mixes"),
  Aisle(id: "condiments_spices", emoji: "🧂", labels: <String, String>{"en": "Condiments & spices", "ar": "صلصات وتوابل"}, criteria: "Sauces, ketchup, mayonnaise, vinegar, spices, salt, pickles, stock cubes"),
  Aisle(id: "international", emoji: "🌍", labels: <String, String>{"en": "International foods", "ar": "أطعمة عالمية"}, criteria: "Imported or ethnic specialty foods not stocked in their usual aisle"),
  Aisle(id: "snacks_sweets", emoji: "🍫", labels: <String, String>{"en": "Snacks & sweets", "ar": "وجبات خفيفة وحلويات"}, criteria: "Chips, biscuits, chocolate, candy, nuts, popcorn"),
  Aisle(id: "beverages", emoji: "🥤", labels: <String, String>{"en": "Drinks", "ar": "مشروبات"}, criteria: "Water, juice, soda, coffee, tea, energy drinks, drink mixes"),
  Aisle(id: "household_cleaning", emoji: "🧽", labels: <String, String>{"en": "Cleaning & laundry", "ar": "تنظيف وغسيل"}, criteria: "Detergent, dish soap, surface cleaners, bleach, trash bags, laundry products"),
  Aisle(id: "paper_goods", emoji: "🧻", labels: <String, String>{"en": "Paper & disposables", "ar": "ورقيات ومستلزمات"}, criteria: "Toilet paper, tissues, kitchen roll, foil, cling film, disposable plates"),
  Aisle(id: "personal_care", emoji: "🧴", labels: <String, String>{"en": "Personal care", "ar": "عناية شخصية"}, criteria: "Shampoo, soap, toothpaste, deodorant, razors, cosmetics, feminine care"),
  Aisle(id: "health_pharmacy", emoji: "💊", labels: <String, String>{"en": "Health & pharmacy", "ar": "صحة وصيدلية"}, criteria: "Over-the-counter medicine, vitamins, first aid, thermometers, supplements"),
  Aisle(id: "baby", emoji: "👶", labels: <String, String>{"en": "Baby", "ar": "مستلزمات أطفال"}, criteria: "Infant formula, baby food, diapers, wipes, bottles, pacifiers, baby care"),
  Aisle(id: "pet", emoji: "🐾", labels: <String, String>{"en": "Pet", "ar": "مستلزمات حيوانات"}, criteria: "Pet food, litter, treats, pet care"),
  Aisle(id: "kitchen_home", emoji: "🍳", labels: <String, String>{"en": "Home & kitchen", "ar": "منزل ومطبخ"}, criteria: "Cookware, storage containers, light bulbs, batteries-free home items, cleaning tools"),
  Aisle(id: "electronics", emoji: "🔌", labels: <String, String>{"en": "Electronics", "ar": "إلكترونيات"}, criteria: "Batteries, chargers, cables, headphones, small electronics"),
  Aisle(id: "school_office", emoji: "✏️", labels: <String, String>{"en": "School & office", "ar": "مدرسة ومكتب"}, criteria: "Pens, paper, notebooks, printer supplies, school supplies, gift wrap"),
  Aisle(id: "frozen", emoji: "🧊", labels: <String, String>{"en": "Frozen", "ar": "مجمدات"}, criteria: "Frozen vegetables, frozen meals, pizza, ice cream, frozen pastry"),
  Aisle(id: "dairy_eggs", emoji: "🥛", labels: <String, String>{"en": "Dairy & eggs", "ar": "ألبان وبيض"}, criteria: "Milk, yogurt, butter, cream, eggs, plant milks, chilled desserts"),
  Aisle(id: "other", emoji: "📦", labels: <String, String>{"en": "Other", "ar": "أخرى"}, criteria: "Anything that does not fit the other sections"),
];

const List<String> kAisleIds = <String>[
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
];

const Map<String, String> kAisleEmoji = <String, String>{
  "produce": "🥬",
  "bakery": "🥖",
  "deli_cheese": "🧀",
  "meat_poultry": "🥩",
  "seafood": "🐟",
  "pantry": "🥫",
  "breakfast": "🥣",
  "baking": "🧁",
  "condiments_spices": "🧂",
  "international": "🌍",
  "snacks_sweets": "🍫",
  "beverages": "🥤",
  "household_cleaning": "🧽",
  "paper_goods": "🧻",
  "personal_care": "🧴",
  "health_pharmacy": "💊",
  "baby": "👶",
  "pet": "🐾",
  "kitchen_home": "🍳",
  "electronics": "🔌",
  "school_office": "✏️",
  "frozen": "🧊",
  "dairy_eggs": "🥛",
  "other": "📦",
};

const String kDefaultAisleId = 'other';

String aisleLabel(String id, String locale) {
  for (final Aisle a in kAisles) {
    if (a.id == id) return a.label(locale);
  }
  return id;
}
