import 'dart:convert';
import 'dart:io';

import 'package:cartwise/core/format.dart';
import 'package:cartwise/core/quantity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('quantity parser matches shared vectors', () {
    final rows = jsonDecode(
      File('../contracts/fixtures/quantity_vectors.json').readAsStringSync(),
    ) as List<dynamic>;
    for (final raw in rows.cast<Map>()) {
      final parsed = parseQuantityPrefix(raw['input'] as String);
      expect(parsed.quantity, raw['quantity'], reason: raw['input'] as String);
      expect(parsed.unit?.id, raw['unit'], reason: raw['input'] as String);
      expect(parsed.text, raw['text'], reason: raw['input'] as String);
    }
  });

  test('quantity text localizes units', () {
    expect(quantityText(2, 'kg', locale: 'ar'), '2 كجم');
    expect(quantityText(3, 'pcs', locale: 'ar'), '3 حبة');
    expect(quantityText(2, 'kg'), '2 kg');
  });

  test('split multi add', () {
    expect(splitMultiAdd('milk, 2 dozen eggs; bread\nbutter، jam'), [
      'milk',
      '2 dozen eggs',
      'bread',
      'butter',
      'jam',
    ]);
  });
}
