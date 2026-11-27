import 'dart:math' as math;

import 'package:intl/intl.dart';

/// Money is always integer minor units. This is the only file that converts.
int toMinor(num major, int exp) => (major * math.pow(10, exp)).round();

double fromMinor(int minor, int exp) => minor / math.pow(10, exp);

double roundSig(num value, [int digits = 2]) {
  if (value == 0 || !value.isFinite) return 0;
  final d = (math.log(value.abs()) / math.ln10).ceil();
  final power = digits - d;
  final magnitude = math.pow(10, power);
  return (value * magnitude).round() / magnitude;
}

double median(List<num> values) {
  if (values.isEmpty) return 0;
  final sorted = [...values]..sort();
  final mid = sorted.length ~/ 2;
  return sorted.length.isEven
      ? (sorted[mid - 1] + sorted[mid]) / 2
      : sorted[mid].toDouble();
}

String? arabicCurrencySymbol(String currency) =>
    _arabicCurrencySymbols[currency];

const _arabicCurrencySymbols = <String, String>{
  'AED': 'د.إ',
  'BHD': 'د.ب',
  'DZD': 'د.ج',
  'EGP': 'ج.م',
  'IQD': 'د.ع',
  'JOD': 'د.أ',
  'KWD': 'د.ك',
  'LBP': 'ل.ل',
  'LYD': 'د.ل',
  'MAD': 'د.م',
  'OMR': 'ر.ع',
  'QAR': 'ر.ق',
  'SAR': 'ر.س',
  'SDG': 'ج.س',
  'SYP': 'ل.س',
  'TND': 'د.ت',
  'YER': 'ر.ي',
  'USD': 'US\$',
  'EUR': '€',
  'GBP': '£',
  'TRY': '₺',
};

String formatMinor(
  int minor,
  String currency,
  int exp, {
  String locale = 'en',
}) {
  try {
    final body = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: exp,
    ).format(fromMinor(minor, exp));
    final localized = locale.startsWith('ar')
        ? _arabicCurrencySymbols[currency]
        : null;
    final symbol =
        localized ??
        NumberFormat.simpleCurrency(
          locale: locale,
          name: currency,
        ).currencySymbol;
    if (symbol.trim().isEmpty) return body;
    final alphabetic = RegExp(r'\p{L}', unicode: true).hasMatch(symbol);
    return alphabetic ? '$body $symbol' : '$symbol$body';
  } catch (_) {
    return '${fromMinor(minor, exp).toStringAsFixed(exp)} $currency';
  }
}

int? parseMoneyToMinor(String input, int exp) {
  final cleaned = input
      .trim()
      .replaceAll(RegExp(r'\s'), '')
      .replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(cleaned)) return null;
  final value = double.tryParse(cleaned);
  if (value == null || value < 0 || value > 1000000) return null;
  return toMinor(value, exp);
}

int usdToMicros(num usd) => (usd * 1000000).round();
double microsToUsd(int micros) => micros / 1000000;
