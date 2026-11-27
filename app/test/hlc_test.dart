import 'package:cartwise/core/hlc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hlc is fixed width and monotonic', () {
    final hlc = Hlc(node: 'test');
    final a = hlc.next(DateTime.fromMillisecondsSinceEpoch(1764230400000));
    final b = hlc.next(DateTime.fromMillisecondsSinceEpoch(1764230400000));
    expect(a, matches(r'^\d{13}-[0-9a-z]{4}-test$'));
    expect(b.compareTo(a), greaterThan(0));
  });

  test('receive advances the clock', () {
    final hlc = Hlc(node: 'test');
    hlc.receive('1764230401000-0001-abcd');
    final next = hlc.next(DateTime.fromMillisecondsSinceEpoch(1764230400000));
    expect(next.compareTo('1764230401000-0001-abcd'), greaterThan(0));
  });
}
