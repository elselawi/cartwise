import 'dart:math';

const String _crockford = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
int _lastMs = -1;
final List<int> _randomBytes = List.filled(10, 0);

String _encodeBase32(List<int> bytes) {
  var bits = 0;
  var value = 0;
  final out = StringBuffer();
  for (final byte in bytes) {
    value = (value << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      out.write(_crockford[(value >> (bits - 5)) & 31]);
      bits -= 5;
    }
  }
  if (bits > 0) out.write(_crockford[(value << (5 - bits)) & 31]);
  return out.toString();
}

/// Monotonic ULID, compatible with the server's ids.
String ulid([DateTime? at]) {
  final ms = (at ?? DateTime.now()).millisecondsSinceEpoch;
  final timePart = StringBuffer();
  var t = ms;
  final chars = List.filled(10, '0');
  for (var i = 9; i >= 0; i--) {
    chars[i] = _crockford[t % 32];
    t ~/= 32;
  }
  timePart.write(chars.join());
  if (ms == _lastMs) {
    for (var i = _randomBytes.length - 1; i >= 0; i--) {
      if (_randomBytes[i] < 255) {
        _randomBytes[i]++;
        break;
      }
      _randomBytes[i] = 0;
    }
  } else {
    final rand = Random.secure();
    for (var i = 0; i < _randomBytes.length; i++) {
      _randomBytes[i] = rand.nextInt(256);
    }
    _lastMs = ms;
  }
  return '$timePart${_encodeBase32(_randomBytes).substring(0, 16)}';
}

String randomHex(int bytes) {
  final rand = Random.secure();
  return List.generate(bytes, (_) => rand.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
