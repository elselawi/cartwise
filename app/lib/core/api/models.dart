class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.color,
    required this.locale,
    this.emailVerified = false,
  });

  final String id;
  final String email;
  final String displayName;
  final String color;
  final String locale;
  final bool emailVerified;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    id: json['id'] as String,
    email: json['email'] as String? ?? '',
    displayName: json['displayName'] as String? ?? '',
    color: json['color'] as String? ?? '#2E7D5B',
    locale: json['locale'] as String? ?? 'en',
    emailVerified: json['emailVerified'] as bool? ?? false,
  );
}

class HouseMembership {
  const HouseMembership({
    required this.id,
    required this.name,
    required this.role,
  });
  final String id;
  final String name;
  final String role;

  factory HouseMembership.fromJson(Map<String, dynamic> json) =>
      HouseMembership(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        role: json['role'] as String? ?? 'member',
      );
}

class SessionState {
  const SessionState({this.user, this.houses = const []});
  final AuthUser? user;
  final List<HouseMembership> houses;

  bool get signedIn => user != null;
  static const signedOut = SessionState();
}

class RejectedMutation {
  const RejectedMutation({
    required this.id,
    required this.code,
    required this.message,
  });
  final String id;
  final String code;
  final String message;
}

class SyncResult {
  const SyncResult({
    required this.cursor,
    required this.hasMore,
    required this.applied,
    required this.rejected,
    required this.changes,
  });

  final String cursor;
  final bool hasMore;
  final List<String> applied;
  final List<RejectedMutation> rejected;
  final Map<String, dynamic> changes;
}

class ApiException implements Exception {
  ApiException(this.statusCode, this.code, this.message, [this.details]);

  final int? statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404 || code == 'not_found';
  bool get isOffline =>
      statusCode == null ||
      code == 'network' ||
      code == 'timeout' ||
      code == 'connection_error';

  @override
  String toString() => message;
}

class AiStatus {
  const AiStatus({
    required this.state,
    this.hasKey = false,
    this.last4,
    this.label,
    this.limitRemainingUsd,
    this.spendMonthUsd = 0,
    this.budgetUsd = 3,
    this.pct = 0,
    this.byFeature = const [],
  });

  final String state;
  final bool hasKey;
  final String? last4;
  final String? label;
  final double? limitRemainingUsd;
  final double spendMonthUsd;
  final double budgetUsd;
  final double pct;
  final List<AiFeatureSpend> byFeature;

  factory AiStatus.fromJson(Map<String, dynamic> json) => AiStatus(
    state: json['state'] as String? ?? 'no_key',
    hasKey: json['hasKey'] as bool? ?? false,
    last4: json['last4'] as String?,
    label: json['label'] as String?,
    limitRemainingUsd: (json['limitRemainingUsd'] as num?)?.toDouble(),
    spendMonthUsd: (json['spendMonthUsd'] as num?)?.toDouble() ?? 0,
    budgetUsd: (json['budgetUsd'] as num?)?.toDouble() ?? 3,
    pct: (json['pct'] as num?)?.toDouble() ?? 0,
    byFeature: ((json['byFeature'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => AiFeatureSpend.fromJson(e.cast<String, dynamic>()))
        .toList(),
  );
}

class AiFeatureSpend {
  const AiFeatureSpend({
    required this.feature,
    required this.calls,
    required this.costUsd,
  });
  final String feature;
  final int calls;
  final double costUsd;

  factory AiFeatureSpend.fromJson(Map<String, dynamic> json) => AiFeatureSpend(
    feature: json['feature'] as String? ?? '',
    calls: (json['calls'] as num?)?.toInt() ?? 0,
    costUsd: (json['costUsd'] as num?)?.toDouble() ?? 0,
  );
}

class MealPlan {
  const MealPlan({
    required this.title,
    required this.servings,
    required this.ingredients,
  });
  final String title;
  final double servings;
  final List<MealIngredient> ingredients;
}

class MealIngredient {
  const MealIngredient({
    required this.displayName,
    required this.nameEn,
    this.quantity,
    this.unit,
    required this.aisleId,
    required this.pantryStaple,
  });
  final String displayName;
  final String nameEn;
  final double? quantity;
  final String? unit;
  final String aisleId;
  final bool pantryStaple;
}

class SubstituteOption {
  const SubstituteOption({
    required this.displayName,
    required this.nameEn,
    required this.reason,
    required this.priceRelation,
  });
  final String displayName;
  final String nameEn;
  final String reason;
  final String priceRelation;
}

class CityOption {
  const CityOption({
    required this.geonameId,
    required this.name,
    this.admin1,
    this.lat,
    this.lon,
  });
  final int geonameId;
  final String name;
  final String? admin1;
  final double? lat;
  final double? lon;
}

class CountryOption {
  const CountryOption({
    required this.iso2,
    required this.name,
    this.nameAr,
    required this.currency,
    required this.currencyExp,
    required this.languages,
    required this.timezone,
    required this.flag,
    required this.priceTier,
  });

  final String iso2;
  final String name;
  final String? nameAr;
  final String currency;
  final int currencyExp;
  final List<String> languages;
  final String timezone;
  final String flag;
  final String priceTier;

  String displayName(String locale) =>
      locale.startsWith('ar') && nameAr != null && nameAr!.isNotEmpty
      ? nameAr!
      : name;

  factory CountryOption.fromJson(Map<String, dynamic> json) => CountryOption(
    iso2: json['iso2'] as String,
    name: json['name'] as String,
    nameAr: json['nameAr'] as String?,
    currency: json['currency'] as String,
    currencyExp: (json['currencyExp'] as num?)?.toInt() ?? 2,
    languages: ((json['languages'] as List?) ?? const ['en']).cast<String>(),
    timezone: json['timezone'] as String? ?? 'UTC',
    flag: json['flag'] as String? ?? '',
    priceTier: json['priceTier'] as String? ?? 'B',
  );
}

class SyncStatus {
  const SyncStatus({
    this.online = true,
    this.syncing = false,
    this.pending = 0,
    this.lastSyncedAt,
    this.error,
  });

  final bool online;
  final bool syncing;
  final int pending;
  final DateTime? lastSyncedAt;
  final String? error;

  SyncStatus copyWith({
    bool? online,
    bool? syncing,
    int? pending,
    DateTime? lastSyncedAt,
    String? error,
    bool clearError = false,
  }) => SyncStatus(
    online: online ?? this.online,
    syncing: syncing ?? this.syncing,
    pending: pending ?? this.pending,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    error: clearError ? null : (error ?? this.error),
  );
}
