import 'units.dart';

class ParsedQuantity {
  const ParsedQuantity({this.quantity, this.unit, required this.text});
  final double? quantity;
  final Unit? unit;
  final String text;
}

const Map<String, double> _fractions = {
  '½': 0.5,
  '¼': 0.25,
  '¾': 0.75,
  '⅓': 1 / 3,
  '⅔': 2 / 3,
  '⅕': 0.2,
  '⅖': 0.4,
  '⅗': 0.6,
  '⅘': 0.8,
  '⅙': 1 / 6,
  '⅚': 5 / 6,
  '⅛': 0.125,
  '⅜': 0.375,
  '⅝': 0.625,
  '⅞': 0.875,
};

String _normalizeDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const extended = '۰۱۲۳۴۵۶۷۸۹';
  final out = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final ai = arabic.indexOf(char);
    final ei = extended.indexOf(char);
    if (ai >= 0) {
      out.write(ai);
    } else if (ei >= 0) {
      out.write(ei);
    } else if (char == '٫') {
      out.write('.');
    } else {
      out.write(char);
    }
  }
  return out.toString();
}

final RegExp _numberRe = RegExp(
  '^(\\d+\\s*\\/\\s*\\d+|\\d+(?:[.,]\\d+)?|[${_fractions.keys.join()}])(\\s*[x×])?',
);

double? _parseNumber(String token) {
  if (_fractions.containsKey(token)) return _fractions[token];
  if (token.contains('/')) {
    final parts = token
        .split('/')
        .map((s) => double.tryParse(s.trim()))
        .toList();
    if (parts.length != 2 ||
        parts[0] == null ||
        parts[1] == null ||
        parts[1] == 0) {
      return null;
    }
    return parts[0]! / parts[1]!;
  }
  return double.tryParse(token.replaceAll(',', '.'));
}

/// Parses a leading (or trailing) quantity and optional unit. Mirrors the TS
/// implementation; shared vectors live in contracts/fixtures.
ParsedQuantity parseQuantityPrefix(String input) {
  final original = _normalizeDigits(input.trim());
  if (original.isEmpty) return const ParsedQuantity(text: '');

  final xLead = RegExp(r'^[x×]\s*(\d+(?:[.,]\d+)?)\s+').firstMatch(original);
  if (xLead != null) {
    final quantity = double.tryParse(xLead.group(1)!.replaceAll(',', '.'));
    if (quantity != null && quantity > 0) {
      return ParsedQuantity(
        quantity: quantity,
        unit: Unit.pcs,
        text: original.substring(xLead.end).trim(),
      );
    }
  }

  final match = _numberRe.firstMatch(original);
  if (match != null) {
    final quantity = _parseNumber(match.group(1)!);
    if (quantity == null || quantity <= 0 || quantity >= 1000000) {
      return ParsedQuantity(text: original);
    }
    final hasX = match.group(2) != null;
    final afterNumber = original.substring(match.end);
    Unit? unit = hasX ? Unit.pcs : null;
    var rest = afterNumber;

    if (!hasX) {
      if (afterNumber.isNotEmpty &&
          RegExp(r'^\p{L}', unicode: true).hasMatch(afterNumber)) {
        final glued = RegExp(
          r'^([\p{L}]+)(?:\s+|$)',
          unicode: true,
        ).firstMatch(afterNumber);
        final gluedUnit = glued == null
            ? null
            : kUnitSynonyms[glued.group(1)!.toLowerCase()];
        if (gluedUnit == null) return ParsedQuantity(text: original);
        unit = gluedUnit;
        rest = afterNumber.substring(glued!.end);
      } else {
        rest = afterNumber.replaceFirst(RegExp(r'^\s+'), '');
        final word = RegExp(
          r'^([\p{L}]+)(?:\s+|$)',
          unicode: true,
        ).firstMatch(rest);
        final wordUnit = word == null
            ? null
            : kUnitSynonyms[word.group(1)!.toLowerCase()];
        if (wordUnit != null) {
          unit = wordUnit;
          rest = rest.substring(word!.end);
        }
      }
    } else {
      rest = afterNumber.replaceFirst(RegExp(r'^\s+'), '');
    }

    rest = rest
        .replaceFirst(RegExp(r'^of\s+', caseSensitive: false), '')
        .trim();
    if (rest.isEmpty) return ParsedQuantity(text: original);
    return ParsedQuantity(quantity: quantity, unit: unit, text: rest);
  }

  final trail = RegExp(
    r'^(.*\S)\s+[x×]\s*(\d+(?:[.,]\d+)?)$',
    caseSensitive: false,
  ).firstMatch(original);
  if (trail != null) {
    final quantity = double.tryParse(trail.group(2)!.replaceAll(',', '.'));
    if (quantity != null && quantity > 0) {
      return ParsedQuantity(
        quantity: quantity,
        unit: Unit.pcs,
        text: trail.group(1)!.trim(),
      );
    }
  }
  return ParsedQuantity(text: original);
}

List<String> splitMultiAdd(String input) => input
    .split(RegExp(r'[\n;،、]+|,\s+'))
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .take(20)
    .toList();
