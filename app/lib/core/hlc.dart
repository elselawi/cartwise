import 'dart:math';

/// Hybrid logical clock strings, identical to worker/src/domain/hlc.ts.
class Hlc {
  Hlc({String? node})
      : node = node ?? _randomNode();

  final String node;
  int _ms = 0;
  int _counter = 0;

  static String _randomNode() {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure();
    return List.generate(4, (_) => alphabet[rand.nextInt(alphabet.length)]).join();
  }

  String next([DateTime? now]) {
    final millis = (now ?? DateTime.now()).millisecondsSinceEpoch;
    if (millis > _ms) {
      _ms = millis;
      _counter = 0;
    } else {
      _counter++;
      if (_counter >= 1679616) {
        _ms++;
        _counter = 0;
      }
    }
    return _format(_ms, _counter, node);
  }

  void receive(String? hlc) {
    if (hlc == null) return;
    final parsed = parseHlc(hlc);
    if (parsed == null) return;
    if (parsed.ms > _ms || (parsed.ms == _ms && parsed.counter > _counter)) {
      _ms = parsed.ms;
      _counter = parsed.counter;
    }
  }

  static String _format(int ms, int counter, String node) {
    final msPart = ms.toString().padLeft(13, '0');
    final counterPart = counter.toRadixString(36).padLeft(4, '0');
    return '$msPart-$counterPart-$node';
  }
}

class ParsedHlc {
  const ParsedHlc(this.ms, this.counter, this.node);
  final int ms;
  final int counter;
  final String node;
}

ParsedHlc? parseHlc(String value) {
  final match = RegExp(r'^(\d{13})-([0-9a-z]{4})-([0-9a-z]{4})$').firstMatch(value);
  if (match == null) return null;
  final ms = int.tryParse(match.group(1)!);
  final counter = int.tryParse(match.group(2)!, radix: 36);
  if (ms == null || counter == null) return null;
  return ParsedHlc(ms, counter, match.group(3)!);
}

bool hlcWins(String a, String? b) => b == null || a.compareTo(b) > 0;
