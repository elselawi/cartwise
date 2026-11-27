import 'dart:convert';
import 'dart:io';

import 'package:cartwise/core/units.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('line multiplier matches shared vectors', () {
    final fixture = jsonDecode(File('../contracts/fixtures/price_vectors.json').readAsStringSync())
        as Map<String, dynamic>;
    for (final raw in (fixture['lineMultiplier'] as List).cast<Map>()) {
      final result = lineMultiplier(
        (raw['qty'] as num?)?.toDouble(),
        Unit.tryParse(raw['unit'] as String?),
        Basis(
          value: (raw['basisValue'] as num).toDouble(),
          unit: Unit.tryParse(raw['basisUnit'] as String) ?? Unit.pcs,
        ),
        (raw['pieceG'] as num?)?.toDouble(),
      );
      expect(result, closeTo((raw['expected'] as num).toDouble(), 1e-9));
    }
  });

  test('line values round to minor units', () {
    final line = lineValues(250, 200, 300, 2)!;
    expect(line.typ, 500);
    expect(line.low, 400);
    expect(line.high, 600);
    expect(lineValues(null, null, null, 1), isNull);
  });
}
