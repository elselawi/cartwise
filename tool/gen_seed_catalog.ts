/**
 * Generates app/assets/data/catalog_seed.json from a curated list of common
 * supermarket items. Canonical keys use the same algorithm as the server.
 */
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const CROCKFORD = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

function base32(bytes: Buffer): string {
  let bits = 0;
  let value = 0;
  let out = '';
  for (const byte of bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out += CROCKFORD[(value >>> (bits - 5)) & 31];
      bits -= 5;
    }
  }
  if (bits > 0) out += CROCKFORD[(value << (5 - bits)) & 31];
  return out;
}

function normalize(text: string): string {
  return text
    .normalize('NFKC')
    .toLowerCase()
    .trim()
    .replace(/[^\p{L}\p{N}\s+'-]/gu, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function key(name: string): string {
  return base32(createHash('sha256').update(normalize(name), 'utf8').digest()).slice(0, 16);
}

const items: Record<string, string[]> = {
  produce: [
    'tomato', 'cucumber', 'onion', 'garlic', 'potato', 'carrot', 'lettuce', 'spinach', 'cabbage',
    'broccoli', 'cauliflower', 'bell pepper', 'chili pepper', 'zucchini', 'eggplant', 'mushroom',
    'banana', 'apple', 'orange', 'lemon', 'lime', 'strawberry', 'grape', 'watermelon', 'mango',
    'date', 'avocado', 'pear', 'peach', 'pomegranate', 'parsley', 'coriander', 'mint', 'basil',
    'ginger', 'green onion', 'radish', 'beetroot', 'sweet potato', 'corn',
  ],
  bakery: [
    'bread', 'toast', 'loaf', 'breadcrumbs', 'white bread', 'whole wheat bread', 'sourdough bread',
    'baguette', 'pita bread', 'tortilla',
    'burger bun', 'hot dog bun', 'croissant', 'bagel', 'doughnut', 'muffin', 'cake', 'pie',
    'cookies', 'bread rolls', 'flatbread', 'rye bread', 'brioche', 'naan',
  ],
  deli_cheese: [
    'cheese', 'cheddar', 'mozzarella', 'parmesan', 'feta', 'ham', 'turkey', 'cold cuts',
    'sliced turkey', 'sliced ham', 'salami', 'chorizo', 'prosciutto', 'mortadella', 'feta cheese',
    'cheddar cheese', 'mozzarella', 'parmesan', 'cream cheese', 'halloumi', 'brie', 'camembert',
    'olives', 'hummus', 'tzatziki', 'coleslaw', 'potato salad', 'stuffed grape leaves',
  ],
  meat_poultry: [
    'meat', 'chicken', 'beef', 'lamb', 'pork', 'turkey', 'minced meat', 'sausages',
    'chicken breast', 'chicken thigh', 'whole chicken', 'ground beef', 'beef steak', 'beef brisket',
    'lamb chops', 'lamb mince', 'pork chops', 'pork belly', 'sausage', 'beef sausage', 'turkey breast',
    'duck', 'veal', 'liver', 'kidney', 'meatballs', 'burger patty', 'bacon',
  ],
  seafood: [
    'fish', 'salmon', 'tuna', 'shrimp', 'prawns', 'seafood',
    'salmon fillet', 'tuna steak', 'cod fillet', 'tilapia', 'sea bass', 'prawns',
    'crab', 'lobster', 'mussels', 'clams', 'oysters', 'squid', 'octopus', 'smoked salmon',
    'canned tuna', 'canned sardines', 'fish fingers', 'surimi', 'anchovies',
  ],
  pantry: [
    'rice', 'pasta', 'noodle', 'oil', 'cooking oil', 'vegetable oil', 'canned food', 'beans',
    'white rice', 'brown rice', 'basmati rice', 'jasmine rice', 'spaghetti', 'penne', 'macaroni',
    'noodles', 'instant noodles', 'flour', 'semolina', 'bulgur', 'couscous', 'quinoa', 'oats',
    'lentils', 'chickpeas', 'black beans', 'kidney beans', 'white beans', 'canned tomatoes',
    'tomato paste', 'canned corn', 'canned peas', 'olive oil', 'sunflower oil', 'vegetable oil',
    'coconut milk', 'peanut butter', 'tahini',
  ],
  breakfast: [
    'cereal', 'breakfast cereal', 'corn flakes', 'granola', 'muesli', 'bran cereal', 'honey', 'jam',
    'strawberry jam', 'marmalade',
    'chocolate spread', 'maple syrup', 'breakfast bar', 'porridge oats', 'pancake mix', 'croissant cereal',
    'date syrup', 'halva', 'fruit preserve', 'nut butter', 'cereal bars', 'instant porridge',
  ],
  baking: [
    'sugar', 'salt', 'baking powder', 'baking soda', 'yeast', 'white sugar', 'brown sugar',
    'powdered sugar', 'vanilla extract',
    'cocoa powder', 'chocolate chips', 'cake mix', 'brownie mix', 'icing sugar', 'food colouring',
    'gelatin', 'cornstarch', 'almond flour', 'desiccated coconut', 'sprinkles', 'custard powder', 'marzipan',
  ],
  condiments_spices: [
    'sauce', 'spice', 'dressing', 'pepper', 'ketchup', 'mayonnaise', 'mustard', 'hot sauce',
    'soy sauce', 'vinegar', 'balsamic vinegar',
    'salt', 'black pepper', 'paprika', 'cumin', 'coriander powder', 'turmeric', 'cinnamon',
    'curry powder', 'chili powder', 'oregano', 'thyme', 'bay leaves', 'stock cubes', 'pickles',
    'barbecue sauce', 'salad dressing', 'sriracha', 'harissa', 'sumac', 'zaatar', 'cardamom',
    'nutmeg', 'cloves',
  ],
  international: [
    'sushi nori', 'miso paste', 'wasabi', 'rice vinegar', 'coconut cream', 'curry paste',
    'taco shells', 'salsa', 'refried beans', 'tortilla chips', 'ramen', 'kimchi', 'gochujang',
    'fish sauce', 'oyster sauce', 'hoisin sauce', 'pesto', 'gnocchi', 'polenta', 'couscous box',
  ],
  snacks_sweets: [
    'snack', 'chips', 'crisps', 'nuts', 'chocolate', 'biscuit', 'cracker', 'candy',
    'potato chips', 'tortilla chips', 'popcorn', 'pretzels', 'peanuts', 'almonds', 'cashews',
    'pistachios', 'walnuts', 'chocolate bar', 'milk chocolate', 'dark chocolate', 'candy', 'gummy bears',
    'biscuits', 'wafer', 'rice cakes', 'trail mix', 'dried fruit', 'raisins', 'dates', 'halva bar',
    'ice cream cone', 'lollipop', 'marshmallow',
  ],
  beverages: [
    'drink', 'juice', 'soda', 'soft drink', 'tea', 'coffee', 'mineral water', 'water',
    'sparkling water', 'orange juice', 'apple juice', 'mango juice', 'cola', 'lemonade',
    'energy drink', 'sports drink', 'coffee beans', 'ground coffee', 'instant coffee', 'black tea',
    'green tea', 'herbal tea', 'hot chocolate', 'drink mix', 'coconut water', 'tomato juice',
    'iced tea', 'ginger ale', 'tonic water',
  ],
  household_cleaning: [
    'detergent', 'cleaning product', 'cleaning spray', 'dishwashing liquid', 'laundry soap',
    'laundry detergent', 'fabric softener', 'dish soap', 'dishwasher tablets', 'surface cleaner',
    'glass cleaner', 'bathroom cleaner', 'bleach', 'floor cleaner', 'toilet cleaner', 'trash bags',
    'sponges', 'scouring pads', 'rubber gloves', 'mop', 'broom', 'laundry pods', 'stain remover',
    'air freshener', 'oven cleaner',
  ],
  paper_goods: [
    'paper towel', 'tissue', 'napkin', 'toilet paper', 'kitchen roll', 'tissues', 'paper towels',
    'napkins', 'aluminium foil',
    'cling film', 'baking paper', 'freezer bags', 'sandwich bags', 'disposable plates',
    'disposable cups', 'disposable cutlery', 'paper straws', 'coffee filters', 'bin liners',
    'wet wipes', 'cotton pads', 'cotton buds', 'gift wrap',
  ],
  personal_care: [
    'soap', 'toothpaste', 'toothbrush', 'shampoo', 'conditioner', 'body wash', 'bar soap',
    'hand soap', 'toothbrush',
    'mouthwash', 'dental floss', 'deodorant', 'razor', 'shaving cream', 'body lotion', 'face wash',
    'sunscreen', 'lip balm', 'cotton swabs', 'hair gel', 'comb', 'feminine pads', 'tampons',
    'makeup remover', 'perfume',
  ],
  health_pharmacy: [
    'medicine', 'painkiller', 'plaster', 'bandage', 'paracetamol', 'ibuprofen', 'aspirin',
    'antacid', 'cough syrup', 'throat lozenges', 'vitamin c',
    'vitamin d', 'multivitamin', 'iron supplement', 'bandages', 'plasters', 'antiseptic cream',
    'thermometer', 'face mask', 'hand sanitiser', 'saline nasal spray', 'eye drops', 'pain relief gel',
    'allergy tablets', 'oral rehydration salts',
  ],
  baby: [
    'diaper', 'nappy', 'baby formula', 'baby food', 'wipes',
    'diapers size 1', 'diapers size 2', 'diapers size 3', 'diapers size 4', 'diapers size 5',
    'baby wipes', 'infant formula', 'follow-on formula', 'baby cereal', 'baby food jar', 'baby bottle',
    'pacifier', 'baby shampoo', 'baby lotion', 'nappy cream', 'baby oil', 'teething gel',
    'sippy cup', 'baby bib', 'cotton wool',
  ],
  pet: [
    'dog food', 'cat food', 'pet food', 'dry dog food', 'wet dog food', 'dog treats', 'dog leash',
    'wet cat food',
    'cat treats', 'cat litter', 'litter box', 'bird seed', 'fish food', 'hamster food',
    'pet shampoo', 'flea treatment', 'pet toys', 'poop bags', 'cat scratching post', 'dog collar',
    'rabbit food', 'pet bowl',
  ],
  kitchen_home: [
    'container', 'food wrap', 'light bulb', 'battery', 'candle', 'matches', 'lighter',
    'storage container', 'batteries', 'candles',
    'kitchen sponge', 'cutting board', 'frying pan', 'saucepan', 'baking tray', 'measuring cup',
    'whisk', 'spatula', 'can opener', 'bottle opener', 'kitchen scale', 'food thermometer',
    'ice cube tray', 'laundry basket', 'hangers', 'sewing kit',
  ],
  electronics: [
    'aa batteries', 'aaa batteries', 'phone charger', 'usb cable', 'power bank', 'headphones',
    'earbuds', 'bluetooth speaker', 'usb stick', 'memory card', 'extension cord', 'hdmi cable',
    'smart bulb', 'webcam', 'mouse', 'keyboard', 'laptop stand', 'phone case', 'screen protector',
    'cable organiser',
  ],
  school_office: [
    'pen', 'pencil', 'eraser', 'sharpener', 'ruler', 'notebook', 'sticky notes', 'paper',
    'ballpoint pen',
    'printer paper', 'ink cartridge', 'stapler', 'paper clips', 'scissors', 'glue stick',
    'highlighter', 'marker', 'folder', 'envelope', 'calculator', 'backpack', 'pencil case',
    'gift bag', 'tape',
  ],
  frozen: [
    'frozen vegetables', 'frozen fruit', 'fries', 'frozen peas', 'frozen corn',
    'frozen mixed vegetables', 'frozen spinach', 'frozen broccoli',
    'frozen french fries', 'frozen pizza', 'frozen lasagna', 'frozen chicken nuggets', 'frozen fish fingers',
    'ice cream', 'frozen yogurt', 'frozen berries', 'frozen mango', 'frozen pastry', 'frozen dough',
    'frozen shrimp', 'frozen dumplings', 'frozen waffles', 'ice cubes',
  ],
  dairy_eggs: [
    'milk', 'cheese', 'cream', 'egg', 'yogurt', 'butter', 'whole milk', 'skim milk',
    'semi-skimmed milk', 'oat milk', 'almond milk', 'soy milk',
    'margarine', 'heavy cream', 'sour cream', 'yogurt', 'greek yogurt', 'labneh', 'eggs', 'cream cheese spread',
    'cottage cheese', 'condensed milk', 'evaporated milk', 'whipping cream', 'kefir', 'buttermilk',
  ],
  other: [
    'ice', 'firewood', 'charcoal', 'newspaper', 'umbrella', 'sunglasses', 'earplugs', 'face masks',
    'hand warmers', 'phone credit', 'gift card', 'stamps', 'picture frame', 'vase', 'plant pot',
    'soil', 'seeds', 'bird feeder', 'umbrella stand', 'shoe polish',
  ],
};

const out: Array<{ n: string; a: string; k: string }> = [];
const seen = new Set<string>();
function add(aisle: string, name: string) {
  const k = key(name);
  if (seen.has(k)) return;
  seen.add(k);
  out.push({ n: name, a: aisle, k });
}
for (const [aisle, names] of Object.entries(items)) {
  for (const name of names) add(aisle, name);
}

// Arabic names are first-class offline suggestions and aisle hits: an Arabic
// household must get instant categorization without waiting for AI.
const arabicRows = readFileSync(resolve(root, 'contracts/seed_ar.tsv'), 'utf8')
  .split('\n')
  .map((line) => line.trim())
  .filter(Boolean);
for (const line of arabicRows) {
  const [aisle, ...rest] = line.split('\t');
  const name = rest.join('\t').trim();
  if (!aisle || !name) continue;
  if (!(aisle in items)) throw new Error(`Unknown aisle in seed_ar.tsv: ${aisle}`);
  add(aisle, name);
}

const payload = { version: 3, items: out };
const path = resolve(root, 'app/assets/data/catalog_seed.json');
writeFileSync(path, JSON.stringify(payload) + '\n');
console.log(`wrote ${out.length} seed items to ${path}`);

// Keep the countries file honest: the client bundles it.
const countries = readFileSync(resolve(root, 'app/assets/data/countries.json'), 'utf8');
JSON.parse(countries);
