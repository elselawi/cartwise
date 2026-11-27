import 'package:intl/intl.dart';

import 'api/models.dart';
import 'db/database.dart';
import 'generated/aisles.g.dart';
import 'money.dart';

String localeFor(House? house) => house?.language == 'ar' ? 'ar' : 'en';

String moneyText(House? house, int? minor, {bool approximate = false}) {
  if (house == null || minor == null) return '';
  final formatted = formatMinor(minor, house.currency, house.currencyExp, locale: localeFor(house));
  return approximate ? '≈ $formatted' : formatted;
}

String rangeText(House? house, int? low, int? high) {
  if (house == null || low == null || high == null) return '';
  return '${formatMinor(low, house.currency, house.currencyExp, locale: localeFor(house))}–'
      '${formatMinor(high, house.currency, house.currencyExp, locale: localeFor(house))}';
}

String quantityText(double? quantity, String? unit) {
  if (quantity == null) return '';
  final rounded = quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return unit == null || unit.isEmpty ? rounded : '$rounded $unit';
}

String aisleName(String id, String locale) => aisleLabel(id, locale);
String aisleEmoji(String id) => kAisleEmoji[id] ?? '📦';

String relativeDay(int? ms, {String locale = 'en'}) {
  if (ms == null) return '';
  final date = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final diff = DateTime(now.year, now.month, now.day).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (diff <= 0) return locale == 'ar' ? 'اليوم' : 'today';
  if (diff == 1) return locale == 'ar' ? 'أمس' : 'yesterday';
  if (diff < 7) return locale == 'ar' ? 'قبل $diff أيام' : '$diff days ago';
  return DateFormat.yMMMd(locale).format(date);
}

String aiStateLabel(String state, {required bool isOwner}) {
  switch (state) {
    case 'no_key':
      return isOwner ? 'AI needs a key' : 'Ask the owner for AI';
    case 'key_error':
      return 'AI key problem';
    case 'paused_budget':
      return 'AI paused by budget';
    default:
      return 'AI is on';
  }
}

String currencySymbol(House? house) {
  if (house == null) return '';
  try {
    return NumberFormat.simpleCurrency(locale: localeFor(house), name: house.currency).currencySymbol;
  } catch (_) {
    return house.currency;
  }
}

String imageUrlFor(House? house, String? photoKey, String origin) {
  if (photoKey == null || photoKey.isEmpty) return '';
  if (photoKey.startsWith('img/')) return '$origin/$photoKey';
  return '$origin/img/$photoKey.webp';
}

String memberName(List<Member> members, String? userId) {
  for (final member in members) {
    if (member.userId == userId) return member.displayName;
  }
  return '';
}

String errorMessage(Object error) {
  if (error is ApiException) return error.message;
  return error.toString();
}
