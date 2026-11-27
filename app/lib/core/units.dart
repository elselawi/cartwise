enum Unit {
  pcs('pcs'),
  g('g'),
  kg('kg'),
  ml('ml'),
  l('l'),
  pack('pack'),
  dozen('dozen'),
  box('box'),
  bottle('bottle'),
  can('can'),
  jar('jar'),
  bag('bag'),
  roll('roll'),
  bunch('bunch'),
  loaf('loaf'),
  tray('tray'),
  tube('tube');

  const Unit(this.id);
  final String id;

  static Unit? tryParse(String? value) {
    if (value == null) return null;
    for (final unit in Unit.values) {
      if (unit.id == value) return unit;
    }
    return null;
  }
}

const Map<String, Unit> kUnitSynonyms = {
  'kg': Unit.kg,
  'kilo': Unit.kg,
  'kilos': Unit.kg,
  'kilogram': Unit.kg,
  'kilograms': Unit.kg,
  'g': Unit.g,
  'gr': Unit.g,
  'gram': Unit.g,
  'grams': Unit.g,
  'l': Unit.l,
  'lt': Unit.l,
  'ltr': Unit.l,
  'liter': Unit.l,
  'litre': Unit.l,
  'liters': Unit.l,
  'litres': Unit.l,
  'ml': Unit.ml,
  'pcs': Unit.pcs,
  'pc': Unit.pcs,
  'piece': Unit.pcs,
  'pieces': Unit.pcs,
  'pack': Unit.pack,
  'pk': Unit.pack,
  'packet': Unit.pack,
  'packets': Unit.pack,
  'dozen': Unit.dozen,
  'doz': Unit.dozen,
  'box': Unit.box,
  'boxes': Unit.box,
  'bottle': Unit.bottle,
  'bottles': Unit.bottle,
  'can': Unit.can,
  'cans': Unit.can,
  'tin': Unit.can,
  'tins': Unit.can,
  'jar': Unit.jar,
  'jars': Unit.jar,
  'bag': Unit.bag,
  'bags': Unit.bag,
  'roll': Unit.roll,
  'rolls': Unit.roll,
  'bunch': Unit.bunch,
  'bunches': Unit.bunch,
  'loaf': Unit.loaf,
  'loaves': Unit.loaf,
  'tray': Unit.tray,
  'trays': Unit.tray,
  'tube': Unit.tube,
  'tubes': Unit.tube,
  'كجم': Unit.kg,
  'كغ': Unit.kg,
  'كيلو': Unit.kg,
  'كيلوغرام': Unit.kg,
  'كيلوغرامات': Unit.kg,
  'غ': Unit.g,
  'غرام': Unit.g,
  'غرامات': Unit.g,
  'جرام': Unit.g,
  'جرامات': Unit.g,
  'ل': Unit.l,
  'لتر': Unit.l,
  'لترات': Unit.l,
  'ليتر': Unit.l,
  'مل': Unit.ml,
  'مليلتر': Unit.ml,
  'حبة': Unit.pcs,
  'حبات': Unit.pcs,
  'قطعة': Unit.pcs,
  'قطع': Unit.pcs,
  'باكيت': Unit.pack,
  'عبوة': Unit.pack,
  'علبة': Unit.pack,
  'علب': Unit.pack,
  'كرتون': Unit.box,
  'زجاجة': Unit.bottle,
  'قارورة': Unit.bottle,
  'معلبة': Unit.can,
  'معلب': Unit.can,
  'كيس': Unit.bag,
  'أكياس': Unit.bag,
  'رول': Unit.roll,
  'لفة': Unit.roll,
  'رغيف': Unit.loaf,
  'أرغفة': Unit.loaf,
  'صينية': Unit.tray,
  'أنبوب': Unit.tube,
  'دزينة': Unit.dozen,
  'دستة': Unit.dozen,
  'حزمة': Unit.bunch,
};

enum UnitFamily { mass, vol, count }

UnitFamily familyOf(Unit? unit) {
  if (unit == Unit.g || unit == Unit.kg) return UnitFamily.mass;
  if (unit == Unit.ml || unit == Unit.l) return UnitFamily.vol;
  return UnitFamily.count;
}

double toBase(Unit? unit) {
  switch (unit) {
    case Unit.g:
    case Unit.ml:
      return 1;
    case Unit.kg:
    case Unit.l:
      return 1000;
    case Unit.dozen:
      return 12;
    default:
      return 1;
  }
}

class Basis {
  const Basis({required this.value, required this.unit});
  final double value;
  final Unit unit;
}

/// Identical implementation to worker/src/domain/price.ts.
double lineMultiplier(double? qty, Unit? unit, Basis basis, double? pieceG) {
  if (qty == null) return 1;
  final u = unit ?? Unit.pcs;
  if (familyOf(u) == familyOf(basis.unit)) {
    return (qty * toBase(u)) / (basis.value * toBase(basis.unit));
  }
  if (familyOf(u) == UnitFamily.count &&
      familyOf(basis.unit) != UnitFamily.count &&
      pieceG != null &&
      pieceG > 0) {
    return (qty * toBase(u) * pieceG) / (basis.value * toBase(basis.unit));
  }
  return qty;
}

class LineValues {
  const LineValues({required this.typ, required this.low, required this.high});
  final int typ;
  final int low;
  final int high;
}

LineValues? lineValues(int? typ, int? low, int? high, double multiplier) {
  if (typ == null) return null;
  final mul = multiplier.isFinite && multiplier > 0 ? multiplier : 1.0;
  return LineValues(
    typ: (typ * mul).round(),
    low: ((low ?? typ) * mul).round(),
    high: ((high ?? typ) * mul).round(),
  );
}

String unitLabel(Unit? unit, {String locale = 'en'}) {
  final ar = locale.startsWith('ar');
  switch (unit) {
    case Unit.pcs:
      return ar ? 'حبة' : 'pcs';
    case Unit.g:
      return ar ? 'غ' : 'g';
    case Unit.kg:
      return ar ? 'كجم' : 'kg';
    case Unit.ml:
      return ar ? 'مل' : 'ml';
    case Unit.l:
      return ar ? 'ل' : 'L';
    case Unit.pack:
      return ar ? 'عبوة' : 'pack';
    case Unit.dozen:
      return ar ? 'دزينة' : 'dozen';
    case Unit.box:
      return ar ? 'علبة' : 'box';
    case Unit.bottle:
      return ar ? 'زجاجة' : 'bottle';
    case Unit.can:
      return ar ? 'علبة معدنية' : 'can';
    case Unit.jar:
      return ar ? 'برطمان' : 'jar';
    case Unit.bag:
      return ar ? 'كيس' : 'bag';
    case Unit.roll:
      return ar ? 'لفة' : 'roll';
    case Unit.bunch:
      return ar ? 'حزمة' : 'bunch';
    case Unit.loaf:
      return ar ? 'رغيف' : 'loaf';
    case Unit.tray:
      return ar ? 'صينية' : 'tray';
    case Unit.tube:
      return ar ? 'أنبوب' : 'tube';
    case null:
      return '';
  }
}
