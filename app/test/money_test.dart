import 'dart:convert';
import 'dart:io';

import 'package:cartwise/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('../contracts/fixtures/$name').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  group('money vectors', () {
    final vectors = _fixture('price_vectors.json');
    test('toMinor matches the shared vectors', () {
      for (final row in (vectors['money'] as List).cast<Map>()) {
        expect(
          toMinor(row['major'] as num, row['exp'] as int),
          row['minor'],
          reason: 'major=${row['major']} exp=${row['exp']}',
        );
      }
    });
    test('roundSig matches the shared vectors', () {
      for (final row in (vectors['roundSig'] as List).cast<Map>()) {
        expect(
          roundSig(row['value'] as num),
          closeTo(row['expected'] as num, 1e-12),
        );
      }
    });
    test('format and parse', () {
      expect(fromMinor(349, 2), 3.49);
      expect(parseMoneyToMinor('2,50', 2), 250);
      expect(parseMoneyToMinor('-1', 2), isNull);
      expect(parseMoneyToMinor('2.50', 3), 2500);
      expect(median([3, 1, 2]), 2);
    });
    test('Arabic currency symbols stay in reading order', () {
      expect(formatMinor(3000000, 'IQD', 3, locale: 'ar'), '3,000.000 د.ع');
      expect(formatMinor(12345, 'USD', 2, locale: 'ar'), '123.45 US\$');
    });
  });
}
