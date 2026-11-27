import 'package:cartwise/core/db/database.dart';
import 'package:cartwise/features/shopping/shopping_logic.dart';
import 'package:flutter_test/flutter_test.dart';

Item item({
  required String id,
  String name = 'item',
  String aisle = 'produce',
  String status = 'open',
  String? level,
  int? priceMinor = 100,
  double? qty = 1,
  String? unit,
  int? paidMinor,
  String? canonical,
  int createdAt = 1,
}) =>
    Item(
      id: id,
      houseId: 'h',
      listId: 'l',
      rawText: name,
      name: name,
      nameSource: 'raw',
      nameEn: name,
      canonicalKey: canonical,
      quantity: qty,
      unit: unit,
      aisleId: aisle,
      aisleSource: 'local',
      importanceLevel: level,
      priceTypMinor: priceMinor,
      priceBasisValue: 1,
      priceBasisUnit: 'pcs',
      priceSource: 'ai',
      status: status,
      pricePaidMinor: paidMinor,
      enrichState: 'done',
      enrichAttempts: 0,
      needsClarification: false,
      dietConflict: false,
      createdBy: 'u',
      clocksJson: '{}',
      seq: 1,
      createdAt: createdAt,
      updatedAt: createdAt,
    );

void main() {
  test('section order always covers all 24 aisles exactly once', () {
    final order = sectionOrderFor(null);
    expect(order, hasLength(24));
    expect(order.toSet(), hasLength(24));
  });

  test('sections follow store order and finished sections move last', () {
    final order = ['dairy_eggs', 'produce', 'other'];
    final sections = buildSections([
      item(id: '1', aisle: 'produce', createdAt: 1),
      item(id: '2', aisle: 'dairy_eggs', createdAt: 2),
      item(id: '3', aisle: 'dairy_eggs', status: 'checked', createdAt: 3),
      item(id: '4', aisle: 'other', status: 'checked', createdAt: 4),
    ], order);
    expect(sections.first.aisleId, 'dairy_eggs');
    expect(sections[1].aisleId, 'produce');
    expect(sections.last.finished, isTrue);
  });

  test('fit defers open non-must items and never defers must', () {
    final plan = planFitToBudget(
      budgetMinor: 1000,
      items: [
        item(id: 'must', level: 'must', priceMinor: 600),
        item(id: 'nice', level: 'nice', priceMinor: 900),
        item(id: 'should', level: 'should', priceMinor: 200),
      ],
    );
    expect(plan.deferred.map((i) => i.id), contains('nice'));
    expect(plan.deferred.map((i) => i.id), isNot(contains('must')));
    expect(plan.projectedMinor, lessThanOrEqualTo(1000));
  });

  test('fit reports an over-budget plan when only must items remain', () {
    final plan = planFitToBudget(
      budgetMinor: 100,
      items: [item(id: 'must', level: 'must', priceMinor: 500)],
    );
    expect(plan.fits, isFalse);
    expect(plan.overByMinor, 400);
    expect(plan.deferred, isEmpty);
  });

  test('merge keeps trip state over stale open rows', () {
    final open = item(id: '1', status: 'open');
    final checked = item(id: '1', status: 'checked');
    final merged = mergeTripItems([open], [checked]);
    expect(merged, hasLength(1));
    expect(merged.single.status, 'checked');
  });

  test('bought-together finds a co-occurring item in the section', () {
    final history = [
      for (var i = 0; i < 3; i++)
        HistoryEntry(
          id: 'h$i-a',
          houseId: 'h',
          canonicalKey: 'bread',
          name: 'bread',
          aisleId: 'bakery',
          currency: 'USD',
          currencyExp: 2,
          boughtAt: 1000 + i,
          tripId: 't$i',
          seq: i,
        ),
      for (var i = 0; i < 3; i++)
        HistoryEntry(
          id: 'h$i-b',
          houseId: 'h',
          canonicalKey: 'butter',
          name: 'butter',
          aisleId: 'dairy_eggs',
          currency: 'USD',
          currencyExp: 2,
          boughtAt: 1000 + i,
          tripId: 't$i',
          seq: i,
        ),
    ];
    final suggestion = findBoughtTogetherSuggestion(
      tripItems: [item(id: 'bread', name: 'bread', aisle: 'bakery', canonical: 'bread')],
      history: history,
      aisleId: 'dairy_eggs',
    );
    expect(suggestion?.canonicalKey, 'butter');
    expect(suggestion?.confidence, 1);
  });
}
