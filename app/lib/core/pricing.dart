import 'db/database.dart';
import 'units.dart';

extension ItemPricing on Item {
  Unit? get parsedUnit => Unit.tryParse(unit);

  double get multiplier {
    final basis = Basis(
      value: priceBasisValue ?? 1,
      unit: Unit.tryParse(priceBasisUnit) ?? Unit.pcs,
    );
    return lineMultiplier(quantity, parsedUnit, basis, pricePieceG);
  }

  LineValues? get line =>
      lineValues(priceTypMinor, priceLowMinor, priceHighMinor, multiplier);

  int? get lineTypMinor => line?.typ;

  bool get hasPrice => priceTypMinor != null;

  bool get mustBuy => importanceLevel == 'must';

  bool get isEstimate => priceSource == 'ai' || priceSource == null;
}

extension TripTotals on List<Item> {
  int get estimatedTotal => fold(0, (sum, item) => sum + (item.lineTypMinor ?? 0));

  int get actualTotal => fold(
        0,
        (sum, item) => sum + (item.pricePaidMinor ?? item.lineTypMinor ?? 0),
      );

  int get unpricedCount => where((item) => !item.hasPrice).length;

  int get mustCount => where((item) => item.mustBuy).length;
}
