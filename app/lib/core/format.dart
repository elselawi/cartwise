import 'package:intl/intl.dart';

import 'api/models.dart';
import 'db/database.dart';
import '../l10n/app_localizations.dart';
import 'generated/aisles.g.dart';
import 'money.dart';
import 'units.dart';

String localeFor(House? house) => house?.language == 'ar' ? 'ar' : 'en';

String moneyText(House? house, int? minor, {bool approximate = false}) {
  if (house == null || minor == null) return '';
  final formatted = formatMinor(
    minor,
    house.currency,
    house.currencyExp,
    locale: localeFor(house),
  );
  return approximate ? '≈ $formatted' : formatted;
}

String rangeText(House? house, int? low, int? high) {
  if (house == null || low == null || high == null) return '';
  final lowText = formatMinor(
    low,
    house.currency,
    house.currencyExp,
    locale: localeFor(house),
  );
  final highText = formatMinor(
    high,
    house.currency,
    house.currencyExp,
    locale: localeFor(house),
  );
  return '$lowText–$highText';
}

String quantityText(double? quantity, String? unit, {String locale = 'en'}) {
  if (quantity == null) return '';
  final rounded = quantity == quantity.roundToDouble()
      ? quantity.toInt().toString()
      : quantity
            .toStringAsFixed(2)
            .replaceFirst(RegExp(r'0+$'), '')
            .replaceFirst(RegExp(r'\.$'), '');
  if (unit == null || unit.isEmpty) return rounded;
  final label = unitLabel(Unit.tryParse(unit), locale: locale);
  return '$rounded ${label.isEmpty ? unit : label}';
}

String aisleName(String id, String locale) => aisleLabel(id, locale);
String aisleEmoji(String id) => kAisleEmoji[id] ?? '📦';

String relativeDay(int? ms, {String locale = 'en'}) {
  if (ms == null) return '';
  final date = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  final diff = DateTime(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime(date.year, date.month, date.day)).inDays;
  if (diff <= 0) return locale == 'ar' ? 'اليوم' : 'today';
  if (diff == 1) return locale == 'ar' ? 'أمس' : 'yesterday';
  if (diff == 2) return locale == 'ar' ? 'قبل يومين' : '2 days ago';
  if (diff < 7) return locale == 'ar' ? 'قبل $diff أيام' : '$diff days ago';
  return DateFormat.yMMMd(locale).format(date);
}

String aiStateLabel(
  AppLocalizations l10n,
  String state, {
  required bool isOwner,
}) {
  switch (state) {
    case 'no_key':
      return isOwner ? l10n.aiKeyMissing : l10n.aiKeyMissingMember;
    case 'key_error':
      return l10n.aiKeyProblem;
    case 'paused_budget':
      return l10n.aiPaused;
    case 'ok':
      return l10n.aiIsOn;
    default:
      return l10n.aiStatusUnavailable;
  }
}

String currencySymbol(House? house) {
  if (house == null) return '';
  if (house.language == 'ar') {
    final symbol = arabicCurrencySymbol(house.currency);
    if (symbol != null) return symbol;
  }
  try {
    return NumberFormat.simpleCurrency(
      locale: localeFor(house),
      name: house.currency,
    ).currencySymbol;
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
