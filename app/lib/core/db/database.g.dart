// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $HousesTable extends Houses with TableInfo<$HousesTable, House> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HousesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityGeonameIdMeta = const VerificationMeta(
    'cityGeonameId',
  );
  @override
  late final GeneratedColumn<int> cityGeonameId = GeneratedColumn<int>(
    'city_geoname_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityNameMeta = const VerificationMeta(
    'cityName',
  );
  @override
  late final GeneratedColumn<String> cityName = GeneratedColumn<String>(
    'city_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyExpMeta = const VerificationMeta(
    'currencyExp',
  );
  @override
  late final GeneratedColumn<int> currencyExp = GeneratedColumn<int>(
    'currency_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileJsonMeta = const VerificationMeta(
    'profileJson',
  );
  @override
  late final GeneratedColumn<String> profileJson = GeneratedColumn<String>(
    'profile_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _dietJsonMeta = const VerificationMeta(
    'dietJson',
  );
  @override
  late final GeneratedColumn<String> dietJson = GeneratedColumn<String>(
    'diet_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _settingsJsonMeta = const VerificationMeta(
    'settingsJson',
  );
  @override
  late final GeneratedColumn<String> settingsJson = GeneratedColumn<String>(
    'settings_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _aiBudgetUsdMicrosMeta = const VerificationMeta(
    'aiBudgetUsdMicros',
  );
  @override
  late final GeneratedColumn<int> aiBudgetUsdMicros = GeneratedColumn<int>(
    'ai_budget_usd_micros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3000000),
  );
  static const VerificationMeta _aiStateMeta = const VerificationMeta(
    'aiState',
  );
  @override
  late final GeneratedColumn<String> aiState = GeneratedColumn<String>(
    'ai_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('no_key'),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    ownerId,
    countryCode,
    cityGeonameId,
    cityName,
    currency,
    currencyExp,
    language,
    timezone,
    profileJson,
    dietJson,
    settingsJson,
    aiBudgetUsdMicros,
    aiState,
    seq,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'houses';
  @override
  VerificationContext validateIntegrity(
    Insertable<House> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('city_geoname_id')) {
      context.handle(
        _cityGeonameIdMeta,
        cityGeonameId.isAcceptableOrUnknown(
          data['city_geoname_id']!,
          _cityGeonameIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cityGeonameIdMeta);
    }
    if (data.containsKey('city_name')) {
      context.handle(
        _cityNameMeta,
        cityName.isAcceptableOrUnknown(data['city_name']!, _cityNameMeta),
      );
    } else if (isInserting) {
      context.missing(_cityNameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('currency_exp')) {
      context.handle(
        _currencyExpMeta,
        currencyExp.isAcceptableOrUnknown(
          data['currency_exp']!,
          _currencyExpMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyExpMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('profile_json')) {
      context.handle(
        _profileJsonMeta,
        profileJson.isAcceptableOrUnknown(
          data['profile_json']!,
          _profileJsonMeta,
        ),
      );
    }
    if (data.containsKey('diet_json')) {
      context.handle(
        _dietJsonMeta,
        dietJson.isAcceptableOrUnknown(data['diet_json']!, _dietJsonMeta),
      );
    }
    if (data.containsKey('settings_json')) {
      context.handle(
        _settingsJsonMeta,
        settingsJson.isAcceptableOrUnknown(
          data['settings_json']!,
          _settingsJsonMeta,
        ),
      );
    }
    if (data.containsKey('ai_budget_usd_micros')) {
      context.handle(
        _aiBudgetUsdMicrosMeta,
        aiBudgetUsdMicros.isAcceptableOrUnknown(
          data['ai_budget_usd_micros']!,
          _aiBudgetUsdMicrosMeta,
        ),
      );
    }
    if (data.containsKey('ai_state')) {
      context.handle(
        _aiStateMeta,
        aiState.isAcceptableOrUnknown(data['ai_state']!, _aiStateMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  House map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return House(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      cityGeonameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}city_geoname_id'],
      )!,
      cityName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city_name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      currencyExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}currency_exp'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      profileJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_json'],
      )!,
      dietJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}diet_json'],
      )!,
      settingsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}settings_json'],
      )!,
      aiBudgetUsdMicros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ai_budget_usd_micros'],
      )!,
      aiState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_state'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $HousesTable createAlias(String alias) {
    return $HousesTable(attachedDatabase, alias);
  }
}

class House extends DataClass implements Insertable<House> {
  final String id;
  final String name;
  final String ownerId;
  final String countryCode;
  final int cityGeonameId;
  final String cityName;
  final String currency;
  final int currencyExp;
  final String language;
  final String timezone;
  final String profileJson;
  final String dietJson;
  final String settingsJson;
  final int aiBudgetUsdMicros;
  final String aiState;
  final int seq;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const House({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.countryCode,
    required this.cityGeonameId,
    required this.cityName,
    required this.currency,
    required this.currencyExp,
    required this.language,
    required this.timezone,
    required this.profileJson,
    required this.dietJson,
    required this.settingsJson,
    required this.aiBudgetUsdMicros,
    required this.aiState,
    required this.seq,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['owner_id'] = Variable<String>(ownerId);
    map['country_code'] = Variable<String>(countryCode);
    map['city_geoname_id'] = Variable<int>(cityGeonameId);
    map['city_name'] = Variable<String>(cityName);
    map['currency'] = Variable<String>(currency);
    map['currency_exp'] = Variable<int>(currencyExp);
    map['language'] = Variable<String>(language);
    map['timezone'] = Variable<String>(timezone);
    map['profile_json'] = Variable<String>(profileJson);
    map['diet_json'] = Variable<String>(dietJson);
    map['settings_json'] = Variable<String>(settingsJson);
    map['ai_budget_usd_micros'] = Variable<int>(aiBudgetUsdMicros);
    map['ai_state'] = Variable<String>(aiState);
    map['seq'] = Variable<int>(seq);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  HousesCompanion toCompanion(bool nullToAbsent) {
    return HousesCompanion(
      id: Value(id),
      name: Value(name),
      ownerId: Value(ownerId),
      countryCode: Value(countryCode),
      cityGeonameId: Value(cityGeonameId),
      cityName: Value(cityName),
      currency: Value(currency),
      currencyExp: Value(currencyExp),
      language: Value(language),
      timezone: Value(timezone),
      profileJson: Value(profileJson),
      dietJson: Value(dietJson),
      settingsJson: Value(settingsJson),
      aiBudgetUsdMicros: Value(aiBudgetUsdMicros),
      aiState: Value(aiState),
      seq: Value(seq),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory House.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return House(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      cityGeonameId: serializer.fromJson<int>(json['cityGeonameId']),
      cityName: serializer.fromJson<String>(json['cityName']),
      currency: serializer.fromJson<String>(json['currency']),
      currencyExp: serializer.fromJson<int>(json['currencyExp']),
      language: serializer.fromJson<String>(json['language']),
      timezone: serializer.fromJson<String>(json['timezone']),
      profileJson: serializer.fromJson<String>(json['profileJson']),
      dietJson: serializer.fromJson<String>(json['dietJson']),
      settingsJson: serializer.fromJson<String>(json['settingsJson']),
      aiBudgetUsdMicros: serializer.fromJson<int>(json['aiBudgetUsdMicros']),
      aiState: serializer.fromJson<String>(json['aiState']),
      seq: serializer.fromJson<int>(json['seq']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'ownerId': serializer.toJson<String>(ownerId),
      'countryCode': serializer.toJson<String>(countryCode),
      'cityGeonameId': serializer.toJson<int>(cityGeonameId),
      'cityName': serializer.toJson<String>(cityName),
      'currency': serializer.toJson<String>(currency),
      'currencyExp': serializer.toJson<int>(currencyExp),
      'language': serializer.toJson<String>(language),
      'timezone': serializer.toJson<String>(timezone),
      'profileJson': serializer.toJson<String>(profileJson),
      'dietJson': serializer.toJson<String>(dietJson),
      'settingsJson': serializer.toJson<String>(settingsJson),
      'aiBudgetUsdMicros': serializer.toJson<int>(aiBudgetUsdMicros),
      'aiState': serializer.toJson<String>(aiState),
      'seq': serializer.toJson<int>(seq),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  House copyWith({
    String? id,
    String? name,
    String? ownerId,
    String? countryCode,
    int? cityGeonameId,
    String? cityName,
    String? currency,
    int? currencyExp,
    String? language,
    String? timezone,
    String? profileJson,
    String? dietJson,
    String? settingsJson,
    int? aiBudgetUsdMicros,
    String? aiState,
    int? seq,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => House(
    id: id ?? this.id,
    name: name ?? this.name,
    ownerId: ownerId ?? this.ownerId,
    countryCode: countryCode ?? this.countryCode,
    cityGeonameId: cityGeonameId ?? this.cityGeonameId,
    cityName: cityName ?? this.cityName,
    currency: currency ?? this.currency,
    currencyExp: currencyExp ?? this.currencyExp,
    language: language ?? this.language,
    timezone: timezone ?? this.timezone,
    profileJson: profileJson ?? this.profileJson,
    dietJson: dietJson ?? this.dietJson,
    settingsJson: settingsJson ?? this.settingsJson,
    aiBudgetUsdMicros: aiBudgetUsdMicros ?? this.aiBudgetUsdMicros,
    aiState: aiState ?? this.aiState,
    seq: seq ?? this.seq,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  House copyWithCompanion(HousesCompanion data) {
    return House(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      cityGeonameId: data.cityGeonameId.present
          ? data.cityGeonameId.value
          : this.cityGeonameId,
      cityName: data.cityName.present ? data.cityName.value : this.cityName,
      currency: data.currency.present ? data.currency.value : this.currency,
      currencyExp: data.currencyExp.present
          ? data.currencyExp.value
          : this.currencyExp,
      language: data.language.present ? data.language.value : this.language,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      profileJson: data.profileJson.present
          ? data.profileJson.value
          : this.profileJson,
      dietJson: data.dietJson.present ? data.dietJson.value : this.dietJson,
      settingsJson: data.settingsJson.present
          ? data.settingsJson.value
          : this.settingsJson,
      aiBudgetUsdMicros: data.aiBudgetUsdMicros.present
          ? data.aiBudgetUsdMicros.value
          : this.aiBudgetUsdMicros,
      aiState: data.aiState.present ? data.aiState.value : this.aiState,
      seq: data.seq.present ? data.seq.value : this.seq,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('House(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ownerId: $ownerId, ')
          ..write('countryCode: $countryCode, ')
          ..write('cityGeonameId: $cityGeonameId, ')
          ..write('cityName: $cityName, ')
          ..write('currency: $currency, ')
          ..write('currencyExp: $currencyExp, ')
          ..write('language: $language, ')
          ..write('timezone: $timezone, ')
          ..write('profileJson: $profileJson, ')
          ..write('dietJson: $dietJson, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('aiBudgetUsdMicros: $aiBudgetUsdMicros, ')
          ..write('aiState: $aiState, ')
          ..write('seq: $seq, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    ownerId,
    countryCode,
    cityGeonameId,
    cityName,
    currency,
    currencyExp,
    language,
    timezone,
    profileJson,
    dietJson,
    settingsJson,
    aiBudgetUsdMicros,
    aiState,
    seq,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is House &&
          other.id == this.id &&
          other.name == this.name &&
          other.ownerId == this.ownerId &&
          other.countryCode == this.countryCode &&
          other.cityGeonameId == this.cityGeonameId &&
          other.cityName == this.cityName &&
          other.currency == this.currency &&
          other.currencyExp == this.currencyExp &&
          other.language == this.language &&
          other.timezone == this.timezone &&
          other.profileJson == this.profileJson &&
          other.dietJson == this.dietJson &&
          other.settingsJson == this.settingsJson &&
          other.aiBudgetUsdMicros == this.aiBudgetUsdMicros &&
          other.aiState == this.aiState &&
          other.seq == this.seq &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class HousesCompanion extends UpdateCompanion<House> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> ownerId;
  final Value<String> countryCode;
  final Value<int> cityGeonameId;
  final Value<String> cityName;
  final Value<String> currency;
  final Value<int> currencyExp;
  final Value<String> language;
  final Value<String> timezone;
  final Value<String> profileJson;
  final Value<String> dietJson;
  final Value<String> settingsJson;
  final Value<int> aiBudgetUsdMicros;
  final Value<String> aiState;
  final Value<int> seq;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const HousesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.cityGeonameId = const Value.absent(),
    this.cityName = const Value.absent(),
    this.currency = const Value.absent(),
    this.currencyExp = const Value.absent(),
    this.language = const Value.absent(),
    this.timezone = const Value.absent(),
    this.profileJson = const Value.absent(),
    this.dietJson = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.aiBudgetUsdMicros = const Value.absent(),
    this.aiState = const Value.absent(),
    this.seq = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HousesCompanion.insert({
    required String id,
    required String name,
    required String ownerId,
    required String countryCode,
    required int cityGeonameId,
    required String cityName,
    required String currency,
    required int currencyExp,
    required String language,
    required String timezone,
    this.profileJson = const Value.absent(),
    this.dietJson = const Value.absent(),
    this.settingsJson = const Value.absent(),
    this.aiBudgetUsdMicros = const Value.absent(),
    this.aiState = const Value.absent(),
    this.seq = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       ownerId = Value(ownerId),
       countryCode = Value(countryCode),
       cityGeonameId = Value(cityGeonameId),
       cityName = Value(cityName),
       currency = Value(currency),
       currencyExp = Value(currencyExp),
       language = Value(language),
       timezone = Value(timezone),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<House> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? ownerId,
    Expression<String>? countryCode,
    Expression<int>? cityGeonameId,
    Expression<String>? cityName,
    Expression<String>? currency,
    Expression<int>? currencyExp,
    Expression<String>? language,
    Expression<String>? timezone,
    Expression<String>? profileJson,
    Expression<String>? dietJson,
    Expression<String>? settingsJson,
    Expression<int>? aiBudgetUsdMicros,
    Expression<String>? aiState,
    Expression<int>? seq,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (ownerId != null) 'owner_id': ownerId,
      if (countryCode != null) 'country_code': countryCode,
      if (cityGeonameId != null) 'city_geoname_id': cityGeonameId,
      if (cityName != null) 'city_name': cityName,
      if (currency != null) 'currency': currency,
      if (currencyExp != null) 'currency_exp': currencyExp,
      if (language != null) 'language': language,
      if (timezone != null) 'timezone': timezone,
      if (profileJson != null) 'profile_json': profileJson,
      if (dietJson != null) 'diet_json': dietJson,
      if (settingsJson != null) 'settings_json': settingsJson,
      if (aiBudgetUsdMicros != null) 'ai_budget_usd_micros': aiBudgetUsdMicros,
      if (aiState != null) 'ai_state': aiState,
      if (seq != null) 'seq': seq,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HousesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? ownerId,
    Value<String>? countryCode,
    Value<int>? cityGeonameId,
    Value<String>? cityName,
    Value<String>? currency,
    Value<int>? currencyExp,
    Value<String>? language,
    Value<String>? timezone,
    Value<String>? profileJson,
    Value<String>? dietJson,
    Value<String>? settingsJson,
    Value<int>? aiBudgetUsdMicros,
    Value<String>? aiState,
    Value<int>? seq,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return HousesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerId: ownerId ?? this.ownerId,
      countryCode: countryCode ?? this.countryCode,
      cityGeonameId: cityGeonameId ?? this.cityGeonameId,
      cityName: cityName ?? this.cityName,
      currency: currency ?? this.currency,
      currencyExp: currencyExp ?? this.currencyExp,
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      profileJson: profileJson ?? this.profileJson,
      dietJson: dietJson ?? this.dietJson,
      settingsJson: settingsJson ?? this.settingsJson,
      aiBudgetUsdMicros: aiBudgetUsdMicros ?? this.aiBudgetUsdMicros,
      aiState: aiState ?? this.aiState,
      seq: seq ?? this.seq,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (cityGeonameId.present) {
      map['city_geoname_id'] = Variable<int>(cityGeonameId.value);
    }
    if (cityName.present) {
      map['city_name'] = Variable<String>(cityName.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (currencyExp.present) {
      map['currency_exp'] = Variable<int>(currencyExp.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (profileJson.present) {
      map['profile_json'] = Variable<String>(profileJson.value);
    }
    if (dietJson.present) {
      map['diet_json'] = Variable<String>(dietJson.value);
    }
    if (settingsJson.present) {
      map['settings_json'] = Variable<String>(settingsJson.value);
    }
    if (aiBudgetUsdMicros.present) {
      map['ai_budget_usd_micros'] = Variable<int>(aiBudgetUsdMicros.value);
    }
    if (aiState.present) {
      map['ai_state'] = Variable<String>(aiState.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HousesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ownerId: $ownerId, ')
          ..write('countryCode: $countryCode, ')
          ..write('cityGeonameId: $cityGeonameId, ')
          ..write('cityName: $cityName, ')
          ..write('currency: $currency, ')
          ..write('currencyExp: $currencyExp, ')
          ..write('language: $language, ')
          ..write('timezone: $timezone, ')
          ..write('profileJson: $profileJson, ')
          ..write('dietJson: $dietJson, ')
          ..write('settingsJson: $settingsJson, ')
          ..write('aiBudgetUsdMicros: $aiBudgetUsdMicros, ')
          ..write('aiState: $aiState, ')
          ..write('seq: $seq, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _joinedAtMeta = const VerificationMeta(
    'joinedAt',
  );
  @override
  late final GeneratedColumn<int> joinedAt = GeneratedColumn<int>(
    'joined_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _removedAtMeta = const VerificationMeta(
    'removedAt',
  );
  @override
  late final GeneratedColumn<int> removedAt = GeneratedColumn<int>(
    'removed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    houseId,
    userId,
    role,
    joinedAt,
    displayName,
    color,
    removedAt,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('joined_at')) {
      context.handle(
        _joinedAtMeta,
        joinedAt.isAcceptableOrUnknown(data['joined_at']!, _joinedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_joinedAtMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('removed_at')) {
      context.handle(
        _removedAtMeta,
        removedAt.isAcceptableOrUnknown(data['removed_at']!, _removedAtMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {houseId, userId};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      joinedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}joined_at'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      removedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}removed_at'],
      ),
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }
}

class Member extends DataClass implements Insertable<Member> {
  final String houseId;
  final String userId;
  final String role;
  final int joinedAt;
  final String displayName;
  final String color;
  final int? removedAt;
  final int seq;
  const Member({
    required this.houseId,
    required this.userId,
    required this.role,
    required this.joinedAt,
    required this.displayName,
    required this.color,
    this.removedAt,
    required this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['house_id'] = Variable<String>(houseId);
    map['user_id'] = Variable<String>(userId);
    map['role'] = Variable<String>(role);
    map['joined_at'] = Variable<int>(joinedAt);
    map['display_name'] = Variable<String>(displayName);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || removedAt != null) {
      map['removed_at'] = Variable<int>(removedAt);
    }
    map['seq'] = Variable<int>(seq);
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      houseId: Value(houseId),
      userId: Value(userId),
      role: Value(role),
      joinedAt: Value(joinedAt),
      displayName: Value(displayName),
      color: Value(color),
      removedAt: removedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(removedAt),
      seq: Value(seq),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      houseId: serializer.fromJson<String>(json['houseId']),
      userId: serializer.fromJson<String>(json['userId']),
      role: serializer.fromJson<String>(json['role']),
      joinedAt: serializer.fromJson<int>(json['joinedAt']),
      displayName: serializer.fromJson<String>(json['displayName']),
      color: serializer.fromJson<String>(json['color']),
      removedAt: serializer.fromJson<int?>(json['removedAt']),
      seq: serializer.fromJson<int>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'houseId': serializer.toJson<String>(houseId),
      'userId': serializer.toJson<String>(userId),
      'role': serializer.toJson<String>(role),
      'joinedAt': serializer.toJson<int>(joinedAt),
      'displayName': serializer.toJson<String>(displayName),
      'color': serializer.toJson<String>(color),
      'removedAt': serializer.toJson<int?>(removedAt),
      'seq': serializer.toJson<int>(seq),
    };
  }

  Member copyWith({
    String? houseId,
    String? userId,
    String? role,
    int? joinedAt,
    String? displayName,
    String? color,
    Value<int?> removedAt = const Value.absent(),
    int? seq,
  }) => Member(
    houseId: houseId ?? this.houseId,
    userId: userId ?? this.userId,
    role: role ?? this.role,
    joinedAt: joinedAt ?? this.joinedAt,
    displayName: displayName ?? this.displayName,
    color: color ?? this.color,
    removedAt: removedAt.present ? removedAt.value : this.removedAt,
    seq: seq ?? this.seq,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      userId: data.userId.present ? data.userId.value : this.userId,
      role: data.role.present ? data.role.value : this.role,
      joinedAt: data.joinedAt.present ? data.joinedAt.value : this.joinedAt,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      color: data.color.present ? data.color.value : this.color,
      removedAt: data.removedAt.present ? data.removedAt.value : this.removedAt,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('houseId: $houseId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('displayName: $displayName, ')
          ..write('color: $color, ')
          ..write('removedAt: $removedAt, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    houseId,
    userId,
    role,
    joinedAt,
    displayName,
    color,
    removedAt,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.houseId == this.houseId &&
          other.userId == this.userId &&
          other.role == this.role &&
          other.joinedAt == this.joinedAt &&
          other.displayName == this.displayName &&
          other.color == this.color &&
          other.removedAt == this.removedAt &&
          other.seq == this.seq);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<String> houseId;
  final Value<String> userId;
  final Value<String> role;
  final Value<int> joinedAt;
  final Value<String> displayName;
  final Value<String> color;
  final Value<int?> removedAt;
  final Value<int> seq;
  final Value<int> rowid;
  const MembersCompanion({
    this.houseId = const Value.absent(),
    this.userId = const Value.absent(),
    this.role = const Value.absent(),
    this.joinedAt = const Value.absent(),
    this.displayName = const Value.absent(),
    this.color = const Value.absent(),
    this.removedAt = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String houseId,
    required String userId,
    required String role,
    required int joinedAt,
    required String displayName,
    required String color,
    this.removedAt = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : houseId = Value(houseId),
       userId = Value(userId),
       role = Value(role),
       joinedAt = Value(joinedAt),
       displayName = Value(displayName),
       color = Value(color);
  static Insertable<Member> custom({
    Expression<String>? houseId,
    Expression<String>? userId,
    Expression<String>? role,
    Expression<int>? joinedAt,
    Expression<String>? displayName,
    Expression<String>? color,
    Expression<int>? removedAt,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (houseId != null) 'house_id': houseId,
      if (userId != null) 'user_id': userId,
      if (role != null) 'role': role,
      if (joinedAt != null) 'joined_at': joinedAt,
      if (displayName != null) 'display_name': displayName,
      if (color != null) 'color': color,
      if (removedAt != null) 'removed_at': removedAt,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<String>? houseId,
    Value<String>? userId,
    Value<String>? role,
    Value<int>? joinedAt,
    Value<String>? displayName,
    Value<String>? color,
    Value<int?>? removedAt,
    Value<int>? seq,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      houseId: houseId ?? this.houseId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      joinedAt: joinedAt ?? this.joinedAt,
      displayName: displayName ?? this.displayName,
      color: color ?? this.color,
      removedAt: removedAt ?? this.removedAt,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (joinedAt.present) {
      map['joined_at'] = Variable<int>(joinedAt.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (removedAt.present) {
      map['removed_at'] = Variable<int>(removedAt.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('houseId: $houseId, ')
          ..write('userId: $userId, ')
          ..write('role: $role, ')
          ..write('joinedAt: $joinedAt, ')
          ..write('displayName: $displayName, ')
          ..write('color: $color, ')
          ..write('removedAt: $removedAt, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ListsTable extends Lists with TableInfo<$ListsTable, ListEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emojiMeta = const VerificationMeta('emoji');
  @override
  late final GeneratedColumn<String> emoji = GeneratedColumn<String>(
    'emoji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('🛒'),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    houseId,
    name,
    emoji,
    sort,
    seq,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lists';
  @override
  VerificationContext validateIntegrity(
    Insertable<ListEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('emoji')) {
      context.handle(
        _emojiMeta,
        emoji.isAcceptableOrUnknown(data['emoji']!, _emojiMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ListEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ListEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      emoji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emoji'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ListsTable createAlias(String alias) {
    return $ListsTable(attachedDatabase, alias);
  }
}

class ListEntry extends DataClass implements Insertable<ListEntry> {
  final String id;
  final String houseId;
  final String name;
  final String emoji;
  final int sort;
  final int seq;
  final int updatedAt;
  final int? deletedAt;
  const ListEntry({
    required this.id,
    required this.houseId,
    required this.name,
    required this.emoji,
    required this.sort,
    required this.seq,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['house_id'] = Variable<String>(houseId);
    map['name'] = Variable<String>(name);
    map['emoji'] = Variable<String>(emoji);
    map['sort'] = Variable<int>(sort);
    map['seq'] = Variable<int>(seq);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  ListsCompanion toCompanion(bool nullToAbsent) {
    return ListsCompanion(
      id: Value(id),
      houseId: Value(houseId),
      name: Value(name),
      emoji: Value(emoji),
      sort: Value(sort),
      seq: Value(seq),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory ListEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ListEntry(
      id: serializer.fromJson<String>(json['id']),
      houseId: serializer.fromJson<String>(json['houseId']),
      name: serializer.fromJson<String>(json['name']),
      emoji: serializer.fromJson<String>(json['emoji']),
      sort: serializer.fromJson<int>(json['sort']),
      seq: serializer.fromJson<int>(json['seq']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'houseId': serializer.toJson<String>(houseId),
      'name': serializer.toJson<String>(name),
      'emoji': serializer.toJson<String>(emoji),
      'sort': serializer.toJson<int>(sort),
      'seq': serializer.toJson<int>(seq),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  ListEntry copyWith({
    String? id,
    String? houseId,
    String? name,
    String? emoji,
    int? sort,
    int? seq,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => ListEntry(
    id: id ?? this.id,
    houseId: houseId ?? this.houseId,
    name: name ?? this.name,
    emoji: emoji ?? this.emoji,
    sort: sort ?? this.sort,
    seq: seq ?? this.seq,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  ListEntry copyWithCompanion(ListsCompanion data) {
    return ListEntry(
      id: data.id.present ? data.id.value : this.id,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      name: data.name.present ? data.name.value : this.name,
      emoji: data.emoji.present ? data.emoji.value : this.emoji,
      sort: data.sort.present ? data.sort.value : this.sort,
      seq: data.seq.present ? data.seq.value : this.seq,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ListEntry(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('sort: $sort, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, houseId, name, emoji, sort, seq, updatedAt, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ListEntry &&
          other.id == this.id &&
          other.houseId == this.houseId &&
          other.name == this.name &&
          other.emoji == this.emoji &&
          other.sort == this.sort &&
          other.seq == this.seq &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ListsCompanion extends UpdateCompanion<ListEntry> {
  final Value<String> id;
  final Value<String> houseId;
  final Value<String> name;
  final Value<String> emoji;
  final Value<int> sort;
  final Value<int> seq;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const ListsCompanion({
    this.id = const Value.absent(),
    this.houseId = const Value.absent(),
    this.name = const Value.absent(),
    this.emoji = const Value.absent(),
    this.sort = const Value.absent(),
    this.seq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ListsCompanion.insert({
    required String id,
    required String houseId,
    required String name,
    this.emoji = const Value.absent(),
    this.sort = const Value.absent(),
    this.seq = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       houseId = Value(houseId),
       name = Value(name),
       updatedAt = Value(updatedAt);
  static Insertable<ListEntry> custom({
    Expression<String>? id,
    Expression<String>? houseId,
    Expression<String>? name,
    Expression<String>? emoji,
    Expression<int>? sort,
    Expression<int>? seq,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (houseId != null) 'house_id': houseId,
      if (name != null) 'name': name,
      if (emoji != null) 'emoji': emoji,
      if (sort != null) 'sort': sort,
      if (seq != null) 'seq': seq,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ListsCompanion copyWith({
    Value<String>? id,
    Value<String>? houseId,
    Value<String>? name,
    Value<String>? emoji,
    Value<int>? sort,
    Value<int>? seq,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ListsCompanion(
      id: id ?? this.id,
      houseId: houseId ?? this.houseId,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      sort: sort ?? this.sort,
      seq: seq ?? this.seq,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (emoji.present) {
      map['emoji'] = Variable<String>(emoji.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListsCompanion(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('name: $name, ')
          ..write('emoji: $emoji, ')
          ..write('sort: $sort, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoresTable extends Stores with TableInfo<$StoresTable, Store> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionOrderJsonMeta = const VerificationMeta(
    'sectionOrderJson',
  );
  @override
  late final GeneratedColumn<String> sectionOrderJson = GeneratedColumn<String>(
    'section_order_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripsLearnedMeta = const VerificationMeta(
    'tripsLearned',
  );
  @override
  late final GeneratedColumn<int> tripsLearned = GeneratedColumn<int>(
    'trips_learned',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<int> lastUsedAt = GeneratedColumn<int>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    houseId,
    name,
    sectionOrderJson,
    tripsLearned,
    lastUsedAt,
    seq,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stores';
  @override
  VerificationContext validateIntegrity(
    Insertable<Store> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('section_order_json')) {
      context.handle(
        _sectionOrderJsonMeta,
        sectionOrderJson.isAcceptableOrUnknown(
          data['section_order_json']!,
          _sectionOrderJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sectionOrderJsonMeta);
    }
    if (data.containsKey('trips_learned')) {
      context.handle(
        _tripsLearnedMeta,
        tripsLearned.isAcceptableOrUnknown(
          data['trips_learned']!,
          _tripsLearnedMeta,
        ),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Store map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Store(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sectionOrderJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section_order_json'],
      )!,
      tripsLearned: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trips_learned'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_used_at'],
      ),
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $StoresTable createAlias(String alias) {
    return $StoresTable(attachedDatabase, alias);
  }
}

class Store extends DataClass implements Insertable<Store> {
  final String id;
  final String houseId;
  final String name;
  final String sectionOrderJson;
  final int tripsLearned;
  final int? lastUsedAt;
  final int seq;
  final int updatedAt;
  final int? deletedAt;
  const Store({
    required this.id,
    required this.houseId,
    required this.name,
    required this.sectionOrderJson,
    required this.tripsLearned,
    this.lastUsedAt,
    required this.seq,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['house_id'] = Variable<String>(houseId);
    map['name'] = Variable<String>(name);
    map['section_order_json'] = Variable<String>(sectionOrderJson);
    map['trips_learned'] = Variable<int>(tripsLearned);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<int>(lastUsedAt);
    }
    map['seq'] = Variable<int>(seq);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  StoresCompanion toCompanion(bool nullToAbsent) {
    return StoresCompanion(
      id: Value(id),
      houseId: Value(houseId),
      name: Value(name),
      sectionOrderJson: Value(sectionOrderJson),
      tripsLearned: Value(tripsLearned),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
      seq: Value(seq),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Store.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Store(
      id: serializer.fromJson<String>(json['id']),
      houseId: serializer.fromJson<String>(json['houseId']),
      name: serializer.fromJson<String>(json['name']),
      sectionOrderJson: serializer.fromJson<String>(json['sectionOrderJson']),
      tripsLearned: serializer.fromJson<int>(json['tripsLearned']),
      lastUsedAt: serializer.fromJson<int?>(json['lastUsedAt']),
      seq: serializer.fromJson<int>(json['seq']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'houseId': serializer.toJson<String>(houseId),
      'name': serializer.toJson<String>(name),
      'sectionOrderJson': serializer.toJson<String>(sectionOrderJson),
      'tripsLearned': serializer.toJson<int>(tripsLearned),
      'lastUsedAt': serializer.toJson<int?>(lastUsedAt),
      'seq': serializer.toJson<int>(seq),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Store copyWith({
    String? id,
    String? houseId,
    String? name,
    String? sectionOrderJson,
    int? tripsLearned,
    Value<int?> lastUsedAt = const Value.absent(),
    int? seq,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => Store(
    id: id ?? this.id,
    houseId: houseId ?? this.houseId,
    name: name ?? this.name,
    sectionOrderJson: sectionOrderJson ?? this.sectionOrderJson,
    tripsLearned: tripsLearned ?? this.tripsLearned,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
    seq: seq ?? this.seq,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Store copyWithCompanion(StoresCompanion data) {
    return Store(
      id: data.id.present ? data.id.value : this.id,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      name: data.name.present ? data.name.value : this.name,
      sectionOrderJson: data.sectionOrderJson.present
          ? data.sectionOrderJson.value
          : this.sectionOrderJson,
      tripsLearned: data.tripsLearned.present
          ? data.tripsLearned.value
          : this.tripsLearned,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
      seq: data.seq.present ? data.seq.value : this.seq,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Store(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('name: $name, ')
          ..write('sectionOrderJson: $sectionOrderJson, ')
          ..write('tripsLearned: $tripsLearned, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    houseId,
    name,
    sectionOrderJson,
    tripsLearned,
    lastUsedAt,
    seq,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Store &&
          other.id == this.id &&
          other.houseId == this.houseId &&
          other.name == this.name &&
          other.sectionOrderJson == this.sectionOrderJson &&
          other.tripsLearned == this.tripsLearned &&
          other.lastUsedAt == this.lastUsedAt &&
          other.seq == this.seq &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class StoresCompanion extends UpdateCompanion<Store> {
  final Value<String> id;
  final Value<String> houseId;
  final Value<String> name;
  final Value<String> sectionOrderJson;
  final Value<int> tripsLearned;
  final Value<int?> lastUsedAt;
  final Value<int> seq;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const StoresCompanion({
    this.id = const Value.absent(),
    this.houseId = const Value.absent(),
    this.name = const Value.absent(),
    this.sectionOrderJson = const Value.absent(),
    this.tripsLearned = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.seq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoresCompanion.insert({
    required String id,
    required String houseId,
    required String name,
    required String sectionOrderJson,
    this.tripsLearned = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
    this.seq = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       houseId = Value(houseId),
       name = Value(name),
       sectionOrderJson = Value(sectionOrderJson),
       updatedAt = Value(updatedAt);
  static Insertable<Store> custom({
    Expression<String>? id,
    Expression<String>? houseId,
    Expression<String>? name,
    Expression<String>? sectionOrderJson,
    Expression<int>? tripsLearned,
    Expression<int>? lastUsedAt,
    Expression<int>? seq,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (houseId != null) 'house_id': houseId,
      if (name != null) 'name': name,
      if (sectionOrderJson != null) 'section_order_json': sectionOrderJson,
      if (tripsLearned != null) 'trips_learned': tripsLearned,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
      if (seq != null) 'seq': seq,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoresCompanion copyWith({
    Value<String>? id,
    Value<String>? houseId,
    Value<String>? name,
    Value<String>? sectionOrderJson,
    Value<int>? tripsLearned,
    Value<int?>? lastUsedAt,
    Value<int>? seq,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return StoresCompanion(
      id: id ?? this.id,
      houseId: houseId ?? this.houseId,
      name: name ?? this.name,
      sectionOrderJson: sectionOrderJson ?? this.sectionOrderJson,
      tripsLearned: tripsLearned ?? this.tripsLearned,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      seq: seq ?? this.seq,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sectionOrderJson.present) {
      map['section_order_json'] = Variable<String>(sectionOrderJson.value);
    }
    if (tripsLearned.present) {
      map['trips_learned'] = Variable<int>(tripsLearned.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<int>(lastUsedAt.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoresCompanion(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('name: $name, ')
          ..write('sectionOrderJson: $sectionOrderJson, ')
          ..write('tripsLearned: $tripsLearned, ')
          ..write('lastUsedAt: $lastUsedAt, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSourceMeta = const VerificationMeta(
    'nameSource',
  );
  @override
  late final GeneratedColumn<String> nameSource = GeneratedColumn<String>(
    'name_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('raw'),
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canonicalKeyMeta = const VerificationMeta(
    'canonicalKey',
  );
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
    'canonical_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aisleIdMeta = const VerificationMeta(
    'aisleId',
  );
  @override
  late final GeneratedColumn<String> aisleId = GeneratedColumn<String>(
    'aisle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _aisleSourceMeta = const VerificationMeta(
    'aisleSource',
  );
  @override
  late final GeneratedColumn<String> aisleSource = GeneratedColumn<String>(
    'aisle_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  static const VerificationMeta _aisleConfMeta = const VerificationMeta(
    'aisleConf',
  );
  @override
  late final GeneratedColumn<double> aisleConf = GeneratedColumn<double>(
    'aisle_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importanceMeta = const VerificationMeta(
    'importance',
  );
  @override
  late final GeneratedColumn<double> importance = GeneratedColumn<double>(
    'importance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importanceLevelMeta = const VerificationMeta(
    'importanceLevel',
  );
  @override
  late final GeneratedColumn<String> importanceLevel = GeneratedColumn<String>(
    'importance_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _importanceSourceMeta = const VerificationMeta(
    'importanceSource',
  );
  @override
  late final GeneratedColumn<String> importanceSource = GeneratedColumn<String>(
    'importance_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceTypMinorMeta = const VerificationMeta(
    'priceTypMinor',
  );
  @override
  late final GeneratedColumn<int> priceTypMinor = GeneratedColumn<int>(
    'price_typ_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceLowMinorMeta = const VerificationMeta(
    'priceLowMinor',
  );
  @override
  late final GeneratedColumn<int> priceLowMinor = GeneratedColumn<int>(
    'price_low_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceHighMinorMeta = const VerificationMeta(
    'priceHighMinor',
  );
  @override
  late final GeneratedColumn<int> priceHighMinor = GeneratedColumn<int>(
    'price_high_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceBasisValueMeta = const VerificationMeta(
    'priceBasisValue',
  );
  @override
  late final GeneratedColumn<double> priceBasisValue = GeneratedColumn<double>(
    'price_basis_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceBasisUnitMeta = const VerificationMeta(
    'priceBasisUnit',
  );
  @override
  late final GeneratedColumn<String> priceBasisUnit = GeneratedColumn<String>(
    'price_basis_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pricePieceGMeta = const VerificationMeta(
    'pricePieceG',
  );
  @override
  late final GeneratedColumn<double> pricePieceG = GeneratedColumn<double>(
    'price_piece_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceSourceMeta = const VerificationMeta(
    'priceSource',
  );
  @override
  late final GeneratedColumn<String> priceSource = GeneratedColumn<String>(
    'price_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceConfMeta = const VerificationMeta(
    'priceConf',
  );
  @override
  late final GeneratedColumn<double> priceConf = GeneratedColumn<double>(
    'price_conf',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _altJsonMeta = const VerificationMeta(
    'altJson',
  );
  @override
  late final GeneratedColumn<String> altJson = GeneratedColumn<String>(
    'alt_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dupOfMeta = const VerificationMeta('dupOf');
  @override
  late final GeneratedColumn<String> dupOf = GeneratedColumn<String>(
    'dup_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoKeyMeta = const VerificationMeta(
    'photoKey',
  );
  @override
  late final GeneratedColumn<String> photoKey = GeneratedColumn<String>(
    'photo_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoSourceMeta = const VerificationMeta(
    'photoSource',
  );
  @override
  late final GeneratedColumn<String> photoSource = GeneratedColumn<String>(
    'photo_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('open'),
  );
  static const VerificationMeta _checkedByMeta = const VerificationMeta(
    'checkedBy',
  );
  @override
  late final GeneratedColumn<String> checkedBy = GeneratedColumn<String>(
    'checked_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pricePaidMinorMeta = const VerificationMeta(
    'pricePaidMinor',
  );
  @override
  late final GeneratedColumn<int> pricePaidMinor = GeneratedColumn<int>(
    'price_paid_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enrichStateMeta = const VerificationMeta(
    'enrichState',
  );
  @override
  late final GeneratedColumn<String> enrichState = GeneratedColumn<String>(
    'enrich_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  );
  static const VerificationMeta _enrichAttemptsMeta = const VerificationMeta(
    'enrichAttempts',
  );
  @override
  late final GeneratedColumn<int> enrichAttempts = GeneratedColumn<int>(
    'enrich_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _needsClarificationMeta =
      const VerificationMeta('needsClarification');
  @override
  late final GeneratedColumn<bool> needsClarification = GeneratedColumn<bool>(
    'needs_clarification',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("needs_clarification" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dietConflictMeta = const VerificationMeta(
    'dietConflict',
  );
  @override
  late final GeneratedColumn<bool> dietConflict = GeneratedColumn<bool>(
    'diet_conflict',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("diet_conflict" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clocksJsonMeta = const VerificationMeta(
    'clocksJson',
  );
  @override
  late final GeneratedColumn<String> clocksJson = GeneratedColumn<String>(
    'clocks_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    houseId,
    listId,
    rawText,
    name,
    nameSource,
    nameEn,
    canonicalKey,
    quantity,
    unit,
    note,
    aisleId,
    aisleSource,
    aisleConf,
    importance,
    importanceLevel,
    importanceSource,
    priceTypMinor,
    priceLowMinor,
    priceHighMinor,
    priceBasisValue,
    priceBasisUnit,
    pricePieceG,
    priceSource,
    priceConf,
    altJson,
    dupOf,
    photoKey,
    photoSource,
    status,
    checkedBy,
    checkedAt,
    pricePaidMinor,
    tripId,
    enrichState,
    enrichAttempts,
    needsClarification,
    dietConflict,
    createdBy,
    clocksJson,
    seq,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_source')) {
      context.handle(
        _nameSourceMeta,
        nameSource.isAcceptableOrUnknown(data['name_source']!, _nameSourceMeta),
      );
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('canonical_key')) {
      context.handle(
        _canonicalKeyMeta,
        canonicalKey.isAcceptableOrUnknown(
          data['canonical_key']!,
          _canonicalKeyMeta,
        ),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('aisle_id')) {
      context.handle(
        _aisleIdMeta,
        aisleId.isAcceptableOrUnknown(data['aisle_id']!, _aisleIdMeta),
      );
    }
    if (data.containsKey('aisle_source')) {
      context.handle(
        _aisleSourceMeta,
        aisleSource.isAcceptableOrUnknown(
          data['aisle_source']!,
          _aisleSourceMeta,
        ),
      );
    }
    if (data.containsKey('aisle_conf')) {
      context.handle(
        _aisleConfMeta,
        aisleConf.isAcceptableOrUnknown(data['aisle_conf']!, _aisleConfMeta),
      );
    }
    if (data.containsKey('importance')) {
      context.handle(
        _importanceMeta,
        importance.isAcceptableOrUnknown(data['importance']!, _importanceMeta),
      );
    }
    if (data.containsKey('importance_level')) {
      context.handle(
        _importanceLevelMeta,
        importanceLevel.isAcceptableOrUnknown(
          data['importance_level']!,
          _importanceLevelMeta,
        ),
      );
    }
    if (data.containsKey('importance_source')) {
      context.handle(
        _importanceSourceMeta,
        importanceSource.isAcceptableOrUnknown(
          data['importance_source']!,
          _importanceSourceMeta,
        ),
      );
    }
    if (data.containsKey('price_typ_minor')) {
      context.handle(
        _priceTypMinorMeta,
        priceTypMinor.isAcceptableOrUnknown(
          data['price_typ_minor']!,
          _priceTypMinorMeta,
        ),
      );
    }
    if (data.containsKey('price_low_minor')) {
      context.handle(
        _priceLowMinorMeta,
        priceLowMinor.isAcceptableOrUnknown(
          data['price_low_minor']!,
          _priceLowMinorMeta,
        ),
      );
    }
    if (data.containsKey('price_high_minor')) {
      context.handle(
        _priceHighMinorMeta,
        priceHighMinor.isAcceptableOrUnknown(
          data['price_high_minor']!,
          _priceHighMinorMeta,
        ),
      );
    }
    if (data.containsKey('price_basis_value')) {
      context.handle(
        _priceBasisValueMeta,
        priceBasisValue.isAcceptableOrUnknown(
          data['price_basis_value']!,
          _priceBasisValueMeta,
        ),
      );
    }
    if (data.containsKey('price_basis_unit')) {
      context.handle(
        _priceBasisUnitMeta,
        priceBasisUnit.isAcceptableOrUnknown(
          data['price_basis_unit']!,
          _priceBasisUnitMeta,
        ),
      );
    }
    if (data.containsKey('price_piece_g')) {
      context.handle(
        _pricePieceGMeta,
        pricePieceG.isAcceptableOrUnknown(
          data['price_piece_g']!,
          _pricePieceGMeta,
        ),
      );
    }
    if (data.containsKey('price_source')) {
      context.handle(
        _priceSourceMeta,
        priceSource.isAcceptableOrUnknown(
          data['price_source']!,
          _priceSourceMeta,
        ),
      );
    }
    if (data.containsKey('price_conf')) {
      context.handle(
        _priceConfMeta,
        priceConf.isAcceptableOrUnknown(data['price_conf']!, _priceConfMeta),
      );
    }
    if (data.containsKey('alt_json')) {
      context.handle(
        _altJsonMeta,
        altJson.isAcceptableOrUnknown(data['alt_json']!, _altJsonMeta),
      );
    }
    if (data.containsKey('dup_of')) {
      context.handle(
        _dupOfMeta,
        dupOf.isAcceptableOrUnknown(data['dup_of']!, _dupOfMeta),
      );
    }
    if (data.containsKey('photo_key')) {
      context.handle(
        _photoKeyMeta,
        photoKey.isAcceptableOrUnknown(data['photo_key']!, _photoKeyMeta),
      );
    }
    if (data.containsKey('photo_source')) {
      context.handle(
        _photoSourceMeta,
        photoSource.isAcceptableOrUnknown(
          data['photo_source']!,
          _photoSourceMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('checked_by')) {
      context.handle(
        _checkedByMeta,
        checkedBy.isAcceptableOrUnknown(data['checked_by']!, _checkedByMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    }
    if (data.containsKey('price_paid_minor')) {
      context.handle(
        _pricePaidMinorMeta,
        pricePaidMinor.isAcceptableOrUnknown(
          data['price_paid_minor']!,
          _pricePaidMinorMeta,
        ),
      );
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    }
    if (data.containsKey('enrich_state')) {
      context.handle(
        _enrichStateMeta,
        enrichState.isAcceptableOrUnknown(
          data['enrich_state']!,
          _enrichStateMeta,
        ),
      );
    }
    if (data.containsKey('enrich_attempts')) {
      context.handle(
        _enrichAttemptsMeta,
        enrichAttempts.isAcceptableOrUnknown(
          data['enrich_attempts']!,
          _enrichAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('needs_clarification')) {
      context.handle(
        _needsClarificationMeta,
        needsClarification.isAcceptableOrUnknown(
          data['needs_clarification']!,
          _needsClarificationMeta,
        ),
      );
    }
    if (data.containsKey('diet_conflict')) {
      context.handle(
        _dietConflictMeta,
        dietConflict.isAcceptableOrUnknown(
          data['diet_conflict']!,
          _dietConflictMeta,
        ),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    } else if (isInserting) {
      context.missing(_createdByMeta);
    }
    if (data.containsKey('clocks_json')) {
      context.handle(
        _clocksJsonMeta,
        clocksJson.isAcceptableOrUnknown(data['clocks_json']!, _clocksJsonMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_source'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      canonicalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_key'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      aisleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aisle_id'],
      )!,
      aisleSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aisle_source'],
      )!,
      aisleConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}aisle_conf'],
      ),
      importance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}importance'],
      ),
      importanceLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}importance_level'],
      ),
      importanceSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}importance_source'],
      ),
      priceTypMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_typ_minor'],
      ),
      priceLowMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_low_minor'],
      ),
      priceHighMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_high_minor'],
      ),
      priceBasisValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_basis_value'],
      ),
      priceBasisUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_basis_unit'],
      ),
      pricePieceG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_piece_g'],
      ),
      priceSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_source'],
      ),
      priceConf: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_conf'],
      ),
      altJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alt_json'],
      ),
      dupOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dup_of'],
      ),
      photoKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_key'],
      ),
      photoSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_source'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      checkedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checked_by'],
      ),
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      ),
      pricePaidMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_paid_minor'],
      ),
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      ),
      enrichState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enrich_state'],
      )!,
      enrichAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}enrich_attempts'],
      )!,
      needsClarification: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}needs_clarification'],
      )!,
      dietConflict: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}diet_conflict'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      )!,
      clocksJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clocks_json'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }
}

class Item extends DataClass implements Insertable<Item> {
  final String id;
  final String houseId;
  final String listId;
  final String rawText;
  final String name;
  final String nameSource;
  final String? nameEn;
  final String? canonicalKey;
  final double? quantity;
  final String? unit;
  final String? note;
  final String aisleId;
  final String aisleSource;
  final double? aisleConf;
  final double? importance;
  final String? importanceLevel;
  final String? importanceSource;
  final int? priceTypMinor;
  final int? priceLowMinor;
  final int? priceHighMinor;
  final double? priceBasisValue;
  final String? priceBasisUnit;
  final double? pricePieceG;
  final String? priceSource;
  final double? priceConf;
  final String? altJson;
  final String? dupOf;
  final String? photoKey;
  final String? photoSource;
  final String status;
  final String? checkedBy;
  final int? checkedAt;
  final int? pricePaidMinor;
  final String? tripId;
  final String enrichState;
  final int enrichAttempts;
  final bool needsClarification;
  final bool dietConflict;
  final String createdBy;
  final String clocksJson;
  final int seq;
  final int createdAt;
  final int updatedAt;
  final int? deletedAt;
  const Item({
    required this.id,
    required this.houseId,
    required this.listId,
    required this.rawText,
    required this.name,
    required this.nameSource,
    this.nameEn,
    this.canonicalKey,
    this.quantity,
    this.unit,
    this.note,
    required this.aisleId,
    required this.aisleSource,
    this.aisleConf,
    this.importance,
    this.importanceLevel,
    this.importanceSource,
    this.priceTypMinor,
    this.priceLowMinor,
    this.priceHighMinor,
    this.priceBasisValue,
    this.priceBasisUnit,
    this.pricePieceG,
    this.priceSource,
    this.priceConf,
    this.altJson,
    this.dupOf,
    this.photoKey,
    this.photoSource,
    required this.status,
    this.checkedBy,
    this.checkedAt,
    this.pricePaidMinor,
    this.tripId,
    required this.enrichState,
    required this.enrichAttempts,
    required this.needsClarification,
    required this.dietConflict,
    required this.createdBy,
    required this.clocksJson,
    required this.seq,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['house_id'] = Variable<String>(houseId);
    map['list_id'] = Variable<String>(listId);
    map['raw_text'] = Variable<String>(rawText);
    map['name'] = Variable<String>(name);
    map['name_source'] = Variable<String>(nameSource);
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    if (!nullToAbsent || canonicalKey != null) {
      map['canonical_key'] = Variable<String>(canonicalKey);
    }
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['aisle_id'] = Variable<String>(aisleId);
    map['aisle_source'] = Variable<String>(aisleSource);
    if (!nullToAbsent || aisleConf != null) {
      map['aisle_conf'] = Variable<double>(aisleConf);
    }
    if (!nullToAbsent || importance != null) {
      map['importance'] = Variable<double>(importance);
    }
    if (!nullToAbsent || importanceLevel != null) {
      map['importance_level'] = Variable<String>(importanceLevel);
    }
    if (!nullToAbsent || importanceSource != null) {
      map['importance_source'] = Variable<String>(importanceSource);
    }
    if (!nullToAbsent || priceTypMinor != null) {
      map['price_typ_minor'] = Variable<int>(priceTypMinor);
    }
    if (!nullToAbsent || priceLowMinor != null) {
      map['price_low_minor'] = Variable<int>(priceLowMinor);
    }
    if (!nullToAbsent || priceHighMinor != null) {
      map['price_high_minor'] = Variable<int>(priceHighMinor);
    }
    if (!nullToAbsent || priceBasisValue != null) {
      map['price_basis_value'] = Variable<double>(priceBasisValue);
    }
    if (!nullToAbsent || priceBasisUnit != null) {
      map['price_basis_unit'] = Variable<String>(priceBasisUnit);
    }
    if (!nullToAbsent || pricePieceG != null) {
      map['price_piece_g'] = Variable<double>(pricePieceG);
    }
    if (!nullToAbsent || priceSource != null) {
      map['price_source'] = Variable<String>(priceSource);
    }
    if (!nullToAbsent || priceConf != null) {
      map['price_conf'] = Variable<double>(priceConf);
    }
    if (!nullToAbsent || altJson != null) {
      map['alt_json'] = Variable<String>(altJson);
    }
    if (!nullToAbsent || dupOf != null) {
      map['dup_of'] = Variable<String>(dupOf);
    }
    if (!nullToAbsent || photoKey != null) {
      map['photo_key'] = Variable<String>(photoKey);
    }
    if (!nullToAbsent || photoSource != null) {
      map['photo_source'] = Variable<String>(photoSource);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || checkedBy != null) {
      map['checked_by'] = Variable<String>(checkedBy);
    }
    if (!nullToAbsent || checkedAt != null) {
      map['checked_at'] = Variable<int>(checkedAt);
    }
    if (!nullToAbsent || pricePaidMinor != null) {
      map['price_paid_minor'] = Variable<int>(pricePaidMinor);
    }
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<String>(tripId);
    }
    map['enrich_state'] = Variable<String>(enrichState);
    map['enrich_attempts'] = Variable<int>(enrichAttempts);
    map['needs_clarification'] = Variable<bool>(needsClarification);
    map['diet_conflict'] = Variable<bool>(dietConflict);
    map['created_by'] = Variable<String>(createdBy);
    map['clocks_json'] = Variable<String>(clocksJson);
    map['seq'] = Variable<int>(seq);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      houseId: Value(houseId),
      listId: Value(listId),
      rawText: Value(rawText),
      name: Value(name),
      nameSource: Value(nameSource),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      canonicalKey: canonicalKey == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalKey),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      aisleId: Value(aisleId),
      aisleSource: Value(aisleSource),
      aisleConf: aisleConf == null && nullToAbsent
          ? const Value.absent()
          : Value(aisleConf),
      importance: importance == null && nullToAbsent
          ? const Value.absent()
          : Value(importance),
      importanceLevel: importanceLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(importanceLevel),
      importanceSource: importanceSource == null && nullToAbsent
          ? const Value.absent()
          : Value(importanceSource),
      priceTypMinor: priceTypMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(priceTypMinor),
      priceLowMinor: priceLowMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(priceLowMinor),
      priceHighMinor: priceHighMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(priceHighMinor),
      priceBasisValue: priceBasisValue == null && nullToAbsent
          ? const Value.absent()
          : Value(priceBasisValue),
      priceBasisUnit: priceBasisUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(priceBasisUnit),
      pricePieceG: pricePieceG == null && nullToAbsent
          ? const Value.absent()
          : Value(pricePieceG),
      priceSource: priceSource == null && nullToAbsent
          ? const Value.absent()
          : Value(priceSource),
      priceConf: priceConf == null && nullToAbsent
          ? const Value.absent()
          : Value(priceConf),
      altJson: altJson == null && nullToAbsent
          ? const Value.absent()
          : Value(altJson),
      dupOf: dupOf == null && nullToAbsent
          ? const Value.absent()
          : Value(dupOf),
      photoKey: photoKey == null && nullToAbsent
          ? const Value.absent()
          : Value(photoKey),
      photoSource: photoSource == null && nullToAbsent
          ? const Value.absent()
          : Value(photoSource),
      status: Value(status),
      checkedBy: checkedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedBy),
      checkedAt: checkedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(checkedAt),
      pricePaidMinor: pricePaidMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(pricePaidMinor),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
      enrichState: Value(enrichState),
      enrichAttempts: Value(enrichAttempts),
      needsClarification: Value(needsClarification),
      dietConflict: Value(dietConflict),
      createdBy: Value(createdBy),
      clocksJson: Value(clocksJson),
      seq: Value(seq),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<String>(json['id']),
      houseId: serializer.fromJson<String>(json['houseId']),
      listId: serializer.fromJson<String>(json['listId']),
      rawText: serializer.fromJson<String>(json['rawText']),
      name: serializer.fromJson<String>(json['name']),
      nameSource: serializer.fromJson<String>(json['nameSource']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      canonicalKey: serializer.fromJson<String?>(json['canonicalKey']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      unit: serializer.fromJson<String?>(json['unit']),
      note: serializer.fromJson<String?>(json['note']),
      aisleId: serializer.fromJson<String>(json['aisleId']),
      aisleSource: serializer.fromJson<String>(json['aisleSource']),
      aisleConf: serializer.fromJson<double?>(json['aisleConf']),
      importance: serializer.fromJson<double?>(json['importance']),
      importanceLevel: serializer.fromJson<String?>(json['importanceLevel']),
      importanceSource: serializer.fromJson<String?>(json['importanceSource']),
      priceTypMinor: serializer.fromJson<int?>(json['priceTypMinor']),
      priceLowMinor: serializer.fromJson<int?>(json['priceLowMinor']),
      priceHighMinor: serializer.fromJson<int?>(json['priceHighMinor']),
      priceBasisValue: serializer.fromJson<double?>(json['priceBasisValue']),
      priceBasisUnit: serializer.fromJson<String?>(json['priceBasisUnit']),
      pricePieceG: serializer.fromJson<double?>(json['pricePieceG']),
      priceSource: serializer.fromJson<String?>(json['priceSource']),
      priceConf: serializer.fromJson<double?>(json['priceConf']),
      altJson: serializer.fromJson<String?>(json['altJson']),
      dupOf: serializer.fromJson<String?>(json['dupOf']),
      photoKey: serializer.fromJson<String?>(json['photoKey']),
      photoSource: serializer.fromJson<String?>(json['photoSource']),
      status: serializer.fromJson<String>(json['status']),
      checkedBy: serializer.fromJson<String?>(json['checkedBy']),
      checkedAt: serializer.fromJson<int?>(json['checkedAt']),
      pricePaidMinor: serializer.fromJson<int?>(json['pricePaidMinor']),
      tripId: serializer.fromJson<String?>(json['tripId']),
      enrichState: serializer.fromJson<String>(json['enrichState']),
      enrichAttempts: serializer.fromJson<int>(json['enrichAttempts']),
      needsClarification: serializer.fromJson<bool>(json['needsClarification']),
      dietConflict: serializer.fromJson<bool>(json['dietConflict']),
      createdBy: serializer.fromJson<String>(json['createdBy']),
      clocksJson: serializer.fromJson<String>(json['clocksJson']),
      seq: serializer.fromJson<int>(json['seq']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'houseId': serializer.toJson<String>(houseId),
      'listId': serializer.toJson<String>(listId),
      'rawText': serializer.toJson<String>(rawText),
      'name': serializer.toJson<String>(name),
      'nameSource': serializer.toJson<String>(nameSource),
      'nameEn': serializer.toJson<String?>(nameEn),
      'canonicalKey': serializer.toJson<String?>(canonicalKey),
      'quantity': serializer.toJson<double?>(quantity),
      'unit': serializer.toJson<String?>(unit),
      'note': serializer.toJson<String?>(note),
      'aisleId': serializer.toJson<String>(aisleId),
      'aisleSource': serializer.toJson<String>(aisleSource),
      'aisleConf': serializer.toJson<double?>(aisleConf),
      'importance': serializer.toJson<double?>(importance),
      'importanceLevel': serializer.toJson<String?>(importanceLevel),
      'importanceSource': serializer.toJson<String?>(importanceSource),
      'priceTypMinor': serializer.toJson<int?>(priceTypMinor),
      'priceLowMinor': serializer.toJson<int?>(priceLowMinor),
      'priceHighMinor': serializer.toJson<int?>(priceHighMinor),
      'priceBasisValue': serializer.toJson<double?>(priceBasisValue),
      'priceBasisUnit': serializer.toJson<String?>(priceBasisUnit),
      'pricePieceG': serializer.toJson<double?>(pricePieceG),
      'priceSource': serializer.toJson<String?>(priceSource),
      'priceConf': serializer.toJson<double?>(priceConf),
      'altJson': serializer.toJson<String?>(altJson),
      'dupOf': serializer.toJson<String?>(dupOf),
      'photoKey': serializer.toJson<String?>(photoKey),
      'photoSource': serializer.toJson<String?>(photoSource),
      'status': serializer.toJson<String>(status),
      'checkedBy': serializer.toJson<String?>(checkedBy),
      'checkedAt': serializer.toJson<int?>(checkedAt),
      'pricePaidMinor': serializer.toJson<int?>(pricePaidMinor),
      'tripId': serializer.toJson<String?>(tripId),
      'enrichState': serializer.toJson<String>(enrichState),
      'enrichAttempts': serializer.toJson<int>(enrichAttempts),
      'needsClarification': serializer.toJson<bool>(needsClarification),
      'dietConflict': serializer.toJson<bool>(dietConflict),
      'createdBy': serializer.toJson<String>(createdBy),
      'clocksJson': serializer.toJson<String>(clocksJson),
      'seq': serializer.toJson<int>(seq),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Item copyWith({
    String? id,
    String? houseId,
    String? listId,
    String? rawText,
    String? name,
    String? nameSource,
    Value<String?> nameEn = const Value.absent(),
    Value<String?> canonicalKey = const Value.absent(),
    Value<double?> quantity = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? aisleId,
    String? aisleSource,
    Value<double?> aisleConf = const Value.absent(),
    Value<double?> importance = const Value.absent(),
    Value<String?> importanceLevel = const Value.absent(),
    Value<String?> importanceSource = const Value.absent(),
    Value<int?> priceTypMinor = const Value.absent(),
    Value<int?> priceLowMinor = const Value.absent(),
    Value<int?> priceHighMinor = const Value.absent(),
    Value<double?> priceBasisValue = const Value.absent(),
    Value<String?> priceBasisUnit = const Value.absent(),
    Value<double?> pricePieceG = const Value.absent(),
    Value<String?> priceSource = const Value.absent(),
    Value<double?> priceConf = const Value.absent(),
    Value<String?> altJson = const Value.absent(),
    Value<String?> dupOf = const Value.absent(),
    Value<String?> photoKey = const Value.absent(),
    Value<String?> photoSource = const Value.absent(),
    String? status,
    Value<String?> checkedBy = const Value.absent(),
    Value<int?> checkedAt = const Value.absent(),
    Value<int?> pricePaidMinor = const Value.absent(),
    Value<String?> tripId = const Value.absent(),
    String? enrichState,
    int? enrichAttempts,
    bool? needsClarification,
    bool? dietConflict,
    String? createdBy,
    String? clocksJson,
    int? seq,
    int? createdAt,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => Item(
    id: id ?? this.id,
    houseId: houseId ?? this.houseId,
    listId: listId ?? this.listId,
    rawText: rawText ?? this.rawText,
    name: name ?? this.name,
    nameSource: nameSource ?? this.nameSource,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    canonicalKey: canonicalKey.present ? canonicalKey.value : this.canonicalKey,
    quantity: quantity.present ? quantity.value : this.quantity,
    unit: unit.present ? unit.value : this.unit,
    note: note.present ? note.value : this.note,
    aisleId: aisleId ?? this.aisleId,
    aisleSource: aisleSource ?? this.aisleSource,
    aisleConf: aisleConf.present ? aisleConf.value : this.aisleConf,
    importance: importance.present ? importance.value : this.importance,
    importanceLevel: importanceLevel.present
        ? importanceLevel.value
        : this.importanceLevel,
    importanceSource: importanceSource.present
        ? importanceSource.value
        : this.importanceSource,
    priceTypMinor: priceTypMinor.present
        ? priceTypMinor.value
        : this.priceTypMinor,
    priceLowMinor: priceLowMinor.present
        ? priceLowMinor.value
        : this.priceLowMinor,
    priceHighMinor: priceHighMinor.present
        ? priceHighMinor.value
        : this.priceHighMinor,
    priceBasisValue: priceBasisValue.present
        ? priceBasisValue.value
        : this.priceBasisValue,
    priceBasisUnit: priceBasisUnit.present
        ? priceBasisUnit.value
        : this.priceBasisUnit,
    pricePieceG: pricePieceG.present ? pricePieceG.value : this.pricePieceG,
    priceSource: priceSource.present ? priceSource.value : this.priceSource,
    priceConf: priceConf.present ? priceConf.value : this.priceConf,
    altJson: altJson.present ? altJson.value : this.altJson,
    dupOf: dupOf.present ? dupOf.value : this.dupOf,
    photoKey: photoKey.present ? photoKey.value : this.photoKey,
    photoSource: photoSource.present ? photoSource.value : this.photoSource,
    status: status ?? this.status,
    checkedBy: checkedBy.present ? checkedBy.value : this.checkedBy,
    checkedAt: checkedAt.present ? checkedAt.value : this.checkedAt,
    pricePaidMinor: pricePaidMinor.present
        ? pricePaidMinor.value
        : this.pricePaidMinor,
    tripId: tripId.present ? tripId.value : this.tripId,
    enrichState: enrichState ?? this.enrichState,
    enrichAttempts: enrichAttempts ?? this.enrichAttempts,
    needsClarification: needsClarification ?? this.needsClarification,
    dietConflict: dietConflict ?? this.dietConflict,
    createdBy: createdBy ?? this.createdBy,
    clocksJson: clocksJson ?? this.clocksJson,
    seq: seq ?? this.seq,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      listId: data.listId.present ? data.listId.value : this.listId,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      name: data.name.present ? data.name.value : this.name,
      nameSource: data.nameSource.present
          ? data.nameSource.value
          : this.nameSource,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      note: data.note.present ? data.note.value : this.note,
      aisleId: data.aisleId.present ? data.aisleId.value : this.aisleId,
      aisleSource: data.aisleSource.present
          ? data.aisleSource.value
          : this.aisleSource,
      aisleConf: data.aisleConf.present ? data.aisleConf.value : this.aisleConf,
      importance: data.importance.present
          ? data.importance.value
          : this.importance,
      importanceLevel: data.importanceLevel.present
          ? data.importanceLevel.value
          : this.importanceLevel,
      importanceSource: data.importanceSource.present
          ? data.importanceSource.value
          : this.importanceSource,
      priceTypMinor: data.priceTypMinor.present
          ? data.priceTypMinor.value
          : this.priceTypMinor,
      priceLowMinor: data.priceLowMinor.present
          ? data.priceLowMinor.value
          : this.priceLowMinor,
      priceHighMinor: data.priceHighMinor.present
          ? data.priceHighMinor.value
          : this.priceHighMinor,
      priceBasisValue: data.priceBasisValue.present
          ? data.priceBasisValue.value
          : this.priceBasisValue,
      priceBasisUnit: data.priceBasisUnit.present
          ? data.priceBasisUnit.value
          : this.priceBasisUnit,
      pricePieceG: data.pricePieceG.present
          ? data.pricePieceG.value
          : this.pricePieceG,
      priceSource: data.priceSource.present
          ? data.priceSource.value
          : this.priceSource,
      priceConf: data.priceConf.present ? data.priceConf.value : this.priceConf,
      altJson: data.altJson.present ? data.altJson.value : this.altJson,
      dupOf: data.dupOf.present ? data.dupOf.value : this.dupOf,
      photoKey: data.photoKey.present ? data.photoKey.value : this.photoKey,
      photoSource: data.photoSource.present
          ? data.photoSource.value
          : this.photoSource,
      status: data.status.present ? data.status.value : this.status,
      checkedBy: data.checkedBy.present ? data.checkedBy.value : this.checkedBy,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      pricePaidMinor: data.pricePaidMinor.present
          ? data.pricePaidMinor.value
          : this.pricePaidMinor,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      enrichState: data.enrichState.present
          ? data.enrichState.value
          : this.enrichState,
      enrichAttempts: data.enrichAttempts.present
          ? data.enrichAttempts.value
          : this.enrichAttempts,
      needsClarification: data.needsClarification.present
          ? data.needsClarification.value
          : this.needsClarification,
      dietConflict: data.dietConflict.present
          ? data.dietConflict.value
          : this.dietConflict,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      clocksJson: data.clocksJson.present
          ? data.clocksJson.value
          : this.clocksJson,
      seq: data.seq.present ? data.seq.value : this.seq,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('listId: $listId, ')
          ..write('rawText: $rawText, ')
          ..write('name: $name, ')
          ..write('nameSource: $nameSource, ')
          ..write('nameEn: $nameEn, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('aisleId: $aisleId, ')
          ..write('aisleSource: $aisleSource, ')
          ..write('aisleConf: $aisleConf, ')
          ..write('importance: $importance, ')
          ..write('importanceLevel: $importanceLevel, ')
          ..write('importanceSource: $importanceSource, ')
          ..write('priceTypMinor: $priceTypMinor, ')
          ..write('priceLowMinor: $priceLowMinor, ')
          ..write('priceHighMinor: $priceHighMinor, ')
          ..write('priceBasisValue: $priceBasisValue, ')
          ..write('priceBasisUnit: $priceBasisUnit, ')
          ..write('pricePieceG: $pricePieceG, ')
          ..write('priceSource: $priceSource, ')
          ..write('priceConf: $priceConf, ')
          ..write('altJson: $altJson, ')
          ..write('dupOf: $dupOf, ')
          ..write('photoKey: $photoKey, ')
          ..write('photoSource: $photoSource, ')
          ..write('status: $status, ')
          ..write('checkedBy: $checkedBy, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('pricePaidMinor: $pricePaidMinor, ')
          ..write('tripId: $tripId, ')
          ..write('enrichState: $enrichState, ')
          ..write('enrichAttempts: $enrichAttempts, ')
          ..write('needsClarification: $needsClarification, ')
          ..write('dietConflict: $dietConflict, ')
          ..write('createdBy: $createdBy, ')
          ..write('clocksJson: $clocksJson, ')
          ..write('seq: $seq, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    houseId,
    listId,
    rawText,
    name,
    nameSource,
    nameEn,
    canonicalKey,
    quantity,
    unit,
    note,
    aisleId,
    aisleSource,
    aisleConf,
    importance,
    importanceLevel,
    importanceSource,
    priceTypMinor,
    priceLowMinor,
    priceHighMinor,
    priceBasisValue,
    priceBasisUnit,
    pricePieceG,
    priceSource,
    priceConf,
    altJson,
    dupOf,
    photoKey,
    photoSource,
    status,
    checkedBy,
    checkedAt,
    pricePaidMinor,
    tripId,
    enrichState,
    enrichAttempts,
    needsClarification,
    dietConflict,
    createdBy,
    clocksJson,
    seq,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.houseId == this.houseId &&
          other.listId == this.listId &&
          other.rawText == this.rawText &&
          other.name == this.name &&
          other.nameSource == this.nameSource &&
          other.nameEn == this.nameEn &&
          other.canonicalKey == this.canonicalKey &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.note == this.note &&
          other.aisleId == this.aisleId &&
          other.aisleSource == this.aisleSource &&
          other.aisleConf == this.aisleConf &&
          other.importance == this.importance &&
          other.importanceLevel == this.importanceLevel &&
          other.importanceSource == this.importanceSource &&
          other.priceTypMinor == this.priceTypMinor &&
          other.priceLowMinor == this.priceLowMinor &&
          other.priceHighMinor == this.priceHighMinor &&
          other.priceBasisValue == this.priceBasisValue &&
          other.priceBasisUnit == this.priceBasisUnit &&
          other.pricePieceG == this.pricePieceG &&
          other.priceSource == this.priceSource &&
          other.priceConf == this.priceConf &&
          other.altJson == this.altJson &&
          other.dupOf == this.dupOf &&
          other.photoKey == this.photoKey &&
          other.photoSource == this.photoSource &&
          other.status == this.status &&
          other.checkedBy == this.checkedBy &&
          other.checkedAt == this.checkedAt &&
          other.pricePaidMinor == this.pricePaidMinor &&
          other.tripId == this.tripId &&
          other.enrichState == this.enrichState &&
          other.enrichAttempts == this.enrichAttempts &&
          other.needsClarification == this.needsClarification &&
          other.dietConflict == this.dietConflict &&
          other.createdBy == this.createdBy &&
          other.clocksJson == this.clocksJson &&
          other.seq == this.seq &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<String> id;
  final Value<String> houseId;
  final Value<String> listId;
  final Value<String> rawText;
  final Value<String> name;
  final Value<String> nameSource;
  final Value<String?> nameEn;
  final Value<String?> canonicalKey;
  final Value<double?> quantity;
  final Value<String?> unit;
  final Value<String?> note;
  final Value<String> aisleId;
  final Value<String> aisleSource;
  final Value<double?> aisleConf;
  final Value<double?> importance;
  final Value<String?> importanceLevel;
  final Value<String?> importanceSource;
  final Value<int?> priceTypMinor;
  final Value<int?> priceLowMinor;
  final Value<int?> priceHighMinor;
  final Value<double?> priceBasisValue;
  final Value<String?> priceBasisUnit;
  final Value<double?> pricePieceG;
  final Value<String?> priceSource;
  final Value<double?> priceConf;
  final Value<String?> altJson;
  final Value<String?> dupOf;
  final Value<String?> photoKey;
  final Value<String?> photoSource;
  final Value<String> status;
  final Value<String?> checkedBy;
  final Value<int?> checkedAt;
  final Value<int?> pricePaidMinor;
  final Value<String?> tripId;
  final Value<String> enrichState;
  final Value<int> enrichAttempts;
  final Value<bool> needsClarification;
  final Value<bool> dietConflict;
  final Value<String> createdBy;
  final Value<String> clocksJson;
  final Value<int> seq;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.houseId = const Value.absent(),
    this.listId = const Value.absent(),
    this.rawText = const Value.absent(),
    this.name = const Value.absent(),
    this.nameSource = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.canonicalKey = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.aisleId = const Value.absent(),
    this.aisleSource = const Value.absent(),
    this.aisleConf = const Value.absent(),
    this.importance = const Value.absent(),
    this.importanceLevel = const Value.absent(),
    this.importanceSource = const Value.absent(),
    this.priceTypMinor = const Value.absent(),
    this.priceLowMinor = const Value.absent(),
    this.priceHighMinor = const Value.absent(),
    this.priceBasisValue = const Value.absent(),
    this.priceBasisUnit = const Value.absent(),
    this.pricePieceG = const Value.absent(),
    this.priceSource = const Value.absent(),
    this.priceConf = const Value.absent(),
    this.altJson = const Value.absent(),
    this.dupOf = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.photoSource = const Value.absent(),
    this.status = const Value.absent(),
    this.checkedBy = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.pricePaidMinor = const Value.absent(),
    this.tripId = const Value.absent(),
    this.enrichState = const Value.absent(),
    this.enrichAttempts = const Value.absent(),
    this.needsClarification = const Value.absent(),
    this.dietConflict = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.clocksJson = const Value.absent(),
    this.seq = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required String houseId,
    required String listId,
    required String rawText,
    required String name,
    this.nameSource = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.canonicalKey = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.note = const Value.absent(),
    this.aisleId = const Value.absent(),
    this.aisleSource = const Value.absent(),
    this.aisleConf = const Value.absent(),
    this.importance = const Value.absent(),
    this.importanceLevel = const Value.absent(),
    this.importanceSource = const Value.absent(),
    this.priceTypMinor = const Value.absent(),
    this.priceLowMinor = const Value.absent(),
    this.priceHighMinor = const Value.absent(),
    this.priceBasisValue = const Value.absent(),
    this.priceBasisUnit = const Value.absent(),
    this.pricePieceG = const Value.absent(),
    this.priceSource = const Value.absent(),
    this.priceConf = const Value.absent(),
    this.altJson = const Value.absent(),
    this.dupOf = const Value.absent(),
    this.photoKey = const Value.absent(),
    this.photoSource = const Value.absent(),
    this.status = const Value.absent(),
    this.checkedBy = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.pricePaidMinor = const Value.absent(),
    this.tripId = const Value.absent(),
    this.enrichState = const Value.absent(),
    this.enrichAttempts = const Value.absent(),
    this.needsClarification = const Value.absent(),
    this.dietConflict = const Value.absent(),
    required String createdBy,
    this.clocksJson = const Value.absent(),
    this.seq = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       houseId = Value(houseId),
       listId = Value(listId),
       rawText = Value(rawText),
       name = Value(name),
       createdBy = Value(createdBy),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Item> custom({
    Expression<String>? id,
    Expression<String>? houseId,
    Expression<String>? listId,
    Expression<String>? rawText,
    Expression<String>? name,
    Expression<String>? nameSource,
    Expression<String>? nameEn,
    Expression<String>? canonicalKey,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<String>? note,
    Expression<String>? aisleId,
    Expression<String>? aisleSource,
    Expression<double>? aisleConf,
    Expression<double>? importance,
    Expression<String>? importanceLevel,
    Expression<String>? importanceSource,
    Expression<int>? priceTypMinor,
    Expression<int>? priceLowMinor,
    Expression<int>? priceHighMinor,
    Expression<double>? priceBasisValue,
    Expression<String>? priceBasisUnit,
    Expression<double>? pricePieceG,
    Expression<String>? priceSource,
    Expression<double>? priceConf,
    Expression<String>? altJson,
    Expression<String>? dupOf,
    Expression<String>? photoKey,
    Expression<String>? photoSource,
    Expression<String>? status,
    Expression<String>? checkedBy,
    Expression<int>? checkedAt,
    Expression<int>? pricePaidMinor,
    Expression<String>? tripId,
    Expression<String>? enrichState,
    Expression<int>? enrichAttempts,
    Expression<bool>? needsClarification,
    Expression<bool>? dietConflict,
    Expression<String>? createdBy,
    Expression<String>? clocksJson,
    Expression<int>? seq,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (houseId != null) 'house_id': houseId,
      if (listId != null) 'list_id': listId,
      if (rawText != null) 'raw_text': rawText,
      if (name != null) 'name': name,
      if (nameSource != null) 'name_source': nameSource,
      if (nameEn != null) 'name_en': nameEn,
      if (canonicalKey != null) 'canonical_key': canonicalKey,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (note != null) 'note': note,
      if (aisleId != null) 'aisle_id': aisleId,
      if (aisleSource != null) 'aisle_source': aisleSource,
      if (aisleConf != null) 'aisle_conf': aisleConf,
      if (importance != null) 'importance': importance,
      if (importanceLevel != null) 'importance_level': importanceLevel,
      if (importanceSource != null) 'importance_source': importanceSource,
      if (priceTypMinor != null) 'price_typ_minor': priceTypMinor,
      if (priceLowMinor != null) 'price_low_minor': priceLowMinor,
      if (priceHighMinor != null) 'price_high_minor': priceHighMinor,
      if (priceBasisValue != null) 'price_basis_value': priceBasisValue,
      if (priceBasisUnit != null) 'price_basis_unit': priceBasisUnit,
      if (pricePieceG != null) 'price_piece_g': pricePieceG,
      if (priceSource != null) 'price_source': priceSource,
      if (priceConf != null) 'price_conf': priceConf,
      if (altJson != null) 'alt_json': altJson,
      if (dupOf != null) 'dup_of': dupOf,
      if (photoKey != null) 'photo_key': photoKey,
      if (photoSource != null) 'photo_source': photoSource,
      if (status != null) 'status': status,
      if (checkedBy != null) 'checked_by': checkedBy,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (pricePaidMinor != null) 'price_paid_minor': pricePaidMinor,
      if (tripId != null) 'trip_id': tripId,
      if (enrichState != null) 'enrich_state': enrichState,
      if (enrichAttempts != null) 'enrich_attempts': enrichAttempts,
      if (needsClarification != null) 'needs_clarification': needsClarification,
      if (dietConflict != null) 'diet_conflict': dietConflict,
      if (createdBy != null) 'created_by': createdBy,
      if (clocksJson != null) 'clocks_json': clocksJson,
      if (seq != null) 'seq': seq,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? houseId,
    Value<String>? listId,
    Value<String>? rawText,
    Value<String>? name,
    Value<String>? nameSource,
    Value<String?>? nameEn,
    Value<String?>? canonicalKey,
    Value<double?>? quantity,
    Value<String?>? unit,
    Value<String?>? note,
    Value<String>? aisleId,
    Value<String>? aisleSource,
    Value<double?>? aisleConf,
    Value<double?>? importance,
    Value<String?>? importanceLevel,
    Value<String?>? importanceSource,
    Value<int?>? priceTypMinor,
    Value<int?>? priceLowMinor,
    Value<int?>? priceHighMinor,
    Value<double?>? priceBasisValue,
    Value<String?>? priceBasisUnit,
    Value<double?>? pricePieceG,
    Value<String?>? priceSource,
    Value<double?>? priceConf,
    Value<String?>? altJson,
    Value<String?>? dupOf,
    Value<String?>? photoKey,
    Value<String?>? photoSource,
    Value<String>? status,
    Value<String?>? checkedBy,
    Value<int?>? checkedAt,
    Value<int?>? pricePaidMinor,
    Value<String?>? tripId,
    Value<String>? enrichState,
    Value<int>? enrichAttempts,
    Value<bool>? needsClarification,
    Value<bool>? dietConflict,
    Value<String>? createdBy,
    Value<String>? clocksJson,
    Value<int>? seq,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      houseId: houseId ?? this.houseId,
      listId: listId ?? this.listId,
      rawText: rawText ?? this.rawText,
      name: name ?? this.name,
      nameSource: nameSource ?? this.nameSource,
      nameEn: nameEn ?? this.nameEn,
      canonicalKey: canonicalKey ?? this.canonicalKey,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      note: note ?? this.note,
      aisleId: aisleId ?? this.aisleId,
      aisleSource: aisleSource ?? this.aisleSource,
      aisleConf: aisleConf ?? this.aisleConf,
      importance: importance ?? this.importance,
      importanceLevel: importanceLevel ?? this.importanceLevel,
      importanceSource: importanceSource ?? this.importanceSource,
      priceTypMinor: priceTypMinor ?? this.priceTypMinor,
      priceLowMinor: priceLowMinor ?? this.priceLowMinor,
      priceHighMinor: priceHighMinor ?? this.priceHighMinor,
      priceBasisValue: priceBasisValue ?? this.priceBasisValue,
      priceBasisUnit: priceBasisUnit ?? this.priceBasisUnit,
      pricePieceG: pricePieceG ?? this.pricePieceG,
      priceSource: priceSource ?? this.priceSource,
      priceConf: priceConf ?? this.priceConf,
      altJson: altJson ?? this.altJson,
      dupOf: dupOf ?? this.dupOf,
      photoKey: photoKey ?? this.photoKey,
      photoSource: photoSource ?? this.photoSource,
      status: status ?? this.status,
      checkedBy: checkedBy ?? this.checkedBy,
      checkedAt: checkedAt ?? this.checkedAt,
      pricePaidMinor: pricePaidMinor ?? this.pricePaidMinor,
      tripId: tripId ?? this.tripId,
      enrichState: enrichState ?? this.enrichState,
      enrichAttempts: enrichAttempts ?? this.enrichAttempts,
      needsClarification: needsClarification ?? this.needsClarification,
      dietConflict: dietConflict ?? this.dietConflict,
      createdBy: createdBy ?? this.createdBy,
      clocksJson: clocksJson ?? this.clocksJson,
      seq: seq ?? this.seq,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameSource.present) {
      map['name_source'] = Variable<String>(nameSource.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (aisleId.present) {
      map['aisle_id'] = Variable<String>(aisleId.value);
    }
    if (aisleSource.present) {
      map['aisle_source'] = Variable<String>(aisleSource.value);
    }
    if (aisleConf.present) {
      map['aisle_conf'] = Variable<double>(aisleConf.value);
    }
    if (importance.present) {
      map['importance'] = Variable<double>(importance.value);
    }
    if (importanceLevel.present) {
      map['importance_level'] = Variable<String>(importanceLevel.value);
    }
    if (importanceSource.present) {
      map['importance_source'] = Variable<String>(importanceSource.value);
    }
    if (priceTypMinor.present) {
      map['price_typ_minor'] = Variable<int>(priceTypMinor.value);
    }
    if (priceLowMinor.present) {
      map['price_low_minor'] = Variable<int>(priceLowMinor.value);
    }
    if (priceHighMinor.present) {
      map['price_high_minor'] = Variable<int>(priceHighMinor.value);
    }
    if (priceBasisValue.present) {
      map['price_basis_value'] = Variable<double>(priceBasisValue.value);
    }
    if (priceBasisUnit.present) {
      map['price_basis_unit'] = Variable<String>(priceBasisUnit.value);
    }
    if (pricePieceG.present) {
      map['price_piece_g'] = Variable<double>(pricePieceG.value);
    }
    if (priceSource.present) {
      map['price_source'] = Variable<String>(priceSource.value);
    }
    if (priceConf.present) {
      map['price_conf'] = Variable<double>(priceConf.value);
    }
    if (altJson.present) {
      map['alt_json'] = Variable<String>(altJson.value);
    }
    if (dupOf.present) {
      map['dup_of'] = Variable<String>(dupOf.value);
    }
    if (photoKey.present) {
      map['photo_key'] = Variable<String>(photoKey.value);
    }
    if (photoSource.present) {
      map['photo_source'] = Variable<String>(photoSource.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (checkedBy.present) {
      map['checked_by'] = Variable<String>(checkedBy.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (pricePaidMinor.present) {
      map['price_paid_minor'] = Variable<int>(pricePaidMinor.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (enrichState.present) {
      map['enrich_state'] = Variable<String>(enrichState.value);
    }
    if (enrichAttempts.present) {
      map['enrich_attempts'] = Variable<int>(enrichAttempts.value);
    }
    if (needsClarification.present) {
      map['needs_clarification'] = Variable<bool>(needsClarification.value);
    }
    if (dietConflict.present) {
      map['diet_conflict'] = Variable<bool>(dietConflict.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (clocksJson.present) {
      map['clocks_json'] = Variable<String>(clocksJson.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('listId: $listId, ')
          ..write('rawText: $rawText, ')
          ..write('name: $name, ')
          ..write('nameSource: $nameSource, ')
          ..write('nameEn: $nameEn, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('note: $note, ')
          ..write('aisleId: $aisleId, ')
          ..write('aisleSource: $aisleSource, ')
          ..write('aisleConf: $aisleConf, ')
          ..write('importance: $importance, ')
          ..write('importanceLevel: $importanceLevel, ')
          ..write('importanceSource: $importanceSource, ')
          ..write('priceTypMinor: $priceTypMinor, ')
          ..write('priceLowMinor: $priceLowMinor, ')
          ..write('priceHighMinor: $priceHighMinor, ')
          ..write('priceBasisValue: $priceBasisValue, ')
          ..write('priceBasisUnit: $priceBasisUnit, ')
          ..write('pricePieceG: $pricePieceG, ')
          ..write('priceSource: $priceSource, ')
          ..write('priceConf: $priceConf, ')
          ..write('altJson: $altJson, ')
          ..write('dupOf: $dupOf, ')
          ..write('photoKey: $photoKey, ')
          ..write('photoSource: $photoSource, ')
          ..write('status: $status, ')
          ..write('checkedBy: $checkedBy, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('pricePaidMinor: $pricePaidMinor, ')
          ..write('tripId: $tripId, ')
          ..write('enrichState: $enrichState, ')
          ..write('enrichAttempts: $enrichAttempts, ')
          ..write('needsClarification: $needsClarification, ')
          ..write('dietConflict: $dietConflict, ')
          ..write('createdBy: $createdBy, ')
          ..write('clocksJson: $clocksJson, ')
          ..write('seq: $seq, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TripsTable extends Trips with TableInfo<$TripsTable, Trip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeIdMeta = const VerificationMeta(
    'storeId',
  );
  @override
  late final GeneratedColumn<String> storeId = GeneratedColumn<String>(
    'store_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _listIdMeta = const VerificationMeta('listId');
  @override
  late final GeneratedColumn<String> listId = GeneratedColumn<String>(
    'list_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedByMeta = const VerificationMeta(
    'startedBy',
  );
  @override
  late final GeneratedColumn<String> startedBy = GeneratedColumn<String>(
    'started_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<int> endedAt = GeneratedColumn<int>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _budgetMinorMeta = const VerificationMeta(
    'budgetMinor',
  );
  @override
  late final GeneratedColumn<int> budgetMinor = GeneratedColumn<int>(
    'budget_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estTotalMinorMeta = const VerificationMeta(
    'estTotalMinor',
  );
  @override
  late final GeneratedColumn<int> estTotalMinor = GeneratedColumn<int>(
    'est_total_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actualTotalMinorMeta = const VerificationMeta(
    'actualTotalMinor',
  );
  @override
  late final GeneratedColumn<int> actualTotalMinor = GeneratedColumn<int>(
    'actual_total_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemsBoughtMeta = const VerificationMeta(
    'itemsBought',
  );
  @override
  late final GeneratedColumn<int> itemsBought = GeneratedColumn<int>(
    'items_bought',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemsMissingMeta = const VerificationMeta(
    'itemsMissing',
  );
  @override
  late final GeneratedColumn<int> itemsMissing = GeneratedColumn<int>(
    'items_missing',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimsJsonMeta = const VerificationMeta(
    'claimsJson',
  );
  @override
  late final GeneratedColumn<String> claimsJson = GeneratedColumn<String>(
    'claims_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _checkOrderJsonMeta = const VerificationMeta(
    'checkOrderJson',
  );
  @override
  late final GeneratedColumn<String> checkOrderJson = GeneratedColumn<String>(
    'check_order_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    houseId,
    storeId,
    listId,
    status,
    startedBy,
    startedAt,
    endedAt,
    budgetMinor,
    estTotalMinor,
    actualTotalMinor,
    itemsBought,
    itemsMissing,
    claimsJson,
    checkOrderJson,
    seq,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trip> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('store_id')) {
      context.handle(
        _storeIdMeta,
        storeId.isAcceptableOrUnknown(data['store_id']!, _storeIdMeta),
      );
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_by')) {
      context.handle(
        _startedByMeta,
        startedBy.isAcceptableOrUnknown(data['started_by']!, _startedByMeta),
      );
    } else if (isInserting) {
      context.missing(_startedByMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('budget_minor')) {
      context.handle(
        _budgetMinorMeta,
        budgetMinor.isAcceptableOrUnknown(
          data['budget_minor']!,
          _budgetMinorMeta,
        ),
      );
    }
    if (data.containsKey('est_total_minor')) {
      context.handle(
        _estTotalMinorMeta,
        estTotalMinor.isAcceptableOrUnknown(
          data['est_total_minor']!,
          _estTotalMinorMeta,
        ),
      );
    }
    if (data.containsKey('actual_total_minor')) {
      context.handle(
        _actualTotalMinorMeta,
        actualTotalMinor.isAcceptableOrUnknown(
          data['actual_total_minor']!,
          _actualTotalMinorMeta,
        ),
      );
    }
    if (data.containsKey('items_bought')) {
      context.handle(
        _itemsBoughtMeta,
        itemsBought.isAcceptableOrUnknown(
          data['items_bought']!,
          _itemsBoughtMeta,
        ),
      );
    }
    if (data.containsKey('items_missing')) {
      context.handle(
        _itemsMissingMeta,
        itemsMissing.isAcceptableOrUnknown(
          data['items_missing']!,
          _itemsMissingMeta,
        ),
      );
    }
    if (data.containsKey('claims_json')) {
      context.handle(
        _claimsJsonMeta,
        claimsJson.isAcceptableOrUnknown(data['claims_json']!, _claimsJsonMeta),
      );
    }
    if (data.containsKey('check_order_json')) {
      context.handle(
        _checkOrderJsonMeta,
        checkOrderJson.isAcceptableOrUnknown(
          data['check_order_json']!,
          _checkOrderJsonMeta,
        ),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      storeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_id'],
      ),
      listId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_by'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ended_at'],
      ),
      budgetMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}budget_minor'],
      ),
      estTotalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}est_total_minor'],
      ),
      actualTotalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_total_minor'],
      ),
      itemsBought: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}items_bought'],
      ),
      itemsMissing: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}items_missing'],
      ),
      claimsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claims_json'],
      )!,
      checkOrderJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}check_order_json'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }
}

class Trip extends DataClass implements Insertable<Trip> {
  final String id;
  final String houseId;
  final String? storeId;
  final String? listId;
  final String status;
  final String startedBy;
  final int startedAt;
  final int? endedAt;
  final int? budgetMinor;
  final int? estTotalMinor;
  final int? actualTotalMinor;
  final int? itemsBought;
  final int? itemsMissing;
  final String claimsJson;
  final String checkOrderJson;
  final int seq;
  final int updatedAt;
  final int? deletedAt;
  const Trip({
    required this.id,
    required this.houseId,
    this.storeId,
    this.listId,
    required this.status,
    required this.startedBy,
    required this.startedAt,
    this.endedAt,
    this.budgetMinor,
    this.estTotalMinor,
    this.actualTotalMinor,
    this.itemsBought,
    this.itemsMissing,
    required this.claimsJson,
    required this.checkOrderJson,
    required this.seq,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['house_id'] = Variable<String>(houseId);
    if (!nullToAbsent || storeId != null) {
      map['store_id'] = Variable<String>(storeId);
    }
    if (!nullToAbsent || listId != null) {
      map['list_id'] = Variable<String>(listId);
    }
    map['status'] = Variable<String>(status);
    map['started_by'] = Variable<String>(startedBy);
    map['started_at'] = Variable<int>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<int>(endedAt);
    }
    if (!nullToAbsent || budgetMinor != null) {
      map['budget_minor'] = Variable<int>(budgetMinor);
    }
    if (!nullToAbsent || estTotalMinor != null) {
      map['est_total_minor'] = Variable<int>(estTotalMinor);
    }
    if (!nullToAbsent || actualTotalMinor != null) {
      map['actual_total_minor'] = Variable<int>(actualTotalMinor);
    }
    if (!nullToAbsent || itemsBought != null) {
      map['items_bought'] = Variable<int>(itemsBought);
    }
    if (!nullToAbsent || itemsMissing != null) {
      map['items_missing'] = Variable<int>(itemsMissing);
    }
    map['claims_json'] = Variable<String>(claimsJson);
    map['check_order_json'] = Variable<String>(checkOrderJson);
    map['seq'] = Variable<int>(seq);
    map['updated_at'] = Variable<int>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      houseId: Value(houseId),
      storeId: storeId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeId),
      listId: listId == null && nullToAbsent
          ? const Value.absent()
          : Value(listId),
      status: Value(status),
      startedBy: Value(startedBy),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      budgetMinor: budgetMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(budgetMinor),
      estTotalMinor: estTotalMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(estTotalMinor),
      actualTotalMinor: actualTotalMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(actualTotalMinor),
      itemsBought: itemsBought == null && nullToAbsent
          ? const Value.absent()
          : Value(itemsBought),
      itemsMissing: itemsMissing == null && nullToAbsent
          ? const Value.absent()
          : Value(itemsMissing),
      claimsJson: Value(claimsJson),
      checkOrderJson: Value(checkOrderJson),
      seq: Value(seq),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Trip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trip(
      id: serializer.fromJson<String>(json['id']),
      houseId: serializer.fromJson<String>(json['houseId']),
      storeId: serializer.fromJson<String?>(json['storeId']),
      listId: serializer.fromJson<String?>(json['listId']),
      status: serializer.fromJson<String>(json['status']),
      startedBy: serializer.fromJson<String>(json['startedBy']),
      startedAt: serializer.fromJson<int>(json['startedAt']),
      endedAt: serializer.fromJson<int?>(json['endedAt']),
      budgetMinor: serializer.fromJson<int?>(json['budgetMinor']),
      estTotalMinor: serializer.fromJson<int?>(json['estTotalMinor']),
      actualTotalMinor: serializer.fromJson<int?>(json['actualTotalMinor']),
      itemsBought: serializer.fromJson<int?>(json['itemsBought']),
      itemsMissing: serializer.fromJson<int?>(json['itemsMissing']),
      claimsJson: serializer.fromJson<String>(json['claimsJson']),
      checkOrderJson: serializer.fromJson<String>(json['checkOrderJson']),
      seq: serializer.fromJson<int>(json['seq']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'houseId': serializer.toJson<String>(houseId),
      'storeId': serializer.toJson<String?>(storeId),
      'listId': serializer.toJson<String?>(listId),
      'status': serializer.toJson<String>(status),
      'startedBy': serializer.toJson<String>(startedBy),
      'startedAt': serializer.toJson<int>(startedAt),
      'endedAt': serializer.toJson<int?>(endedAt),
      'budgetMinor': serializer.toJson<int?>(budgetMinor),
      'estTotalMinor': serializer.toJson<int?>(estTotalMinor),
      'actualTotalMinor': serializer.toJson<int?>(actualTotalMinor),
      'itemsBought': serializer.toJson<int?>(itemsBought),
      'itemsMissing': serializer.toJson<int?>(itemsMissing),
      'claimsJson': serializer.toJson<String>(claimsJson),
      'checkOrderJson': serializer.toJson<String>(checkOrderJson),
      'seq': serializer.toJson<int>(seq),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deletedAt': serializer.toJson<int?>(deletedAt),
    };
  }

  Trip copyWith({
    String? id,
    String? houseId,
    Value<String?> storeId = const Value.absent(),
    Value<String?> listId = const Value.absent(),
    String? status,
    String? startedBy,
    int? startedAt,
    Value<int?> endedAt = const Value.absent(),
    Value<int?> budgetMinor = const Value.absent(),
    Value<int?> estTotalMinor = const Value.absent(),
    Value<int?> actualTotalMinor = const Value.absent(),
    Value<int?> itemsBought = const Value.absent(),
    Value<int?> itemsMissing = const Value.absent(),
    String? claimsJson,
    String? checkOrderJson,
    int? seq,
    int? updatedAt,
    Value<int?> deletedAt = const Value.absent(),
  }) => Trip(
    id: id ?? this.id,
    houseId: houseId ?? this.houseId,
    storeId: storeId.present ? storeId.value : this.storeId,
    listId: listId.present ? listId.value : this.listId,
    status: status ?? this.status,
    startedBy: startedBy ?? this.startedBy,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    budgetMinor: budgetMinor.present ? budgetMinor.value : this.budgetMinor,
    estTotalMinor: estTotalMinor.present
        ? estTotalMinor.value
        : this.estTotalMinor,
    actualTotalMinor: actualTotalMinor.present
        ? actualTotalMinor.value
        : this.actualTotalMinor,
    itemsBought: itemsBought.present ? itemsBought.value : this.itemsBought,
    itemsMissing: itemsMissing.present ? itemsMissing.value : this.itemsMissing,
    claimsJson: claimsJson ?? this.claimsJson,
    checkOrderJson: checkOrderJson ?? this.checkOrderJson,
    seq: seq ?? this.seq,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Trip copyWithCompanion(TripsCompanion data) {
    return Trip(
      id: data.id.present ? data.id.value : this.id,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      storeId: data.storeId.present ? data.storeId.value : this.storeId,
      listId: data.listId.present ? data.listId.value : this.listId,
      status: data.status.present ? data.status.value : this.status,
      startedBy: data.startedBy.present ? data.startedBy.value : this.startedBy,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      budgetMinor: data.budgetMinor.present
          ? data.budgetMinor.value
          : this.budgetMinor,
      estTotalMinor: data.estTotalMinor.present
          ? data.estTotalMinor.value
          : this.estTotalMinor,
      actualTotalMinor: data.actualTotalMinor.present
          ? data.actualTotalMinor.value
          : this.actualTotalMinor,
      itemsBought: data.itemsBought.present
          ? data.itemsBought.value
          : this.itemsBought,
      itemsMissing: data.itemsMissing.present
          ? data.itemsMissing.value
          : this.itemsMissing,
      claimsJson: data.claimsJson.present
          ? data.claimsJson.value
          : this.claimsJson,
      checkOrderJson: data.checkOrderJson.present
          ? data.checkOrderJson.value
          : this.checkOrderJson,
      seq: data.seq.present ? data.seq.value : this.seq,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trip(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('storeId: $storeId, ')
          ..write('listId: $listId, ')
          ..write('status: $status, ')
          ..write('startedBy: $startedBy, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('budgetMinor: $budgetMinor, ')
          ..write('estTotalMinor: $estTotalMinor, ')
          ..write('actualTotalMinor: $actualTotalMinor, ')
          ..write('itemsBought: $itemsBought, ')
          ..write('itemsMissing: $itemsMissing, ')
          ..write('claimsJson: $claimsJson, ')
          ..write('checkOrderJson: $checkOrderJson, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    houseId,
    storeId,
    listId,
    status,
    startedBy,
    startedAt,
    endedAt,
    budgetMinor,
    estTotalMinor,
    actualTotalMinor,
    itemsBought,
    itemsMissing,
    claimsJson,
    checkOrderJson,
    seq,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trip &&
          other.id == this.id &&
          other.houseId == this.houseId &&
          other.storeId == this.storeId &&
          other.listId == this.listId &&
          other.status == this.status &&
          other.startedBy == this.startedBy &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.budgetMinor == this.budgetMinor &&
          other.estTotalMinor == this.estTotalMinor &&
          other.actualTotalMinor == this.actualTotalMinor &&
          other.itemsBought == this.itemsBought &&
          other.itemsMissing == this.itemsMissing &&
          other.claimsJson == this.claimsJson &&
          other.checkOrderJson == this.checkOrderJson &&
          other.seq == this.seq &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class TripsCompanion extends UpdateCompanion<Trip> {
  final Value<String> id;
  final Value<String> houseId;
  final Value<String?> storeId;
  final Value<String?> listId;
  final Value<String> status;
  final Value<String> startedBy;
  final Value<int> startedAt;
  final Value<int?> endedAt;
  final Value<int?> budgetMinor;
  final Value<int?> estTotalMinor;
  final Value<int?> actualTotalMinor;
  final Value<int?> itemsBought;
  final Value<int?> itemsMissing;
  final Value<String> claimsJson;
  final Value<String> checkOrderJson;
  final Value<int> seq;
  final Value<int> updatedAt;
  final Value<int?> deletedAt;
  final Value<int> rowid;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.houseId = const Value.absent(),
    this.storeId = const Value.absent(),
    this.listId = const Value.absent(),
    this.status = const Value.absent(),
    this.startedBy = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.budgetMinor = const Value.absent(),
    this.estTotalMinor = const Value.absent(),
    this.actualTotalMinor = const Value.absent(),
    this.itemsBought = const Value.absent(),
    this.itemsMissing = const Value.absent(),
    this.claimsJson = const Value.absent(),
    this.checkOrderJson = const Value.absent(),
    this.seq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TripsCompanion.insert({
    required String id,
    required String houseId,
    this.storeId = const Value.absent(),
    this.listId = const Value.absent(),
    required String status,
    required String startedBy,
    required int startedAt,
    this.endedAt = const Value.absent(),
    this.budgetMinor = const Value.absent(),
    this.estTotalMinor = const Value.absent(),
    this.actualTotalMinor = const Value.absent(),
    this.itemsBought = const Value.absent(),
    this.itemsMissing = const Value.absent(),
    this.claimsJson = const Value.absent(),
    this.checkOrderJson = const Value.absent(),
    this.seq = const Value.absent(),
    required int updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       houseId = Value(houseId),
       status = Value(status),
       startedBy = Value(startedBy),
       startedAt = Value(startedAt),
       updatedAt = Value(updatedAt);
  static Insertable<Trip> custom({
    Expression<String>? id,
    Expression<String>? houseId,
    Expression<String>? storeId,
    Expression<String>? listId,
    Expression<String>? status,
    Expression<String>? startedBy,
    Expression<int>? startedAt,
    Expression<int>? endedAt,
    Expression<int>? budgetMinor,
    Expression<int>? estTotalMinor,
    Expression<int>? actualTotalMinor,
    Expression<int>? itemsBought,
    Expression<int>? itemsMissing,
    Expression<String>? claimsJson,
    Expression<String>? checkOrderJson,
    Expression<int>? seq,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (houseId != null) 'house_id': houseId,
      if (storeId != null) 'store_id': storeId,
      if (listId != null) 'list_id': listId,
      if (status != null) 'status': status,
      if (startedBy != null) 'started_by': startedBy,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (budgetMinor != null) 'budget_minor': budgetMinor,
      if (estTotalMinor != null) 'est_total_minor': estTotalMinor,
      if (actualTotalMinor != null) 'actual_total_minor': actualTotalMinor,
      if (itemsBought != null) 'items_bought': itemsBought,
      if (itemsMissing != null) 'items_missing': itemsMissing,
      if (claimsJson != null) 'claims_json': claimsJson,
      if (checkOrderJson != null) 'check_order_json': checkOrderJson,
      if (seq != null) 'seq': seq,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TripsCompanion copyWith({
    Value<String>? id,
    Value<String>? houseId,
    Value<String?>? storeId,
    Value<String?>? listId,
    Value<String>? status,
    Value<String>? startedBy,
    Value<int>? startedAt,
    Value<int?>? endedAt,
    Value<int?>? budgetMinor,
    Value<int?>? estTotalMinor,
    Value<int?>? actualTotalMinor,
    Value<int?>? itemsBought,
    Value<int?>? itemsMissing,
    Value<String>? claimsJson,
    Value<String>? checkOrderJson,
    Value<int>? seq,
    Value<int>? updatedAt,
    Value<int?>? deletedAt,
    Value<int>? rowid,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      houseId: houseId ?? this.houseId,
      storeId: storeId ?? this.storeId,
      listId: listId ?? this.listId,
      status: status ?? this.status,
      startedBy: startedBy ?? this.startedBy,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      budgetMinor: budgetMinor ?? this.budgetMinor,
      estTotalMinor: estTotalMinor ?? this.estTotalMinor,
      actualTotalMinor: actualTotalMinor ?? this.actualTotalMinor,
      itemsBought: itemsBought ?? this.itemsBought,
      itemsMissing: itemsMissing ?? this.itemsMissing,
      claimsJson: claimsJson ?? this.claimsJson,
      checkOrderJson: checkOrderJson ?? this.checkOrderJson,
      seq: seq ?? this.seq,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (storeId.present) {
      map['store_id'] = Variable<String>(storeId.value);
    }
    if (listId.present) {
      map['list_id'] = Variable<String>(listId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedBy.present) {
      map['started_by'] = Variable<String>(startedBy.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<int>(endedAt.value);
    }
    if (budgetMinor.present) {
      map['budget_minor'] = Variable<int>(budgetMinor.value);
    }
    if (estTotalMinor.present) {
      map['est_total_minor'] = Variable<int>(estTotalMinor.value);
    }
    if (actualTotalMinor.present) {
      map['actual_total_minor'] = Variable<int>(actualTotalMinor.value);
    }
    if (itemsBought.present) {
      map['items_bought'] = Variable<int>(itemsBought.value);
    }
    if (itemsMissing.present) {
      map['items_missing'] = Variable<int>(itemsMissing.value);
    }
    if (claimsJson.present) {
      map['claims_json'] = Variable<String>(claimsJson.value);
    }
    if (checkOrderJson.present) {
      map['check_order_json'] = Variable<String>(checkOrderJson.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('storeId: $storeId, ')
          ..write('listId: $listId, ')
          ..write('status: $status, ')
          ..write('startedBy: $startedBy, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('budgetMinor: $budgetMinor, ')
          ..write('estTotalMinor: $estTotalMinor, ')
          ..write('actualTotalMinor: $actualTotalMinor, ')
          ..write('itemsBought: $itemsBought, ')
          ..write('itemsMissing: $itemsMissing, ')
          ..write('claimsJson: $claimsJson, ')
          ..write('checkOrderJson: $checkOrderJson, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryEntriesTable extends HistoryEntries
    with TableInfo<$HistoryEntriesTable, HistoryEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalKeyMeta = const VerificationMeta(
    'canonicalKey',
  );
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
    'canonical_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aisleIdMeta = const VerificationMeta(
    'aisleId',
  );
  @override
  late final GeneratedColumn<String> aisleId = GeneratedColumn<String>(
    'aisle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pricePaidMinorMeta = const VerificationMeta(
    'pricePaidMinor',
  );
  @override
  late final GeneratedColumn<int> pricePaidMinor = GeneratedColumn<int>(
    'price_paid_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceBasisValueMeta = const VerificationMeta(
    'priceBasisValue',
  );
  @override
  late final GeneratedColumn<double> priceBasisValue = GeneratedColumn<double>(
    'price_basis_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceBasisUnitMeta = const VerificationMeta(
    'priceBasisUnit',
  );
  @override
  late final GeneratedColumn<String> priceBasisUnit = GeneratedColumn<String>(
    'price_basis_unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyExpMeta = const VerificationMeta(
    'currencyExp',
  );
  @override
  late final GeneratedColumn<int> currencyExp = GeneratedColumn<int>(
    'currency_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boughtAtMeta = const VerificationMeta(
    'boughtAt',
  );
  @override
  late final GeneratedColumn<int> boughtAt = GeneratedColumn<int>(
    'bought_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<String> tripId = GeneratedColumn<String>(
    'trip_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    houseId,
    canonicalKey,
    name,
    aisleId,
    quantity,
    unit,
    pricePaidMinor,
    priceBasisValue,
    priceBasisUnit,
    currency,
    currencyExp,
    boughtAt,
    tripId,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('canonical_key')) {
      context.handle(
        _canonicalKeyMeta,
        canonicalKey.isAcceptableOrUnknown(
          data['canonical_key']!,
          _canonicalKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalKeyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('aisle_id')) {
      context.handle(
        _aisleIdMeta,
        aisleId.isAcceptableOrUnknown(data['aisle_id']!, _aisleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_aisleIdMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('price_paid_minor')) {
      context.handle(
        _pricePaidMinorMeta,
        pricePaidMinor.isAcceptableOrUnknown(
          data['price_paid_minor']!,
          _pricePaidMinorMeta,
        ),
      );
    }
    if (data.containsKey('price_basis_value')) {
      context.handle(
        _priceBasisValueMeta,
        priceBasisValue.isAcceptableOrUnknown(
          data['price_basis_value']!,
          _priceBasisValueMeta,
        ),
      );
    }
    if (data.containsKey('price_basis_unit')) {
      context.handle(
        _priceBasisUnitMeta,
        priceBasisUnit.isAcceptableOrUnknown(
          data['price_basis_unit']!,
          _priceBasisUnitMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('currency_exp')) {
      context.handle(
        _currencyExpMeta,
        currencyExp.isAcceptableOrUnknown(
          data['currency_exp']!,
          _currencyExpMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currencyExpMeta);
    }
    if (data.containsKey('bought_at')) {
      context.handle(
        _boughtAtMeta,
        boughtAt.isAcceptableOrUnknown(data['bought_at']!, _boughtAtMeta),
      );
    } else if (isInserting) {
      context.missing(_boughtAtMeta);
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      canonicalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      aisleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aisle_id'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      pricePaidMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_paid_minor'],
      ),
      priceBasisValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_basis_value'],
      ),
      priceBasisUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_basis_unit'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      currencyExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}currency_exp'],
      )!,
      boughtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bought_at'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trip_id'],
      ),
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
    );
  }

  @override
  $HistoryEntriesTable createAlias(String alias) {
    return $HistoryEntriesTable(attachedDatabase, alias);
  }
}

class HistoryEntry extends DataClass implements Insertable<HistoryEntry> {
  final String id;
  final String houseId;
  final String canonicalKey;
  final String name;
  final String aisleId;
  final double? quantity;
  final String? unit;
  final int? pricePaidMinor;
  final double? priceBasisValue;
  final String? priceBasisUnit;
  final String currency;
  final int currencyExp;
  final int boughtAt;
  final String? tripId;
  final int seq;
  const HistoryEntry({
    required this.id,
    required this.houseId,
    required this.canonicalKey,
    required this.name,
    required this.aisleId,
    this.quantity,
    this.unit,
    this.pricePaidMinor,
    this.priceBasisValue,
    this.priceBasisUnit,
    required this.currency,
    required this.currencyExp,
    required this.boughtAt,
    this.tripId,
    required this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['house_id'] = Variable<String>(houseId);
    map['canonical_key'] = Variable<String>(canonicalKey);
    map['name'] = Variable<String>(name);
    map['aisle_id'] = Variable<String>(aisleId);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || pricePaidMinor != null) {
      map['price_paid_minor'] = Variable<int>(pricePaidMinor);
    }
    if (!nullToAbsent || priceBasisValue != null) {
      map['price_basis_value'] = Variable<double>(priceBasisValue);
    }
    if (!nullToAbsent || priceBasisUnit != null) {
      map['price_basis_unit'] = Variable<String>(priceBasisUnit);
    }
    map['currency'] = Variable<String>(currency);
    map['currency_exp'] = Variable<int>(currencyExp);
    map['bought_at'] = Variable<int>(boughtAt);
    if (!nullToAbsent || tripId != null) {
      map['trip_id'] = Variable<String>(tripId);
    }
    map['seq'] = Variable<int>(seq);
    return map;
  }

  HistoryEntriesCompanion toCompanion(bool nullToAbsent) {
    return HistoryEntriesCompanion(
      id: Value(id),
      houseId: Value(houseId),
      canonicalKey: Value(canonicalKey),
      name: Value(name),
      aisleId: Value(aisleId),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      pricePaidMinor: pricePaidMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(pricePaidMinor),
      priceBasisValue: priceBasisValue == null && nullToAbsent
          ? const Value.absent()
          : Value(priceBasisValue),
      priceBasisUnit: priceBasisUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(priceBasisUnit),
      currency: Value(currency),
      currencyExp: Value(currencyExp),
      boughtAt: Value(boughtAt),
      tripId: tripId == null && nullToAbsent
          ? const Value.absent()
          : Value(tripId),
      seq: Value(seq),
    );
  }

  factory HistoryEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryEntry(
      id: serializer.fromJson<String>(json['id']),
      houseId: serializer.fromJson<String>(json['houseId']),
      canonicalKey: serializer.fromJson<String>(json['canonicalKey']),
      name: serializer.fromJson<String>(json['name']),
      aisleId: serializer.fromJson<String>(json['aisleId']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      unit: serializer.fromJson<String?>(json['unit']),
      pricePaidMinor: serializer.fromJson<int?>(json['pricePaidMinor']),
      priceBasisValue: serializer.fromJson<double?>(json['priceBasisValue']),
      priceBasisUnit: serializer.fromJson<String?>(json['priceBasisUnit']),
      currency: serializer.fromJson<String>(json['currency']),
      currencyExp: serializer.fromJson<int>(json['currencyExp']),
      boughtAt: serializer.fromJson<int>(json['boughtAt']),
      tripId: serializer.fromJson<String?>(json['tripId']),
      seq: serializer.fromJson<int>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'houseId': serializer.toJson<String>(houseId),
      'canonicalKey': serializer.toJson<String>(canonicalKey),
      'name': serializer.toJson<String>(name),
      'aisleId': serializer.toJson<String>(aisleId),
      'quantity': serializer.toJson<double?>(quantity),
      'unit': serializer.toJson<String?>(unit),
      'pricePaidMinor': serializer.toJson<int?>(pricePaidMinor),
      'priceBasisValue': serializer.toJson<double?>(priceBasisValue),
      'priceBasisUnit': serializer.toJson<String?>(priceBasisUnit),
      'currency': serializer.toJson<String>(currency),
      'currencyExp': serializer.toJson<int>(currencyExp),
      'boughtAt': serializer.toJson<int>(boughtAt),
      'tripId': serializer.toJson<String?>(tripId),
      'seq': serializer.toJson<int>(seq),
    };
  }

  HistoryEntry copyWith({
    String? id,
    String? houseId,
    String? canonicalKey,
    String? name,
    String? aisleId,
    Value<double?> quantity = const Value.absent(),
    Value<String?> unit = const Value.absent(),
    Value<int?> pricePaidMinor = const Value.absent(),
    Value<double?> priceBasisValue = const Value.absent(),
    Value<String?> priceBasisUnit = const Value.absent(),
    String? currency,
    int? currencyExp,
    int? boughtAt,
    Value<String?> tripId = const Value.absent(),
    int? seq,
  }) => HistoryEntry(
    id: id ?? this.id,
    houseId: houseId ?? this.houseId,
    canonicalKey: canonicalKey ?? this.canonicalKey,
    name: name ?? this.name,
    aisleId: aisleId ?? this.aisleId,
    quantity: quantity.present ? quantity.value : this.quantity,
    unit: unit.present ? unit.value : this.unit,
    pricePaidMinor: pricePaidMinor.present
        ? pricePaidMinor.value
        : this.pricePaidMinor,
    priceBasisValue: priceBasisValue.present
        ? priceBasisValue.value
        : this.priceBasisValue,
    priceBasisUnit: priceBasisUnit.present
        ? priceBasisUnit.value
        : this.priceBasisUnit,
    currency: currency ?? this.currency,
    currencyExp: currencyExp ?? this.currencyExp,
    boughtAt: boughtAt ?? this.boughtAt,
    tripId: tripId.present ? tripId.value : this.tripId,
    seq: seq ?? this.seq,
  );
  HistoryEntry copyWithCompanion(HistoryEntriesCompanion data) {
    return HistoryEntry(
      id: data.id.present ? data.id.value : this.id,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
      name: data.name.present ? data.name.value : this.name,
      aisleId: data.aisleId.present ? data.aisleId.value : this.aisleId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      pricePaidMinor: data.pricePaidMinor.present
          ? data.pricePaidMinor.value
          : this.pricePaidMinor,
      priceBasisValue: data.priceBasisValue.present
          ? data.priceBasisValue.value
          : this.priceBasisValue,
      priceBasisUnit: data.priceBasisUnit.present
          ? data.priceBasisUnit.value
          : this.priceBasisUnit,
      currency: data.currency.present ? data.currency.value : this.currency,
      currencyExp: data.currencyExp.present
          ? data.currencyExp.value
          : this.currencyExp,
      boughtAt: data.boughtAt.present ? data.boughtAt.value : this.boughtAt,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryEntry(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('name: $name, ')
          ..write('aisleId: $aisleId, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('pricePaidMinor: $pricePaidMinor, ')
          ..write('priceBasisValue: $priceBasisValue, ')
          ..write('priceBasisUnit: $priceBasisUnit, ')
          ..write('currency: $currency, ')
          ..write('currencyExp: $currencyExp, ')
          ..write('boughtAt: $boughtAt, ')
          ..write('tripId: $tripId, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    houseId,
    canonicalKey,
    name,
    aisleId,
    quantity,
    unit,
    pricePaidMinor,
    priceBasisValue,
    priceBasisUnit,
    currency,
    currencyExp,
    boughtAt,
    tripId,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryEntry &&
          other.id == this.id &&
          other.houseId == this.houseId &&
          other.canonicalKey == this.canonicalKey &&
          other.name == this.name &&
          other.aisleId == this.aisleId &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.pricePaidMinor == this.pricePaidMinor &&
          other.priceBasisValue == this.priceBasisValue &&
          other.priceBasisUnit == this.priceBasisUnit &&
          other.currency == this.currency &&
          other.currencyExp == this.currencyExp &&
          other.boughtAt == this.boughtAt &&
          other.tripId == this.tripId &&
          other.seq == this.seq);
}

class HistoryEntriesCompanion extends UpdateCompanion<HistoryEntry> {
  final Value<String> id;
  final Value<String> houseId;
  final Value<String> canonicalKey;
  final Value<String> name;
  final Value<String> aisleId;
  final Value<double?> quantity;
  final Value<String?> unit;
  final Value<int?> pricePaidMinor;
  final Value<double?> priceBasisValue;
  final Value<String?> priceBasisUnit;
  final Value<String> currency;
  final Value<int> currencyExp;
  final Value<int> boughtAt;
  final Value<String?> tripId;
  final Value<int> seq;
  final Value<int> rowid;
  const HistoryEntriesCompanion({
    this.id = const Value.absent(),
    this.houseId = const Value.absent(),
    this.canonicalKey = const Value.absent(),
    this.name = const Value.absent(),
    this.aisleId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.pricePaidMinor = const Value.absent(),
    this.priceBasisValue = const Value.absent(),
    this.priceBasisUnit = const Value.absent(),
    this.currency = const Value.absent(),
    this.currencyExp = const Value.absent(),
    this.boughtAt = const Value.absent(),
    this.tripId = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryEntriesCompanion.insert({
    required String id,
    required String houseId,
    required String canonicalKey,
    required String name,
    required String aisleId,
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.pricePaidMinor = const Value.absent(),
    this.priceBasisValue = const Value.absent(),
    this.priceBasisUnit = const Value.absent(),
    required String currency,
    required int currencyExp,
    required int boughtAt,
    this.tripId = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       houseId = Value(houseId),
       canonicalKey = Value(canonicalKey),
       name = Value(name),
       aisleId = Value(aisleId),
       currency = Value(currency),
       currencyExp = Value(currencyExp),
       boughtAt = Value(boughtAt);
  static Insertable<HistoryEntry> custom({
    Expression<String>? id,
    Expression<String>? houseId,
    Expression<String>? canonicalKey,
    Expression<String>? name,
    Expression<String>? aisleId,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<int>? pricePaidMinor,
    Expression<double>? priceBasisValue,
    Expression<String>? priceBasisUnit,
    Expression<String>? currency,
    Expression<int>? currencyExp,
    Expression<int>? boughtAt,
    Expression<String>? tripId,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (houseId != null) 'house_id': houseId,
      if (canonicalKey != null) 'canonical_key': canonicalKey,
      if (name != null) 'name': name,
      if (aisleId != null) 'aisle_id': aisleId,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (pricePaidMinor != null) 'price_paid_minor': pricePaidMinor,
      if (priceBasisValue != null) 'price_basis_value': priceBasisValue,
      if (priceBasisUnit != null) 'price_basis_unit': priceBasisUnit,
      if (currency != null) 'currency': currency,
      if (currencyExp != null) 'currency_exp': currencyExp,
      if (boughtAt != null) 'bought_at': boughtAt,
      if (tripId != null) 'trip_id': tripId,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? houseId,
    Value<String>? canonicalKey,
    Value<String>? name,
    Value<String>? aisleId,
    Value<double?>? quantity,
    Value<String?>? unit,
    Value<int?>? pricePaidMinor,
    Value<double?>? priceBasisValue,
    Value<String?>? priceBasisUnit,
    Value<String>? currency,
    Value<int>? currencyExp,
    Value<int>? boughtAt,
    Value<String?>? tripId,
    Value<int>? seq,
    Value<int>? rowid,
  }) {
    return HistoryEntriesCompanion(
      id: id ?? this.id,
      houseId: houseId ?? this.houseId,
      canonicalKey: canonicalKey ?? this.canonicalKey,
      name: name ?? this.name,
      aisleId: aisleId ?? this.aisleId,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      pricePaidMinor: pricePaidMinor ?? this.pricePaidMinor,
      priceBasisValue: priceBasisValue ?? this.priceBasisValue,
      priceBasisUnit: priceBasisUnit ?? this.priceBasisUnit,
      currency: currency ?? this.currency,
      currencyExp: currencyExp ?? this.currencyExp,
      boughtAt: boughtAt ?? this.boughtAt,
      tripId: tripId ?? this.tripId,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (aisleId.present) {
      map['aisle_id'] = Variable<String>(aisleId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (pricePaidMinor.present) {
      map['price_paid_minor'] = Variable<int>(pricePaidMinor.value);
    }
    if (priceBasisValue.present) {
      map['price_basis_value'] = Variable<double>(priceBasisValue.value);
    }
    if (priceBasisUnit.present) {
      map['price_basis_unit'] = Variable<String>(priceBasisUnit.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (currencyExp.present) {
      map['currency_exp'] = Variable<int>(currencyExp.value);
    }
    if (boughtAt.present) {
      map['bought_at'] = Variable<int>(boughtAt.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<String>(tripId.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryEntriesCompanion(')
          ..write('id: $id, ')
          ..write('houseId: $houseId, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('name: $name, ')
          ..write('aisleId: $aisleId, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('pricePaidMinor: $pricePaidMinor, ')
          ..write('priceBasisValue: $priceBasisValue, ')
          ..write('priceBasisUnit: $priceBasisUnit, ')
          ..write('currency: $currency, ')
          ..write('currencyExp: $currencyExp, ')
          ..write('boughtAt: $boughtAt, ')
          ..write('tripId: $tripId, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemPrefsTable extends ItemPrefs
    with TableInfo<$ItemPrefsTable, ItemPref> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemPrefsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalKeyMeta = const VerificationMeta(
    'canonicalKey',
  );
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
    'canonical_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _preferredBrandMeta = const VerificationMeta(
    'preferredBrand',
  );
  @override
  late final GeneratedColumn<String> preferredBrand = GeneratedColumn<String>(
    'preferred_brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _altDismissedAtMeta = const VerificationMeta(
    'altDismissedAt',
  );
  @override
  late final GeneratedColumn<int> altDismissedAt = GeneratedColumn<int>(
    'alt_dismissed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restockSnoozedUntilMeta =
      const VerificationMeta('restockSnoozedUntil');
  @override
  late final GeneratedColumn<int> restockSnoozedUntil = GeneratedColumn<int>(
    'restock_snoozed_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    houseId,
    canonicalKey,
    preferredBrand,
    altDismissedAt,
    restockSnoozedUntil,
    seq,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_prefs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemPref> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('canonical_key')) {
      context.handle(
        _canonicalKeyMeta,
        canonicalKey.isAcceptableOrUnknown(
          data['canonical_key']!,
          _canonicalKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalKeyMeta);
    }
    if (data.containsKey('preferred_brand')) {
      context.handle(
        _preferredBrandMeta,
        preferredBrand.isAcceptableOrUnknown(
          data['preferred_brand']!,
          _preferredBrandMeta,
        ),
      );
    }
    if (data.containsKey('alt_dismissed_at')) {
      context.handle(
        _altDismissedAtMeta,
        altDismissedAt.isAcceptableOrUnknown(
          data['alt_dismissed_at']!,
          _altDismissedAtMeta,
        ),
      );
    }
    if (data.containsKey('restock_snoozed_until')) {
      context.handle(
        _restockSnoozedUntilMeta,
        restockSnoozedUntil.isAcceptableOrUnknown(
          data['restock_snoozed_until']!,
          _restockSnoozedUntilMeta,
        ),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {houseId, canonicalKey};
  @override
  ItemPref map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemPref(
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      canonicalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_key'],
      )!,
      preferredBrand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_brand'],
      ),
      altDismissedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alt_dismissed_at'],
      ),
      restockSnoozedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}restock_snoozed_until'],
      ),
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ItemPrefsTable createAlias(String alias) {
    return $ItemPrefsTable(attachedDatabase, alias);
  }
}

class ItemPref extends DataClass implements Insertable<ItemPref> {
  final String houseId;
  final String canonicalKey;
  final String? preferredBrand;
  final int? altDismissedAt;
  final int? restockSnoozedUntil;
  final int seq;
  final int updatedAt;
  const ItemPref({
    required this.houseId,
    required this.canonicalKey,
    this.preferredBrand,
    this.altDismissedAt,
    this.restockSnoozedUntil,
    required this.seq,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['house_id'] = Variable<String>(houseId);
    map['canonical_key'] = Variable<String>(canonicalKey);
    if (!nullToAbsent || preferredBrand != null) {
      map['preferred_brand'] = Variable<String>(preferredBrand);
    }
    if (!nullToAbsent || altDismissedAt != null) {
      map['alt_dismissed_at'] = Variable<int>(altDismissedAt);
    }
    if (!nullToAbsent || restockSnoozedUntil != null) {
      map['restock_snoozed_until'] = Variable<int>(restockSnoozedUntil);
    }
    map['seq'] = Variable<int>(seq);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ItemPrefsCompanion toCompanion(bool nullToAbsent) {
    return ItemPrefsCompanion(
      houseId: Value(houseId),
      canonicalKey: Value(canonicalKey),
      preferredBrand: preferredBrand == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredBrand),
      altDismissedAt: altDismissedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(altDismissedAt),
      restockSnoozedUntil: restockSnoozedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(restockSnoozedUntil),
      seq: Value(seq),
      updatedAt: Value(updatedAt),
    );
  }

  factory ItemPref.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemPref(
      houseId: serializer.fromJson<String>(json['houseId']),
      canonicalKey: serializer.fromJson<String>(json['canonicalKey']),
      preferredBrand: serializer.fromJson<String?>(json['preferredBrand']),
      altDismissedAt: serializer.fromJson<int?>(json['altDismissedAt']),
      restockSnoozedUntil: serializer.fromJson<int?>(
        json['restockSnoozedUntil'],
      ),
      seq: serializer.fromJson<int>(json['seq']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'houseId': serializer.toJson<String>(houseId),
      'canonicalKey': serializer.toJson<String>(canonicalKey),
      'preferredBrand': serializer.toJson<String?>(preferredBrand),
      'altDismissedAt': serializer.toJson<int?>(altDismissedAt),
      'restockSnoozedUntil': serializer.toJson<int?>(restockSnoozedUntil),
      'seq': serializer.toJson<int>(seq),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ItemPref copyWith({
    String? houseId,
    String? canonicalKey,
    Value<String?> preferredBrand = const Value.absent(),
    Value<int?> altDismissedAt = const Value.absent(),
    Value<int?> restockSnoozedUntil = const Value.absent(),
    int? seq,
    int? updatedAt,
  }) => ItemPref(
    houseId: houseId ?? this.houseId,
    canonicalKey: canonicalKey ?? this.canonicalKey,
    preferredBrand: preferredBrand.present
        ? preferredBrand.value
        : this.preferredBrand,
    altDismissedAt: altDismissedAt.present
        ? altDismissedAt.value
        : this.altDismissedAt,
    restockSnoozedUntil: restockSnoozedUntil.present
        ? restockSnoozedUntil.value
        : this.restockSnoozedUntil,
    seq: seq ?? this.seq,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ItemPref copyWithCompanion(ItemPrefsCompanion data) {
    return ItemPref(
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
      preferredBrand: data.preferredBrand.present
          ? data.preferredBrand.value
          : this.preferredBrand,
      altDismissedAt: data.altDismissedAt.present
          ? data.altDismissedAt.value
          : this.altDismissedAt,
      restockSnoozedUntil: data.restockSnoozedUntil.present
          ? data.restockSnoozedUntil.value
          : this.restockSnoozedUntil,
      seq: data.seq.present ? data.seq.value : this.seq,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemPref(')
          ..write('houseId: $houseId, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('preferredBrand: $preferredBrand, ')
          ..write('altDismissedAt: $altDismissedAt, ')
          ..write('restockSnoozedUntil: $restockSnoozedUntil, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    houseId,
    canonicalKey,
    preferredBrand,
    altDismissedAt,
    restockSnoozedUntil,
    seq,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemPref &&
          other.houseId == this.houseId &&
          other.canonicalKey == this.canonicalKey &&
          other.preferredBrand == this.preferredBrand &&
          other.altDismissedAt == this.altDismissedAt &&
          other.restockSnoozedUntil == this.restockSnoozedUntil &&
          other.seq == this.seq &&
          other.updatedAt == this.updatedAt);
}

class ItemPrefsCompanion extends UpdateCompanion<ItemPref> {
  final Value<String> houseId;
  final Value<String> canonicalKey;
  final Value<String?> preferredBrand;
  final Value<int?> altDismissedAt;
  final Value<int?> restockSnoozedUntil;
  final Value<int> seq;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ItemPrefsCompanion({
    this.houseId = const Value.absent(),
    this.canonicalKey = const Value.absent(),
    this.preferredBrand = const Value.absent(),
    this.altDismissedAt = const Value.absent(),
    this.restockSnoozedUntil = const Value.absent(),
    this.seq = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemPrefsCompanion.insert({
    required String houseId,
    required String canonicalKey,
    this.preferredBrand = const Value.absent(),
    this.altDismissedAt = const Value.absent(),
    this.restockSnoozedUntil = const Value.absent(),
    this.seq = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : houseId = Value(houseId),
       canonicalKey = Value(canonicalKey),
       updatedAt = Value(updatedAt);
  static Insertable<ItemPref> custom({
    Expression<String>? houseId,
    Expression<String>? canonicalKey,
    Expression<String>? preferredBrand,
    Expression<int>? altDismissedAt,
    Expression<int>? restockSnoozedUntil,
    Expression<int>? seq,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (houseId != null) 'house_id': houseId,
      if (canonicalKey != null) 'canonical_key': canonicalKey,
      if (preferredBrand != null) 'preferred_brand': preferredBrand,
      if (altDismissedAt != null) 'alt_dismissed_at': altDismissedAt,
      if (restockSnoozedUntil != null)
        'restock_snoozed_until': restockSnoozedUntil,
      if (seq != null) 'seq': seq,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemPrefsCompanion copyWith({
    Value<String>? houseId,
    Value<String>? canonicalKey,
    Value<String?>? preferredBrand,
    Value<int?>? altDismissedAt,
    Value<int?>? restockSnoozedUntil,
    Value<int>? seq,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ItemPrefsCompanion(
      houseId: houseId ?? this.houseId,
      canonicalKey: canonicalKey ?? this.canonicalKey,
      preferredBrand: preferredBrand ?? this.preferredBrand,
      altDismissedAt: altDismissedAt ?? this.altDismissedAt,
      restockSnoozedUntil: restockSnoozedUntil ?? this.restockSnoozedUntil,
      seq: seq ?? this.seq,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
    }
    if (preferredBrand.present) {
      map['preferred_brand'] = Variable<String>(preferredBrand.value);
    }
    if (altDismissedAt.present) {
      map['alt_dismissed_at'] = Variable<int>(altDismissedAt.value);
    }
    if (restockSnoozedUntil.present) {
      map['restock_snoozed_until'] = Variable<int>(restockSnoozedUntil.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemPrefsCompanion(')
          ..write('houseId: $houseId, ')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('preferredBrand: $preferredBrand, ')
          ..write('altDismissedAt: $altDismissedAt, ')
          ..write('restockSnoozedUntil: $restockSnoozedUntil, ')
          ..write('seq: $seq, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingOpsTable extends PendingOps
    with TableInfo<$PendingOpsTable, PendingOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mutationIdMeta = const VerificationMeta(
    'mutationId',
  );
  @override
  late final GeneratedColumn<String> mutationId = GeneratedColumn<String>(
    'mutation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>(
    'hlc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mutationId,
    houseId,
    type,
    hlc,
    dataJson,
    createdAt,
    attempts,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingOp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mutation_id')) {
      context.handle(
        _mutationIdMeta,
        mutationId.isAcceptableOrUnknown(data['mutation_id']!, _mutationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mutationIdMeta);
    }
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(
        _hlcMeta,
        hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta),
      );
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PendingOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingOp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mutationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mutation_id'],
      )!,
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      hlc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hlc'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
    );
  }

  @override
  $PendingOpsTable createAlias(String alias) {
    return $PendingOpsTable(attachedDatabase, alias);
  }
}

class PendingOp extends DataClass implements Insertable<PendingOp> {
  final int id;
  final String mutationId;
  final String houseId;
  final String type;
  final String hlc;
  final String dataJson;
  final int createdAt;
  final int attempts;
  const PendingOp({
    required this.id,
    required this.mutationId,
    required this.houseId,
    required this.type,
    required this.hlc,
    required this.dataJson,
    required this.createdAt,
    required this.attempts,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['mutation_id'] = Variable<String>(mutationId);
    map['house_id'] = Variable<String>(houseId);
    map['type'] = Variable<String>(type);
    map['hlc'] = Variable<String>(hlc);
    map['data_json'] = Variable<String>(dataJson);
    map['created_at'] = Variable<int>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    return map;
  }

  PendingOpsCompanion toCompanion(bool nullToAbsent) {
    return PendingOpsCompanion(
      id: Value(id),
      mutationId: Value(mutationId),
      houseId: Value(houseId),
      type: Value(type),
      hlc: Value(hlc),
      dataJson: Value(dataJson),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
    );
  }

  factory PendingOp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingOp(
      id: serializer.fromJson<int>(json['id']),
      mutationId: serializer.fromJson<String>(json['mutationId']),
      houseId: serializer.fromJson<String>(json['houseId']),
      type: serializer.fromJson<String>(json['type']),
      hlc: serializer.fromJson<String>(json['hlc']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mutationId': serializer.toJson<String>(mutationId),
      'houseId': serializer.toJson<String>(houseId),
      'type': serializer.toJson<String>(type),
      'hlc': serializer.toJson<String>(hlc),
      'dataJson': serializer.toJson<String>(dataJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
    };
  }

  PendingOp copyWith({
    int? id,
    String? mutationId,
    String? houseId,
    String? type,
    String? hlc,
    String? dataJson,
    int? createdAt,
    int? attempts,
  }) => PendingOp(
    id: id ?? this.id,
    mutationId: mutationId ?? this.mutationId,
    houseId: houseId ?? this.houseId,
    type: type ?? this.type,
    hlc: hlc ?? this.hlc,
    dataJson: dataJson ?? this.dataJson,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
  );
  PendingOp copyWithCompanion(PendingOpsCompanion data) {
    return PendingOp(
      id: data.id.present ? data.id.value : this.id,
      mutationId: data.mutationId.present
          ? data.mutationId.value
          : this.mutationId,
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      type: data.type.present ? data.type.value : this.type,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingOp(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('houseId: $houseId, ')
          ..write('type: $type, ')
          ..write('hlc: $hlc, ')
          ..write('dataJson: $dataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mutationId,
    houseId,
    type,
    hlc,
    dataJson,
    createdAt,
    attempts,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingOp &&
          other.id == this.id &&
          other.mutationId == this.mutationId &&
          other.houseId == this.houseId &&
          other.type == this.type &&
          other.hlc == this.hlc &&
          other.dataJson == this.dataJson &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts);
}

class PendingOpsCompanion extends UpdateCompanion<PendingOp> {
  final Value<int> id;
  final Value<String> mutationId;
  final Value<String> houseId;
  final Value<String> type;
  final Value<String> hlc;
  final Value<String> dataJson;
  final Value<int> createdAt;
  final Value<int> attempts;
  const PendingOpsCompanion({
    this.id = const Value.absent(),
    this.mutationId = const Value.absent(),
    this.houseId = const Value.absent(),
    this.type = const Value.absent(),
    this.hlc = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
  });
  PendingOpsCompanion.insert({
    this.id = const Value.absent(),
    required String mutationId,
    required String houseId,
    required String type,
    required String hlc,
    required String dataJson,
    required int createdAt,
    this.attempts = const Value.absent(),
  }) : mutationId = Value(mutationId),
       houseId = Value(houseId),
       type = Value(type),
       hlc = Value(hlc),
       dataJson = Value(dataJson),
       createdAt = Value(createdAt);
  static Insertable<PendingOp> custom({
    Expression<int>? id,
    Expression<String>? mutationId,
    Expression<String>? houseId,
    Expression<String>? type,
    Expression<String>? hlc,
    Expression<String>? dataJson,
    Expression<int>? createdAt,
    Expression<int>? attempts,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mutationId != null) 'mutation_id': mutationId,
      if (houseId != null) 'house_id': houseId,
      if (type != null) 'type': type,
      if (hlc != null) 'hlc': hlc,
      if (dataJson != null) 'data_json': dataJson,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
    });
  }

  PendingOpsCompanion copyWith({
    Value<int>? id,
    Value<String>? mutationId,
    Value<String>? houseId,
    Value<String>? type,
    Value<String>? hlc,
    Value<String>? dataJson,
    Value<int>? createdAt,
    Value<int>? attempts,
  }) {
    return PendingOpsCompanion(
      id: id ?? this.id,
      mutationId: mutationId ?? this.mutationId,
      houseId: houseId ?? this.houseId,
      type: type ?? this.type,
      hlc: hlc ?? this.hlc,
      dataJson: dataJson ?? this.dataJson,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mutationId.present) {
      map['mutation_id'] = Variable<String>(mutationId.value);
    }
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingOpsCompanion(')
          ..write('id: $id, ')
          ..write('mutationId: $mutationId, ')
          ..write('houseId: $houseId, ')
          ..write('type: $type, ')
          ..write('hlc: $hlc, ')
          ..write('dataJson: $dataJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts')
          ..write(')'))
        .toString();
  }
}

class $SyncStatesTable extends SyncStates
    with TableInfo<$SyncStatesTable, SyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _houseIdMeta = const VerificationMeta(
    'houseId',
  );
  @override
  late final GeneratedColumn<String> houseId = GeneratedColumn<String>(
    'house_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<String> cursor = GeneratedColumn<String>(
    'cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<int> lastSyncedAt = GeneratedColumn<int>(
    'last_synced_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<int> schemaVersion = GeneratedColumn<int>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    houseId,
    cursor,
    lastSyncedAt,
    schemaVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('house_id')) {
      context.handle(
        _houseIdMeta,
        houseId.isAcceptableOrUnknown(data['house_id']!, _houseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_houseIdMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {houseId};
  @override
  SyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncState(
      houseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}house_id'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cursor'],
      ),
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_synced_at'],
      ),
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schema_version'],
      )!,
    );
  }

  @override
  $SyncStatesTable createAlias(String alias) {
    return $SyncStatesTable(attachedDatabase, alias);
  }
}

class SyncState extends DataClass implements Insertable<SyncState> {
  final String houseId;
  final String? cursor;
  final int? lastSyncedAt;
  final int schemaVersion;
  const SyncState({
    required this.houseId,
    this.cursor,
    this.lastSyncedAt,
    required this.schemaVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['house_id'] = Variable<String>(houseId);
    if (!nullToAbsent || cursor != null) {
      map['cursor'] = Variable<String>(cursor);
    }
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<int>(lastSyncedAt);
    }
    map['schema_version'] = Variable<int>(schemaVersion);
    return map;
  }

  SyncStatesCompanion toCompanion(bool nullToAbsent) {
    return SyncStatesCompanion(
      houseId: Value(houseId),
      cursor: cursor == null && nullToAbsent
          ? const Value.absent()
          : Value(cursor),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      schemaVersion: Value(schemaVersion),
    );
  }

  factory SyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncState(
      houseId: serializer.fromJson<String>(json['houseId']),
      cursor: serializer.fromJson<String?>(json['cursor']),
      lastSyncedAt: serializer.fromJson<int?>(json['lastSyncedAt']),
      schemaVersion: serializer.fromJson<int>(json['schemaVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'houseId': serializer.toJson<String>(houseId),
      'cursor': serializer.toJson<String?>(cursor),
      'lastSyncedAt': serializer.toJson<int?>(lastSyncedAt),
      'schemaVersion': serializer.toJson<int>(schemaVersion),
    };
  }

  SyncState copyWith({
    String? houseId,
    Value<String?> cursor = const Value.absent(),
    Value<int?> lastSyncedAt = const Value.absent(),
    int? schemaVersion,
  }) => SyncState(
    houseId: houseId ?? this.houseId,
    cursor: cursor.present ? cursor.value : this.cursor,
    lastSyncedAt: lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
    schemaVersion: schemaVersion ?? this.schemaVersion,
  );
  SyncState copyWithCompanion(SyncStatesCompanion data) {
    return SyncState(
      houseId: data.houseId.present ? data.houseId.value : this.houseId,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncState(')
          ..write('houseId: $houseId, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('schemaVersion: $schemaVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(houseId, cursor, lastSyncedAt, schemaVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncState &&
          other.houseId == this.houseId &&
          other.cursor == this.cursor &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.schemaVersion == this.schemaVersion);
}

class SyncStatesCompanion extends UpdateCompanion<SyncState> {
  final Value<String> houseId;
  final Value<String?> cursor;
  final Value<int?> lastSyncedAt;
  final Value<int> schemaVersion;
  final Value<int> rowid;
  const SyncStatesCompanion({
    this.houseId = const Value.absent(),
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStatesCompanion.insert({
    required String houseId,
    this.cursor = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : houseId = Value(houseId);
  static Insertable<SyncState> custom({
    Expression<String>? houseId,
    Expression<String>? cursor,
    Expression<int>? lastSyncedAt,
    Expression<int>? schemaVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (houseId != null) 'house_id': houseId,
      if (cursor != null) 'cursor': cursor,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStatesCompanion copyWith({
    Value<String>? houseId,
    Value<String?>? cursor,
    Value<int?>? lastSyncedAt,
    Value<int>? schemaVersion,
    Value<int>? rowid,
  }) {
    return SyncStatesCompanion(
      houseId: houseId ?? this.houseId,
      cursor: cursor ?? this.cursor,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (houseId.present) {
      map['house_id'] = Variable<String>(houseId.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<String>(cursor.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<int>(lastSyncedAt.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<int>(schemaVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStatesCompanion(')
          ..write('houseId: $houseId, ')
          ..write('cursor: $cursor, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSettingsTable extends LocalSettings
    with TableInfo<$LocalSettingsTable, LocalSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  LocalSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSetting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $LocalSettingsTable createAlias(String alias) {
    return $LocalSettingsTable(attachedDatabase, alias);
  }
}

class LocalSetting extends DataClass implements Insertable<LocalSetting> {
  final String key;
  final String value;
  const LocalSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  LocalSettingsCompanion toCompanion(bool nullToAbsent) {
    return LocalSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory LocalSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSetting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  LocalSetting copyWith({String? key, String? value}) =>
      LocalSetting(key: key ?? this.key, value: value ?? this.value);
  LocalSetting copyWithCompanion(LocalSettingsCompanion data) {
    return LocalSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSetting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class LocalSettingsCompanion extends UpdateCompanion<LocalSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const LocalSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalSetting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return LocalSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SeedCatalogEntriesTable extends SeedCatalogEntries
    with TableInfo<$SeedCatalogEntriesTable, SeedCatalogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeedCatalogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _canonicalKeyMeta = const VerificationMeta(
    'canonicalKey',
  );
  @override
  late final GeneratedColumn<String> canonicalKey = GeneratedColumn<String>(
    'canonical_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameLowerMeta = const VerificationMeta(
    'nameLower',
  );
  @override
  late final GeneratedColumn<String> nameLower = GeneratedColumn<String>(
    'name_lower',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aisleIdMeta = const VerificationMeta(
    'aisleId',
  );
  @override
  late final GeneratedColumn<String> aisleId = GeneratedColumn<String>(
    'aisle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    canonicalKey,
    nameEn,
    nameLower,
    aisleId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seed_catalog_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeedCatalogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('canonical_key')) {
      context.handle(
        _canonicalKeyMeta,
        canonicalKey.isAcceptableOrUnknown(
          data['canonical_key']!,
          _canonicalKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalKeyMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_lower')) {
      context.handle(
        _nameLowerMeta,
        nameLower.isAcceptableOrUnknown(data['name_lower']!, _nameLowerMeta),
      );
    } else if (isInserting) {
      context.missing(_nameLowerMeta);
    }
    if (data.containsKey('aisle_id')) {
      context.handle(
        _aisleIdMeta,
        aisleId.isAcceptableOrUnknown(data['aisle_id']!, _aisleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_aisleIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {canonicalKey};
  @override
  SeedCatalogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeedCatalogEntry(
      canonicalKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_key'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameLower: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_lower'],
      )!,
      aisleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aisle_id'],
      )!,
    );
  }

  @override
  $SeedCatalogEntriesTable createAlias(String alias) {
    return $SeedCatalogEntriesTable(attachedDatabase, alias);
  }
}

class SeedCatalogEntry extends DataClass
    implements Insertable<SeedCatalogEntry> {
  final String canonicalKey;
  final String nameEn;
  final String nameLower;
  final String aisleId;
  const SeedCatalogEntry({
    required this.canonicalKey,
    required this.nameEn,
    required this.nameLower,
    required this.aisleId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['canonical_key'] = Variable<String>(canonicalKey);
    map['name_en'] = Variable<String>(nameEn);
    map['name_lower'] = Variable<String>(nameLower);
    map['aisle_id'] = Variable<String>(aisleId);
    return map;
  }

  SeedCatalogEntriesCompanion toCompanion(bool nullToAbsent) {
    return SeedCatalogEntriesCompanion(
      canonicalKey: Value(canonicalKey),
      nameEn: Value(nameEn),
      nameLower: Value(nameLower),
      aisleId: Value(aisleId),
    );
  }

  factory SeedCatalogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeedCatalogEntry(
      canonicalKey: serializer.fromJson<String>(json['canonicalKey']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      nameLower: serializer.fromJson<String>(json['nameLower']),
      aisleId: serializer.fromJson<String>(json['aisleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'canonicalKey': serializer.toJson<String>(canonicalKey),
      'nameEn': serializer.toJson<String>(nameEn),
      'nameLower': serializer.toJson<String>(nameLower),
      'aisleId': serializer.toJson<String>(aisleId),
    };
  }

  SeedCatalogEntry copyWith({
    String? canonicalKey,
    String? nameEn,
    String? nameLower,
    String? aisleId,
  }) => SeedCatalogEntry(
    canonicalKey: canonicalKey ?? this.canonicalKey,
    nameEn: nameEn ?? this.nameEn,
    nameLower: nameLower ?? this.nameLower,
    aisleId: aisleId ?? this.aisleId,
  );
  SeedCatalogEntry copyWithCompanion(SeedCatalogEntriesCompanion data) {
    return SeedCatalogEntry(
      canonicalKey: data.canonicalKey.present
          ? data.canonicalKey.value
          : this.canonicalKey,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameLower: data.nameLower.present ? data.nameLower.value : this.nameLower,
      aisleId: data.aisleId.present ? data.aisleId.value : this.aisleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeedCatalogEntry(')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameLower: $nameLower, ')
          ..write('aisleId: $aisleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(canonicalKey, nameEn, nameLower, aisleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeedCatalogEntry &&
          other.canonicalKey == this.canonicalKey &&
          other.nameEn == this.nameEn &&
          other.nameLower == this.nameLower &&
          other.aisleId == this.aisleId);
}

class SeedCatalogEntriesCompanion extends UpdateCompanion<SeedCatalogEntry> {
  final Value<String> canonicalKey;
  final Value<String> nameEn;
  final Value<String> nameLower;
  final Value<String> aisleId;
  final Value<int> rowid;
  const SeedCatalogEntriesCompanion({
    this.canonicalKey = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameLower = const Value.absent(),
    this.aisleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeedCatalogEntriesCompanion.insert({
    required String canonicalKey,
    required String nameEn,
    required String nameLower,
    required String aisleId,
    this.rowid = const Value.absent(),
  }) : canonicalKey = Value(canonicalKey),
       nameEn = Value(nameEn),
       nameLower = Value(nameLower),
       aisleId = Value(aisleId);
  static Insertable<SeedCatalogEntry> custom({
    Expression<String>? canonicalKey,
    Expression<String>? nameEn,
    Expression<String>? nameLower,
    Expression<String>? aisleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (canonicalKey != null) 'canonical_key': canonicalKey,
      if (nameEn != null) 'name_en': nameEn,
      if (nameLower != null) 'name_lower': nameLower,
      if (aisleId != null) 'aisle_id': aisleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeedCatalogEntriesCompanion copyWith({
    Value<String>? canonicalKey,
    Value<String>? nameEn,
    Value<String>? nameLower,
    Value<String>? aisleId,
    Value<int>? rowid,
  }) {
    return SeedCatalogEntriesCompanion(
      canonicalKey: canonicalKey ?? this.canonicalKey,
      nameEn: nameEn ?? this.nameEn,
      nameLower: nameLower ?? this.nameLower,
      aisleId: aisleId ?? this.aisleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (canonicalKey.present) {
      map['canonical_key'] = Variable<String>(canonicalKey.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameLower.present) {
      map['name_lower'] = Variable<String>(nameLower.value);
    }
    if (aisleId.present) {
      map['aisle_id'] = Variable<String>(aisleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SeedCatalogEntriesCompanion(')
          ..write('canonicalKey: $canonicalKey, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameLower: $nameLower, ')
          ..write('aisleId: $aisleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StarterCatalogEntriesTable extends StarterCatalogEntries
    with TableInfo<$StarterCatalogEntriesTable, StarterCatalogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StarterCatalogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [country, language, json, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'starter_catalog_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<StarterCatalogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {country, language};
  @override
  StarterCatalogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StarterCatalogEntry(
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $StarterCatalogEntriesTable createAlias(String alias) {
    return $StarterCatalogEntriesTable(attachedDatabase, alias);
  }
}

class StarterCatalogEntry extends DataClass
    implements Insertable<StarterCatalogEntry> {
  final String country;
  final String language;
  final String json;
  final int updatedAt;
  const StarterCatalogEntry({
    required this.country,
    required this.language,
    required this.json,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['country'] = Variable<String>(country);
    map['language'] = Variable<String>(language);
    map['json'] = Variable<String>(json);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  StarterCatalogEntriesCompanion toCompanion(bool nullToAbsent) {
    return StarterCatalogEntriesCompanion(
      country: Value(country),
      language: Value(language),
      json: Value(json),
      updatedAt: Value(updatedAt),
    );
  }

  factory StarterCatalogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StarterCatalogEntry(
      country: serializer.fromJson<String>(json['country']),
      language: serializer.fromJson<String>(json['language']),
      json: serializer.fromJson<String>(json['json']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'country': serializer.toJson<String>(country),
      'language': serializer.toJson<String>(language),
      'json': serializer.toJson<String>(json),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  StarterCatalogEntry copyWith({
    String? country,
    String? language,
    String? json,
    int? updatedAt,
  }) => StarterCatalogEntry(
    country: country ?? this.country,
    language: language ?? this.language,
    json: json ?? this.json,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  StarterCatalogEntry copyWithCompanion(StarterCatalogEntriesCompanion data) {
    return StarterCatalogEntry(
      country: data.country.present ? data.country.value : this.country,
      language: data.language.present ? data.language.value : this.language,
      json: data.json.present ? data.json.value : this.json,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StarterCatalogEntry(')
          ..write('country: $country, ')
          ..write('language: $language, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(country, language, json, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StarterCatalogEntry &&
          other.country == this.country &&
          other.language == this.language &&
          other.json == this.json &&
          other.updatedAt == this.updatedAt);
}

class StarterCatalogEntriesCompanion
    extends UpdateCompanion<StarterCatalogEntry> {
  final Value<String> country;
  final Value<String> language;
  final Value<String> json;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const StarterCatalogEntriesCompanion({
    this.country = const Value.absent(),
    this.language = const Value.absent(),
    this.json = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StarterCatalogEntriesCompanion.insert({
    required String country,
    required String language,
    required String json,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : country = Value(country),
       language = Value(language),
       json = Value(json),
       updatedAt = Value(updatedAt);
  static Insertable<StarterCatalogEntry> custom({
    Expression<String>? country,
    Expression<String>? language,
    Expression<String>? json,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (country != null) 'country': country,
      if (language != null) 'language': language,
      if (json != null) 'json': json,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StarterCatalogEntriesCompanion copyWith({
    Value<String>? country,
    Value<String>? language,
    Value<String>? json,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return StarterCatalogEntriesCompanion(
      country: country ?? this.country,
      language: language ?? this.language,
      json: json ?? this.json,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StarterCatalogEntriesCompanion(')
          ..write('country: $country, ')
          ..write('language: $language, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuggestCacheEntriesTable extends SuggestCacheEntries
    with TableInfo<$SuggestCacheEntriesTable, SuggestCacheEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestCacheEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, json, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggest_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SuggestCacheEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SuggestCacheEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SuggestCacheEntry(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SuggestCacheEntriesTable createAlias(String alias) {
    return $SuggestCacheEntriesTable(attachedDatabase, alias);
  }
}

class SuggestCacheEntry extends DataClass
    implements Insertable<SuggestCacheEntry> {
  final String key;
  final String json;
  final int updatedAt;
  const SuggestCacheEntry({
    required this.key,
    required this.json,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['json'] = Variable<String>(json);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  SuggestCacheEntriesCompanion toCompanion(bool nullToAbsent) {
    return SuggestCacheEntriesCompanion(
      key: Value(key),
      json: Value(json),
      updatedAt: Value(updatedAt),
    );
  }

  factory SuggestCacheEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SuggestCacheEntry(
      key: serializer.fromJson<String>(json['key']),
      json: serializer.fromJson<String>(json['json']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'json': serializer.toJson<String>(json),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  SuggestCacheEntry copyWith({String? key, String? json, int? updatedAt}) =>
      SuggestCacheEntry(
        key: key ?? this.key,
        json: json ?? this.json,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  SuggestCacheEntry copyWithCompanion(SuggestCacheEntriesCompanion data) {
    return SuggestCacheEntry(
      key: data.key.present ? data.key.value : this.key,
      json: data.json.present ? data.json.value : this.json,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SuggestCacheEntry(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, json, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SuggestCacheEntry &&
          other.key == this.key &&
          other.json == this.json &&
          other.updatedAt == this.updatedAt);
}

class SuggestCacheEntriesCompanion extends UpdateCompanion<SuggestCacheEntry> {
  final Value<String> key;
  final Value<String> json;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const SuggestCacheEntriesCompanion({
    this.key = const Value.absent(),
    this.json = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestCacheEntriesCompanion.insert({
    required String key,
    required String json,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       json = Value(json),
       updatedAt = Value(updatedAt);
  static Insertable<SuggestCacheEntry> custom({
    Expression<String>? key,
    Expression<String>? json,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (json != null) 'json': json,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestCacheEntriesCompanion copyWith({
    Value<String>? key,
    Value<String>? json,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return SuggestCacheEntriesCompanion(
      key: key ?? this.key,
      json: json ?? this.json,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuggestCacheEntriesCompanion(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $HousesTable houses = $HousesTable(this);
  late final $MembersTable members = $MembersTable(this);
  late final $ListsTable lists = $ListsTable(this);
  late final $StoresTable stores = $StoresTable(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $HistoryEntriesTable historyEntries = $HistoryEntriesTable(this);
  late final $ItemPrefsTable itemPrefs = $ItemPrefsTable(this);
  late final $PendingOpsTable pendingOps = $PendingOpsTable(this);
  late final $SyncStatesTable syncStates = $SyncStatesTable(this);
  late final $LocalSettingsTable localSettings = $LocalSettingsTable(this);
  late final $SeedCatalogEntriesTable seedCatalogEntries =
      $SeedCatalogEntriesTable(this);
  late final $StarterCatalogEntriesTable starterCatalogEntries =
      $StarterCatalogEntriesTable(this);
  late final $SuggestCacheEntriesTable suggestCacheEntries =
      $SuggestCacheEntriesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    houses,
    members,
    lists,
    stores,
    items,
    trips,
    historyEntries,
    itemPrefs,
    pendingOps,
    syncStates,
    localSettings,
    seedCatalogEntries,
    starterCatalogEntries,
    suggestCacheEntries,
  ];
}

typedef $$HousesTableCreateCompanionBuilder = HousesCompanion Function({
  required String id,
  required String name,
  required String ownerId,
  required String countryCode,
  required int cityGeonameId,
  required String cityName,
  required String currency,
  required int currencyExp,
  required String language,
  required String timezone,
  Value<String> profileJson,
  Value<String> dietJson,
  Value<String> settingsJson,
  Value<int> aiBudgetUsdMicros,
  Value<String> aiState,
  Value<int> seq,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$HousesTableUpdateCompanionBuilder = HousesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> ownerId,
  Value<String> countryCode,
  Value<int> cityGeonameId,
  Value<String> cityName,
  Value<String> currency,
  Value<int> currencyExp,
  Value<String> language,
  Value<String> timezone,
  Value<String> profileJson,
  Value<String> dietJson,
  Value<String> settingsJson,
  Value<int> aiBudgetUsdMicros,
  Value<String> aiState,
  Value<int> seq,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$HousesTableFilterComposer
    extends Composer<_$AppDatabase, $HousesTable> {
  $$HousesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cityGeonameId => $composableBuilder(
    column: $table.cityGeonameId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dietJson => $composableBuilder(
    column: $table.dietJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aiBudgetUsdMicros => $composableBuilder(
    column: $table.aiBudgetUsdMicros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiState => $composableBuilder(
    column: $table.aiState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HousesTableOrderingComposer
    extends Composer<_$AppDatabase, $HousesTable> {
  $$HousesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cityGeonameId => $composableBuilder(
    column: $table.cityGeonameId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cityName => $composableBuilder(
    column: $table.cityName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dietJson => $composableBuilder(
    column: $table.dietJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aiBudgetUsdMicros => $composableBuilder(
    column: $table.aiBudgetUsdMicros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiState => $composableBuilder(
    column: $table.aiState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HousesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HousesTable> {
  $$HousesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cityGeonameId => $composableBuilder(
    column: $table.cityGeonameId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cityName =>
      $composableBuilder(column: $table.cityName, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get profileJson => $composableBuilder(
    column: $table.profileJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dietJson =>
      $composableBuilder(column: $table.dietJson, builder: (column) => column);

  GeneratedColumn<String> get settingsJson => $composableBuilder(
    column: $table.settingsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aiBudgetUsdMicros => $composableBuilder(
    column: $table.aiBudgetUsdMicros,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiState =>
      $composableBuilder(column: $table.aiState, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$HousesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HousesTable,
          House,
          $$HousesTableFilterComposer,
          $$HousesTableOrderingComposer,
          $$HousesTableAnnotationComposer,
          $$HousesTableCreateCompanionBuilder,
          $$HousesTableUpdateCompanionBuilder,
          (House, BaseReferences<_$AppDatabase, $HousesTable, House>),
          House,
          PrefetchHooks Function()
        > {
  $$HousesTableTableManager(_$AppDatabase db, $HousesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HousesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HousesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HousesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<int> cityGeonameId = const Value.absent(),
                Value<String> cityName = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> currencyExp = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> profileJson = const Value.absent(),
                Value<String> dietJson = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<int> aiBudgetUsdMicros = const Value.absent(),
                Value<String> aiState = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HousesCompanion(
                id: id,
                name: name,
                ownerId: ownerId,
                countryCode: countryCode,
                cityGeonameId: cityGeonameId,
                cityName: cityName,
                currency: currency,
                currencyExp: currencyExp,
                language: language,
                timezone: timezone,
                profileJson: profileJson,
                dietJson: dietJson,
                settingsJson: settingsJson,
                aiBudgetUsdMicros: aiBudgetUsdMicros,
                aiState: aiState,
                seq: seq,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String ownerId,
                required String countryCode,
                required int cityGeonameId,
                required String cityName,
                required String currency,
                required int currencyExp,
                required String language,
                required String timezone,
                Value<String> profileJson = const Value.absent(),
                Value<String> dietJson = const Value.absent(),
                Value<String> settingsJson = const Value.absent(),
                Value<int> aiBudgetUsdMicros = const Value.absent(),
                Value<String> aiState = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HousesCompanion.insert(
                id: id,
                name: name,
                ownerId: ownerId,
                countryCode: countryCode,
                cityGeonameId: cityGeonameId,
                cityName: cityName,
                currency: currency,
                currencyExp: currencyExp,
                language: language,
                timezone: timezone,
                profileJson: profileJson,
                dietJson: dietJson,
                settingsJson: settingsJson,
                aiBudgetUsdMicros: aiBudgetUsdMicros,
                aiState: aiState,
                seq: seq,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HousesTable, House>(table),
                  BaseReferences<_$AppDatabase, $HousesTable, House>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HousesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HousesTable,
      House,
      $$HousesTableFilterComposer,
      $$HousesTableOrderingComposer,
      $$HousesTableAnnotationComposer,
      $$HousesTableCreateCompanionBuilder,
      $$HousesTableUpdateCompanionBuilder,
      (House, BaseReferences<_$AppDatabase, $HousesTable, House>),
      House,
      PrefetchHooks Function()
    >;
typedef $$MembersTableCreateCompanionBuilder = MembersCompanion Function({
  required String houseId,
  required String userId,
  required String role,
  required int joinedAt,
  required String displayName,
  required String color,
  Value<int?> removedAt,
  Value<int> seq,
  Value<int> rowid,
});
typedef $$MembersTableUpdateCompanionBuilder = MembersCompanion Function({
  Value<String> houseId,
  Value<String> userId,
  Value<String> role,
  Value<int> joinedAt,
  Value<String> displayName,
  Value<String> color,
  Value<int?> removedAt,
  Value<int> seq,
  Value<int> rowid,
});

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get joinedAt => $composableBuilder(
    column: $table.joinedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get removedAt => $composableBuilder(
    column: $table.removedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<int> get joinedAt =>
      $composableBuilder(column: $table.joinedAt, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get removedAt =>
      $composableBuilder(column: $table.removedAt, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembersTable,
          Member,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
          Member,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> houseId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> joinedAt = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<int?> removedAt = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion(
                houseId: houseId,
                userId: userId,
                role: role,
                joinedAt: joinedAt,
                displayName: displayName,
                color: color,
                removedAt: removedAt,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String houseId,
                required String userId,
                required String role,
                required int joinedAt,
                required String displayName,
                required String color,
                Value<int?> removedAt = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion.insert(
                houseId: houseId,
                userId: userId,
                role: role,
                joinedAt: joinedAt,
                displayName: displayName,
                color: color,
                removedAt: removedAt,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembersTable, Member>(table),
                  BaseReferences<_$AppDatabase, $MembersTable, Member>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembersTable,
      Member,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
      Member,
      PrefetchHooks Function()
    >;
typedef $$ListsTableCreateCompanionBuilder = ListsCompanion Function({
  required String id,
  required String houseId,
  required String name,
  Value<String> emoji,
  Value<int> sort,
  Value<int> seq,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$ListsTableUpdateCompanionBuilder = ListsCompanion Function({
  Value<String> id,
  Value<String> houseId,
  Value<String> name,
  Value<String> emoji,
  Value<int> sort,
  Value<int> seq,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$ListsTableFilterComposer extends Composer<_$AppDatabase, $ListsTable> {
  $$ListsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ListsTableOrderingComposer
    extends Composer<_$AppDatabase, $ListsTable> {
  $$ListsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emoji => $composableBuilder(
    column: $table.emoji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ListsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ListsTable> {
  $$ListsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get emoji =>
      $composableBuilder(column: $table.emoji, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ListsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ListsTable,
          ListEntry,
          $$ListsTableFilterComposer,
          $$ListsTableOrderingComposer,
          $$ListsTableAnnotationComposer,
          $$ListsTableCreateCompanionBuilder,
          $$ListsTableUpdateCompanionBuilder,
          (ListEntry, BaseReferences<_$AppDatabase, $ListsTable, ListEntry>),
          ListEntry,
          PrefetchHooks Function()
        > {
  $$ListsTableTableManager(_$AppDatabase db, $ListsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ListsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ListsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ListsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> emoji = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListsCompanion(
                id: id,
                houseId: houseId,
                name: name,
                emoji: emoji,
                sort: sort,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String houseId,
                required String name,
                Value<String> emoji = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ListsCompanion.insert(
                id: id,
                houseId: houseId,
                name: name,
                emoji: emoji,
                sort: sort,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ListsTable, ListEntry>(table),
                  BaseReferences<_$AppDatabase, $ListsTable, ListEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ListsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ListsTable,
      ListEntry,
      $$ListsTableFilterComposer,
      $$ListsTableOrderingComposer,
      $$ListsTableAnnotationComposer,
      $$ListsTableCreateCompanionBuilder,
      $$ListsTableUpdateCompanionBuilder,
      (ListEntry, BaseReferences<_$AppDatabase, $ListsTable, ListEntry>),
      ListEntry,
      PrefetchHooks Function()
    >;
typedef $$StoresTableCreateCompanionBuilder = StoresCompanion Function({
  required String id,
  required String houseId,
  required String name,
  required String sectionOrderJson,
  Value<int> tripsLearned,
  Value<int?> lastUsedAt,
  Value<int> seq,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$StoresTableUpdateCompanionBuilder = StoresCompanion Function({
  Value<String> id,
  Value<String> houseId,
  Value<String> name,
  Value<String> sectionOrderJson,
  Value<int> tripsLearned,
  Value<int?> lastUsedAt,
  Value<int> seq,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$StoresTableFilterComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sectionOrderJson => $composableBuilder(
    column: $table.sectionOrderJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tripsLearned => $composableBuilder(
    column: $table.tripsLearned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StoresTableOrderingComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sectionOrderJson => $composableBuilder(
    column: $table.sectionOrderJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tripsLearned => $composableBuilder(
    column: $table.tripsLearned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoresTable> {
  $$StoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sectionOrderJson => $composableBuilder(
    column: $table.sectionOrderJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tripsLearned => $composableBuilder(
    column: $table.tripsLearned,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$StoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StoresTable,
          Store,
          $$StoresTableFilterComposer,
          $$StoresTableOrderingComposer,
          $$StoresTableAnnotationComposer,
          $$StoresTableCreateCompanionBuilder,
          $$StoresTableUpdateCompanionBuilder,
          (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
          Store,
          PrefetchHooks Function()
        > {
  $$StoresTableTableManager(_$AppDatabase db, $StoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> sectionOrderJson = const Value.absent(),
                Value<int> tripsLearned = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion(
                id: id,
                houseId: houseId,
                name: name,
                sectionOrderJson: sectionOrderJson,
                tripsLearned: tripsLearned,
                lastUsedAt: lastUsedAt,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String houseId,
                required String name,
                required String sectionOrderJson,
                Value<int> tripsLearned = const Value.absent(),
                Value<int?> lastUsedAt = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StoresCompanion.insert(
                id: id,
                houseId: houseId,
                name: name,
                sectionOrderJson: sectionOrderJson,
                tripsLearned: tripsLearned,
                lastUsedAt: lastUsedAt,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StoresTable, Store>(table),
                  BaseReferences<_$AppDatabase, $StoresTable, Store>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StoresTable,
      Store,
      $$StoresTableFilterComposer,
      $$StoresTableOrderingComposer,
      $$StoresTableAnnotationComposer,
      $$StoresTableCreateCompanionBuilder,
      $$StoresTableUpdateCompanionBuilder,
      (Store, BaseReferences<_$AppDatabase, $StoresTable, Store>),
      Store,
      PrefetchHooks Function()
    >;
typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  required String id,
  required String houseId,
  required String listId,
  required String rawText,
  required String name,
  Value<String> nameSource,
  Value<String?> nameEn,
  Value<String?> canonicalKey,
  Value<double?> quantity,
  Value<String?> unit,
  Value<String?> note,
  Value<String> aisleId,
  Value<String> aisleSource,
  Value<double?> aisleConf,
  Value<double?> importance,
  Value<String?> importanceLevel,
  Value<String?> importanceSource,
  Value<int?> priceTypMinor,
  Value<int?> priceLowMinor,
  Value<int?> priceHighMinor,
  Value<double?> priceBasisValue,
  Value<String?> priceBasisUnit,
  Value<double?> pricePieceG,
  Value<String?> priceSource,
  Value<double?> priceConf,
  Value<String?> altJson,
  Value<String?> dupOf,
  Value<String?> photoKey,
  Value<String?> photoSource,
  Value<String> status,
  Value<String?> checkedBy,
  Value<int?> checkedAt,
  Value<int?> pricePaidMinor,
  Value<String?> tripId,
  Value<String> enrichState,
  Value<int> enrichAttempts,
  Value<bool> needsClarification,
  Value<bool> dietConflict,
  required String createdBy,
  Value<String> clocksJson,
  Value<int> seq,
  required int createdAt,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<String> id,
  Value<String> houseId,
  Value<String> listId,
  Value<String> rawText,
  Value<String> name,
  Value<String> nameSource,
  Value<String?> nameEn,
  Value<String?> canonicalKey,
  Value<double?> quantity,
  Value<String?> unit,
  Value<String?> note,
  Value<String> aisleId,
  Value<String> aisleSource,
  Value<double?> aisleConf,
  Value<double?> importance,
  Value<String?> importanceLevel,
  Value<String?> importanceSource,
  Value<int?> priceTypMinor,
  Value<int?> priceLowMinor,
  Value<int?> priceHighMinor,
  Value<double?> priceBasisValue,
  Value<String?> priceBasisUnit,
  Value<double?> pricePieceG,
  Value<String?> priceSource,
  Value<double?> priceConf,
  Value<String?> altJson,
  Value<String?> dupOf,
  Value<String?> photoKey,
  Value<String?> photoSource,
  Value<String> status,
  Value<String?> checkedBy,
  Value<int?> checkedAt,
  Value<int?> pricePaidMinor,
  Value<String?> tripId,
  Value<String> enrichState,
  Value<int> enrichAttempts,
  Value<bool> needsClarification,
  Value<bool> dietConflict,
  Value<String> createdBy,
  Value<String> clocksJson,
  Value<int> seq,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSource => $composableBuilder(
    column: $table.nameSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aisleSource => $composableBuilder(
    column: $table.aisleSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aisleConf => $composableBuilder(
    column: $table.aisleConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importanceLevel => $composableBuilder(
    column: $table.importanceLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importanceSource => $composableBuilder(
    column: $table.importanceSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceTypMinor => $composableBuilder(
    column: $table.priceTypMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceLowMinor => $composableBuilder(
    column: $table.priceLowMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceHighMinor => $composableBuilder(
    column: $table.priceHighMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pricePieceG => $composableBuilder(
    column: $table.pricePieceG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceConf => $composableBuilder(
    column: $table.priceConf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get altJson => $composableBuilder(
    column: $table.altJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dupOf => $composableBuilder(
    column: $table.dupOf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoSource => $composableBuilder(
    column: $table.photoSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkedBy => $composableBuilder(
    column: $table.checkedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enrichState => $composableBuilder(
    column: $table.enrichState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enrichAttempts => $composableBuilder(
    column: $table.enrichAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get needsClarification => $composableBuilder(
    column: $table.needsClarification,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dietConflict => $composableBuilder(
    column: $table.dietConflict,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get clocksJson => $composableBuilder(
    column: $table.clocksJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSource => $composableBuilder(
    column: $table.nameSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aisleSource => $composableBuilder(
    column: $table.aisleSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aisleConf => $composableBuilder(
    column: $table.aisleConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importanceLevel => $composableBuilder(
    column: $table.importanceLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importanceSource => $composableBuilder(
    column: $table.importanceSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceTypMinor => $composableBuilder(
    column: $table.priceTypMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceLowMinor => $composableBuilder(
    column: $table.priceLowMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceHighMinor => $composableBuilder(
    column: $table.priceHighMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePieceG => $composableBuilder(
    column: $table.pricePieceG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceConf => $composableBuilder(
    column: $table.priceConf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get altJson => $composableBuilder(
    column: $table.altJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dupOf => $composableBuilder(
    column: $table.dupOf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoKey => $composableBuilder(
    column: $table.photoKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoSource => $composableBuilder(
    column: $table.photoSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkedBy => $composableBuilder(
    column: $table.checkedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enrichState => $composableBuilder(
    column: $table.enrichState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enrichAttempts => $composableBuilder(
    column: $table.enrichAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get needsClarification => $composableBuilder(
    column: $table.needsClarification,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dietConflict => $composableBuilder(
    column: $table.dietConflict,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get clocksJson => $composableBuilder(
    column: $table.clocksJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get listId =>
      $composableBuilder(column: $table.listId, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameSource => $composableBuilder(
    column: $table.nameSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => column,
  );

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get aisleId =>
      $composableBuilder(column: $table.aisleId, builder: (column) => column);

  GeneratedColumn<String> get aisleSource => $composableBuilder(
    column: $table.aisleSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get aisleConf =>
      $composableBuilder(column: $table.aisleConf, builder: (column) => column);

  GeneratedColumn<double> get importance => $composableBuilder(
    column: $table.importance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importanceLevel => $composableBuilder(
    column: $table.importanceLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importanceSource => $composableBuilder(
    column: $table.importanceSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceTypMinor => $composableBuilder(
    column: $table.priceTypMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceLowMinor => $composableBuilder(
    column: $table.priceLowMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceHighMinor => $composableBuilder(
    column: $table.priceHighMinor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pricePieceG => $composableBuilder(
    column: $table.pricePieceG,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get priceConf =>
      $composableBuilder(column: $table.priceConf, builder: (column) => column);

  GeneratedColumn<String> get altJson =>
      $composableBuilder(column: $table.altJson, builder: (column) => column);

  GeneratedColumn<String> get dupOf =>
      $composableBuilder(column: $table.dupOf, builder: (column) => column);

  GeneratedColumn<String> get photoKey =>
      $composableBuilder(column: $table.photoKey, builder: (column) => column);

  GeneratedColumn<String> get photoSource => $composableBuilder(
    column: $table.photoSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get checkedBy =>
      $composableBuilder(column: $table.checkedBy, builder: (column) => column);

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<String> get enrichState => $composableBuilder(
    column: $table.enrichState,
    builder: (column) => column,
  );

  GeneratedColumn<int> get enrichAttempts => $composableBuilder(
    column: $table.enrichAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get needsClarification => $composableBuilder(
    column: $table.needsClarification,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dietConflict => $composableBuilder(
    column: $table.dietConflict,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<String> get clocksJson => $composableBuilder(
    column: $table.clocksJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, BaseReferences<_$AppDatabase, $ItemsTable, Item>),
          Item,
          PrefetchHooks Function()
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String> listId = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameSource = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String?> canonicalKey = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> aisleId = const Value.absent(),
                Value<String> aisleSource = const Value.absent(),
                Value<double?> aisleConf = const Value.absent(),
                Value<double?> importance = const Value.absent(),
                Value<String?> importanceLevel = const Value.absent(),
                Value<String?> importanceSource = const Value.absent(),
                Value<int?> priceTypMinor = const Value.absent(),
                Value<int?> priceLowMinor = const Value.absent(),
                Value<int?> priceHighMinor = const Value.absent(),
                Value<double?> priceBasisValue = const Value.absent(),
                Value<String?> priceBasisUnit = const Value.absent(),
                Value<double?> pricePieceG = const Value.absent(),
                Value<String?> priceSource = const Value.absent(),
                Value<double?> priceConf = const Value.absent(),
                Value<String?> altJson = const Value.absent(),
                Value<String?> dupOf = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String?> photoSource = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> checkedBy = const Value.absent(),
                Value<int?> checkedAt = const Value.absent(),
                Value<int?> pricePaidMinor = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<String> enrichState = const Value.absent(),
                Value<int> enrichAttempts = const Value.absent(),
                Value<bool> needsClarification = const Value.absent(),
                Value<bool> dietConflict = const Value.absent(),
                Value<String> createdBy = const Value.absent(),
                Value<String> clocksJson = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                houseId: houseId,
                listId: listId,
                rawText: rawText,
                name: name,
                nameSource: nameSource,
                nameEn: nameEn,
                canonicalKey: canonicalKey,
                quantity: quantity,
                unit: unit,
                note: note,
                aisleId: aisleId,
                aisleSource: aisleSource,
                aisleConf: aisleConf,
                importance: importance,
                importanceLevel: importanceLevel,
                importanceSource: importanceSource,
                priceTypMinor: priceTypMinor,
                priceLowMinor: priceLowMinor,
                priceHighMinor: priceHighMinor,
                priceBasisValue: priceBasisValue,
                priceBasisUnit: priceBasisUnit,
                pricePieceG: pricePieceG,
                priceSource: priceSource,
                priceConf: priceConf,
                altJson: altJson,
                dupOf: dupOf,
                photoKey: photoKey,
                photoSource: photoSource,
                status: status,
                checkedBy: checkedBy,
                checkedAt: checkedAt,
                pricePaidMinor: pricePaidMinor,
                tripId: tripId,
                enrichState: enrichState,
                enrichAttempts: enrichAttempts,
                needsClarification: needsClarification,
                dietConflict: dietConflict,
                createdBy: createdBy,
                clocksJson: clocksJson,
                seq: seq,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String houseId,
                required String listId,
                required String rawText,
                required String name,
                Value<String> nameSource = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<String?> canonicalKey = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> aisleId = const Value.absent(),
                Value<String> aisleSource = const Value.absent(),
                Value<double?> aisleConf = const Value.absent(),
                Value<double?> importance = const Value.absent(),
                Value<String?> importanceLevel = const Value.absent(),
                Value<String?> importanceSource = const Value.absent(),
                Value<int?> priceTypMinor = const Value.absent(),
                Value<int?> priceLowMinor = const Value.absent(),
                Value<int?> priceHighMinor = const Value.absent(),
                Value<double?> priceBasisValue = const Value.absent(),
                Value<String?> priceBasisUnit = const Value.absent(),
                Value<double?> pricePieceG = const Value.absent(),
                Value<String?> priceSource = const Value.absent(),
                Value<double?> priceConf = const Value.absent(),
                Value<String?> altJson = const Value.absent(),
                Value<String?> dupOf = const Value.absent(),
                Value<String?> photoKey = const Value.absent(),
                Value<String?> photoSource = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> checkedBy = const Value.absent(),
                Value<int?> checkedAt = const Value.absent(),
                Value<int?> pricePaidMinor = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<String> enrichState = const Value.absent(),
                Value<int> enrichAttempts = const Value.absent(),
                Value<bool> needsClarification = const Value.absent(),
                Value<bool> dietConflict = const Value.absent(),
                required String createdBy,
                Value<String> clocksJson = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                houseId: houseId,
                listId: listId,
                rawText: rawText,
                name: name,
                nameSource: nameSource,
                nameEn: nameEn,
                canonicalKey: canonicalKey,
                quantity: quantity,
                unit: unit,
                note: note,
                aisleId: aisleId,
                aisleSource: aisleSource,
                aisleConf: aisleConf,
                importance: importance,
                importanceLevel: importanceLevel,
                importanceSource: importanceSource,
                priceTypMinor: priceTypMinor,
                priceLowMinor: priceLowMinor,
                priceHighMinor: priceHighMinor,
                priceBasisValue: priceBasisValue,
                priceBasisUnit: priceBasisUnit,
                pricePieceG: pricePieceG,
                priceSource: priceSource,
                priceConf: priceConf,
                altJson: altJson,
                dupOf: dupOf,
                photoKey: photoKey,
                photoSource: photoSource,
                status: status,
                checkedBy: checkedBy,
                checkedAt: checkedAt,
                pricePaidMinor: pricePaidMinor,
                tripId: tripId,
                enrichState: enrichState,
                enrichAttempts: enrichAttempts,
                needsClarification: needsClarification,
                dietConflict: dietConflict,
                createdBy: createdBy,
                clocksJson: clocksJson,
                seq: seq,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Item>(table),
                  BaseReferences<_$AppDatabase, $ItemsTable, Item>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, BaseReferences<_$AppDatabase, $ItemsTable, Item>),
      Item,
      PrefetchHooks Function()
    >;
typedef $$TripsTableCreateCompanionBuilder = TripsCompanion Function({
  required String id,
  required String houseId,
  Value<String?> storeId,
  Value<String?> listId,
  required String status,
  required String startedBy,
  required int startedAt,
  Value<int?> endedAt,
  Value<int?> budgetMinor,
  Value<int?> estTotalMinor,
  Value<int?> actualTotalMinor,
  Value<int?> itemsBought,
  Value<int?> itemsMissing,
  Value<String> claimsJson,
  Value<String> checkOrderJson,
  Value<int> seq,
  required int updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});
typedef $$TripsTableUpdateCompanionBuilder = TripsCompanion Function({
  Value<String> id,
  Value<String> houseId,
  Value<String?> storeId,
  Value<String?> listId,
  Value<String> status,
  Value<String> startedBy,
  Value<int> startedAt,
  Value<int?> endedAt,
  Value<int?> budgetMinor,
  Value<int?> estTotalMinor,
  Value<int?> actualTotalMinor,
  Value<int?> itemsBought,
  Value<int?> itemsMissing,
  Value<String> claimsJson,
  Value<String> checkOrderJson,
  Value<int> seq,
  Value<int> updatedAt,
  Value<int?> deletedAt,
  Value<int> rowid,
});

class $$TripsTableFilterComposer extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedBy => $composableBuilder(
    column: $table.startedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get budgetMinor => $composableBuilder(
    column: $table.budgetMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estTotalMinor => $composableBuilder(
    column: $table.estTotalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualTotalMinor => $composableBuilder(
    column: $table.actualTotalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemsBought => $composableBuilder(
    column: $table.itemsBought,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemsMissing => $composableBuilder(
    column: $table.itemsMissing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimsJson => $composableBuilder(
    column: $table.claimsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checkOrderJson => $composableBuilder(
    column: $table.checkOrderJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TripsTableOrderingComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeId => $composableBuilder(
    column: $table.storeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get listId => $composableBuilder(
    column: $table.listId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedBy => $composableBuilder(
    column: $table.startedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get budgetMinor => $composableBuilder(
    column: $table.budgetMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estTotalMinor => $composableBuilder(
    column: $table.estTotalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualTotalMinor => $composableBuilder(
    column: $table.actualTotalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemsBought => $composableBuilder(
    column: $table.itemsBought,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemsMissing => $composableBuilder(
    column: $table.itemsMissing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimsJson => $composableBuilder(
    column: $table.claimsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checkOrderJson => $composableBuilder(
    column: $table.checkOrderJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get storeId =>
      $composableBuilder(column: $table.storeId, builder: (column) => column);

  GeneratedColumn<String> get listId =>
      $composableBuilder(column: $table.listId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get startedBy =>
      $composableBuilder(column: $table.startedBy, builder: (column) => column);

  GeneratedColumn<int> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get budgetMinor => $composableBuilder(
    column: $table.budgetMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estTotalMinor => $composableBuilder(
    column: $table.estTotalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualTotalMinor => $composableBuilder(
    column: $table.actualTotalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get itemsBought => $composableBuilder(
    column: $table.itemsBought,
    builder: (column) => column,
  );

  GeneratedColumn<int> get itemsMissing => $composableBuilder(
    column: $table.itemsMissing,
    builder: (column) => column,
  );

  GeneratedColumn<String> get claimsJson => $composableBuilder(
    column: $table.claimsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get checkOrderJson => $composableBuilder(
    column: $table.checkOrderJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TripsTable,
          Trip,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (Trip, BaseReferences<_$AppDatabase, $TripsTable, Trip>),
          Trip,
          PrefetchHooks Function()
        > {
  $$TripsTableTableManager(_$AppDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String?> storeId = const Value.absent(),
                Value<String?> listId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> startedBy = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int?> endedAt = const Value.absent(),
                Value<int?> budgetMinor = const Value.absent(),
                Value<int?> estTotalMinor = const Value.absent(),
                Value<int?> actualTotalMinor = const Value.absent(),
                Value<int?> itemsBought = const Value.absent(),
                Value<int?> itemsMissing = const Value.absent(),
                Value<String> claimsJson = const Value.absent(),
                Value<String> checkOrderJson = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                houseId: houseId,
                storeId: storeId,
                listId: listId,
                status: status,
                startedBy: startedBy,
                startedAt: startedAt,
                endedAt: endedAt,
                budgetMinor: budgetMinor,
                estTotalMinor: estTotalMinor,
                actualTotalMinor: actualTotalMinor,
                itemsBought: itemsBought,
                itemsMissing: itemsMissing,
                claimsJson: claimsJson,
                checkOrderJson: checkOrderJson,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String houseId,
                Value<String?> storeId = const Value.absent(),
                Value<String?> listId = const Value.absent(),
                required String status,
                required String startedBy,
                required int startedAt,
                Value<int?> endedAt = const Value.absent(),
                Value<int?> budgetMinor = const Value.absent(),
                Value<int?> estTotalMinor = const Value.absent(),
                Value<int?> actualTotalMinor = const Value.absent(),
                Value<int?> itemsBought = const Value.absent(),
                Value<int?> itemsMissing = const Value.absent(),
                Value<String> claimsJson = const Value.absent(),
                Value<String> checkOrderJson = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int updatedAt,
                Value<int?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TripsCompanion.insert(
                id: id,
                houseId: houseId,
                storeId: storeId,
                listId: listId,
                status: status,
                startedBy: startedBy,
                startedAt: startedAt,
                endedAt: endedAt,
                budgetMinor: budgetMinor,
                estTotalMinor: estTotalMinor,
                actualTotalMinor: actualTotalMinor,
                itemsBought: itemsBought,
                itemsMissing: itemsMissing,
                claimsJson: claimsJson,
                checkOrderJson: checkOrderJson,
                seq: seq,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripsTable, Trip>(table),
                  BaseReferences<_$AppDatabase, $TripsTable, Trip>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TripsTable,
      Trip,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (Trip, BaseReferences<_$AppDatabase, $TripsTable, Trip>),
      Trip,
      PrefetchHooks Function()
    >;
typedef $$HistoryEntriesTableCreateCompanionBuilder =
    HistoryEntriesCompanion Function({
      required String id,
      required String houseId,
      required String canonicalKey,
      required String name,
      required String aisleId,
      Value<double?> quantity,
      Value<String?> unit,
      Value<int?> pricePaidMinor,
      Value<double?> priceBasisValue,
      Value<String?> priceBasisUnit,
      required String currency,
      required int currencyExp,
      required int boughtAt,
      Value<String?> tripId,
      Value<int> seq,
      Value<int> rowid,
    });
typedef $$HistoryEntriesTableUpdateCompanionBuilder =
    HistoryEntriesCompanion Function({
      Value<String> id,
      Value<String> houseId,
      Value<String> canonicalKey,
      Value<String> name,
      Value<String> aisleId,
      Value<double?> quantity,
      Value<String?> unit,
      Value<int?> pricePaidMinor,
      Value<double?> priceBasisValue,
      Value<String?> priceBasisUnit,
      Value<String> currency,
      Value<int> currencyExp,
      Value<int> boughtAt,
      Value<String?> tripId,
      Value<int> seq,
      Value<int> rowid,
    });

class $$HistoryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get boughtAt => $composableBuilder(
    column: $table.boughtAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get boughtAt => $composableBuilder(
    column: $table.boughtAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tripId => $composableBuilder(
    column: $table.tripId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $HistoryEntriesTable> {
  $$HistoryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get aisleId =>
      $composableBuilder(column: $table.aisleId, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get pricePaidMinor => $composableBuilder(
    column: $table.pricePaidMinor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get priceBasisValue => $composableBuilder(
    column: $table.priceBasisValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceBasisUnit => $composableBuilder(
    column: $table.priceBasisUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get currencyExp => $composableBuilder(
    column: $table.currencyExp,
    builder: (column) => column,
  );

  GeneratedColumn<int> get boughtAt =>
      $composableBuilder(column: $table.boughtAt, builder: (column) => column);

  GeneratedColumn<String> get tripId =>
      $composableBuilder(column: $table.tripId, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$HistoryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryEntriesTable,
          HistoryEntry,
          $$HistoryEntriesTableFilterComposer,
          $$HistoryEntriesTableOrderingComposer,
          $$HistoryEntriesTableAnnotationComposer,
          $$HistoryEntriesTableCreateCompanionBuilder,
          $$HistoryEntriesTableUpdateCompanionBuilder,
          (
            HistoryEntry,
            BaseReferences<_$AppDatabase, $HistoryEntriesTable, HistoryEntry>,
          ),
          HistoryEntry,
          PrefetchHooks Function()
        > {
  $$HistoryEntriesTableTableManager(
    _$AppDatabase db,
    $HistoryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String> canonicalKey = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> aisleId = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int?> pricePaidMinor = const Value.absent(),
                Value<double?> priceBasisValue = const Value.absent(),
                Value<String?> priceBasisUnit = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> currencyExp = const Value.absent(),
                Value<int> boughtAt = const Value.absent(),
                Value<String?> tripId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryEntriesCompanion(
                id: id,
                houseId: houseId,
                canonicalKey: canonicalKey,
                name: name,
                aisleId: aisleId,
                quantity: quantity,
                unit: unit,
                pricePaidMinor: pricePaidMinor,
                priceBasisValue: priceBasisValue,
                priceBasisUnit: priceBasisUnit,
                currency: currency,
                currencyExp: currencyExp,
                boughtAt: boughtAt,
                tripId: tripId,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String houseId,
                required String canonicalKey,
                required String name,
                required String aisleId,
                Value<double?> quantity = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<int?> pricePaidMinor = const Value.absent(),
                Value<double?> priceBasisValue = const Value.absent(),
                Value<String?> priceBasisUnit = const Value.absent(),
                required String currency,
                required int currencyExp,
                required int boughtAt,
                Value<String?> tripId = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryEntriesCompanion.insert(
                id: id,
                houseId: houseId,
                canonicalKey: canonicalKey,
                name: name,
                aisleId: aisleId,
                quantity: quantity,
                unit: unit,
                pricePaidMinor: pricePaidMinor,
                priceBasisValue: priceBasisValue,
                priceBasisUnit: priceBasisUnit,
                currency: currency,
                currencyExp: currencyExp,
                boughtAt: boughtAt,
                tripId: tripId,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HistoryEntriesTable, HistoryEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $HistoryEntriesTable,
                    HistoryEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryEntriesTable,
      HistoryEntry,
      $$HistoryEntriesTableFilterComposer,
      $$HistoryEntriesTableOrderingComposer,
      $$HistoryEntriesTableAnnotationComposer,
      $$HistoryEntriesTableCreateCompanionBuilder,
      $$HistoryEntriesTableUpdateCompanionBuilder,
      (
        HistoryEntry,
        BaseReferences<_$AppDatabase, $HistoryEntriesTable, HistoryEntry>,
      ),
      HistoryEntry,
      PrefetchHooks Function()
    >;
typedef $$ItemPrefsTableCreateCompanionBuilder = ItemPrefsCompanion Function({
  required String houseId,
  required String canonicalKey,
  Value<String?> preferredBrand,
  Value<int?> altDismissedAt,
  Value<int?> restockSnoozedUntil,
  Value<int> seq,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$ItemPrefsTableUpdateCompanionBuilder = ItemPrefsCompanion Function({
  Value<String> houseId,
  Value<String> canonicalKey,
  Value<String?> preferredBrand,
  Value<int?> altDismissedAt,
  Value<int?> restockSnoozedUntil,
  Value<int> seq,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$ItemPrefsTableFilterComposer
    extends Composer<_$AppDatabase, $ItemPrefsTable> {
  $$ItemPrefsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredBrand => $composableBuilder(
    column: $table.preferredBrand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get altDismissedAt => $composableBuilder(
    column: $table.altDismissedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restockSnoozedUntil => $composableBuilder(
    column: $table.restockSnoozedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemPrefsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemPrefsTable> {
  $$ItemPrefsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredBrand => $composableBuilder(
    column: $table.preferredBrand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get altDismissedAt => $composableBuilder(
    column: $table.altDismissedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restockSnoozedUntil => $composableBuilder(
    column: $table.restockSnoozedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemPrefsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemPrefsTable> {
  $$ItemPrefsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredBrand => $composableBuilder(
    column: $table.preferredBrand,
    builder: (column) => column,
  );

  GeneratedColumn<int> get altDismissedAt => $composableBuilder(
    column: $table.altDismissedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restockSnoozedUntil => $composableBuilder(
    column: $table.restockSnoozedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ItemPrefsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemPrefsTable,
          ItemPref,
          $$ItemPrefsTableFilterComposer,
          $$ItemPrefsTableOrderingComposer,
          $$ItemPrefsTableAnnotationComposer,
          $$ItemPrefsTableCreateCompanionBuilder,
          $$ItemPrefsTableUpdateCompanionBuilder,
          (ItemPref, BaseReferences<_$AppDatabase, $ItemPrefsTable, ItemPref>),
          ItemPref,
          PrefetchHooks Function()
        > {
  $$ItemPrefsTableTableManager(_$AppDatabase db, $ItemPrefsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemPrefsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemPrefsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemPrefsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> houseId = const Value.absent(),
                Value<String> canonicalKey = const Value.absent(),
                Value<String?> preferredBrand = const Value.absent(),
                Value<int?> altDismissedAt = const Value.absent(),
                Value<int?> restockSnoozedUntil = const Value.absent(),
                Value<int> seq = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemPrefsCompanion(
                houseId: houseId,
                canonicalKey: canonicalKey,
                preferredBrand: preferredBrand,
                altDismissedAt: altDismissedAt,
                restockSnoozedUntil: restockSnoozedUntil,
                seq: seq,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String houseId,
                required String canonicalKey,
                Value<String?> preferredBrand = const Value.absent(),
                Value<int?> altDismissedAt = const Value.absent(),
                Value<int?> restockSnoozedUntil = const Value.absent(),
                Value<int> seq = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ItemPrefsCompanion.insert(
                houseId: houseId,
                canonicalKey: canonicalKey,
                preferredBrand: preferredBrand,
                altDismissedAt: altDismissedAt,
                restockSnoozedUntil: restockSnoozedUntil,
                seq: seq,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemPrefsTable, ItemPref>(table),
                  BaseReferences<_$AppDatabase, $ItemPrefsTable, ItemPref>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemPrefsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemPrefsTable,
      ItemPref,
      $$ItemPrefsTableFilterComposer,
      $$ItemPrefsTableOrderingComposer,
      $$ItemPrefsTableAnnotationComposer,
      $$ItemPrefsTableCreateCompanionBuilder,
      $$ItemPrefsTableUpdateCompanionBuilder,
      (ItemPref, BaseReferences<_$AppDatabase, $ItemPrefsTable, ItemPref>),
      ItemPref,
      PrefetchHooks Function()
    >;
typedef $$PendingOpsTableCreateCompanionBuilder = PendingOpsCompanion Function({
  Value<int> id,
  required String mutationId,
  required String houseId,
  required String type,
  required String hlc,
  required String dataJson,
  required int createdAt,
  Value<int> attempts,
});
typedef $$PendingOpsTableUpdateCompanionBuilder = PendingOpsCompanion Function({
  Value<int> id,
  Value<String> mutationId,
  Value<String> houseId,
  Value<String> type,
  Value<String> hlc,
  Value<String> dataJson,
  Value<int> createdAt,
  Value<int> attempts,
});

class $$PendingOpsTableFilterComposer
    extends Composer<_$AppDatabase, $PendingOpsTable> {
  $$PendingOpsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingOpsTableOrderingComposer
    extends Composer<_$AppDatabase, $PendingOpsTable> {
  $$PendingOpsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hlc => $composableBuilder(
    column: $table.hlc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingOpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PendingOpsTable> {
  $$PendingOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mutationId => $composableBuilder(
    column: $table.mutationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get hlc =>
      $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);
}

class $$PendingOpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PendingOpsTable,
          PendingOp,
          $$PendingOpsTableFilterComposer,
          $$PendingOpsTableOrderingComposer,
          $$PendingOpsTableAnnotationComposer,
          $$PendingOpsTableCreateCompanionBuilder,
          $$PendingOpsTableUpdateCompanionBuilder,
          (
            PendingOp,
            BaseReferences<_$AppDatabase, $PendingOpsTable, PendingOp>,
          ),
          PendingOp,
          PrefetchHooks Function()
        > {
  $$PendingOpsTableTableManager(_$AppDatabase db, $PendingOpsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> mutationId = const Value.absent(),
                Value<String> houseId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> hlc = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> attempts = const Value.absent(),
              }) => PendingOpsCompanion(
                id: id,
                mutationId: mutationId,
                houseId: houseId,
                type: type,
                hlc: hlc,
                dataJson: dataJson,
                createdAt: createdAt,
                attempts: attempts,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String mutationId,
                required String houseId,
                required String type,
                required String hlc,
                required String dataJson,
                required int createdAt,
                Value<int> attempts = const Value.absent(),
              }) => PendingOpsCompanion.insert(
                id: id,
                mutationId: mutationId,
                houseId: houseId,
                type: type,
                hlc: hlc,
                dataJson: dataJson,
                createdAt: createdAt,
                attempts: attempts,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingOpsTable, PendingOp>(table),
                  BaseReferences<_$AppDatabase, $PendingOpsTable, PendingOp>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PendingOpsTable,
      PendingOp,
      $$PendingOpsTableFilterComposer,
      $$PendingOpsTableOrderingComposer,
      $$PendingOpsTableAnnotationComposer,
      $$PendingOpsTableCreateCompanionBuilder,
      $$PendingOpsTableUpdateCompanionBuilder,
      (PendingOp, BaseReferences<_$AppDatabase, $PendingOpsTable, PendingOp>),
      PendingOp,
      PrefetchHooks Function()
    >;
typedef $$SyncStatesTableCreateCompanionBuilder = SyncStatesCompanion Function({
  required String houseId,
  Value<String?> cursor,
  Value<int?> lastSyncedAt,
  Value<int> schemaVersion,
  Value<int> rowid,
});
typedef $$SyncStatesTableUpdateCompanionBuilder = SyncStatesCompanion Function({
  Value<String> houseId,
  Value<String?> cursor,
  Value<int?> lastSyncedAt,
  Value<int> schemaVersion,
  Value<int> rowid,
});

class $$SyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get houseId => $composableBuilder(
    column: $table.houseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStatesTable> {
  $$SyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get houseId =>
      $composableBuilder(column: $table.houseId, builder: (column) => column);

  GeneratedColumn<String> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );
}

class $$SyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStatesTable,
          SyncState,
          $$SyncStatesTableFilterComposer,
          $$SyncStatesTableOrderingComposer,
          $$SyncStatesTableAnnotationComposer,
          $$SyncStatesTableCreateCompanionBuilder,
          $$SyncStatesTableUpdateCompanionBuilder,
          (
            SyncState,
            BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>,
          ),
          SyncState,
          PrefetchHooks Function()
        > {
  $$SyncStatesTableTableManager(_$AppDatabase db, $SyncStatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> houseId = const Value.absent(),
                Value<String?> cursor = const Value.absent(),
                Value<int?> lastSyncedAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion(
                houseId: houseId,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String houseId,
                Value<String?> cursor = const Value.absent(),
                Value<int?> lastSyncedAt = const Value.absent(),
                Value<int> schemaVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncStatesCompanion.insert(
                houseId: houseId,
                cursor: cursor,
                lastSyncedAt: lastSyncedAt,
                schemaVersion: schemaVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncStatesTable, SyncState>(table),
                  BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStatesTable,
      SyncState,
      $$SyncStatesTableFilterComposer,
      $$SyncStatesTableOrderingComposer,
      $$SyncStatesTableAnnotationComposer,
      $$SyncStatesTableCreateCompanionBuilder,
      $$SyncStatesTableUpdateCompanionBuilder,
      (SyncState, BaseReferences<_$AppDatabase, $SyncStatesTable, SyncState>),
      SyncState,
      PrefetchHooks Function()
    >;
typedef $$LocalSettingsTableCreateCompanionBuilder =
    LocalSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$LocalSettingsTableUpdateCompanionBuilder =
    LocalSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$LocalSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSettingsTable> {
  $$LocalSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$LocalSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSettingsTable,
          LocalSetting,
          $$LocalSettingsTableFilterComposer,
          $$LocalSettingsTableOrderingComposer,
          $$LocalSettingsTableAnnotationComposer,
          $$LocalSettingsTableCreateCompanionBuilder,
          $$LocalSettingsTableUpdateCompanionBuilder,
          (
            LocalSetting,
            BaseReferences<_$AppDatabase, $LocalSettingsTable, LocalSetting>,
          ),
          LocalSetting,
          PrefetchHooks Function()
        > {
  $$LocalSettingsTableTableManager(_$AppDatabase db, $LocalSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => LocalSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSettingsTable, LocalSetting>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSettingsTable,
                    LocalSetting
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSettingsTable,
      LocalSetting,
      $$LocalSettingsTableFilterComposer,
      $$LocalSettingsTableOrderingComposer,
      $$LocalSettingsTableAnnotationComposer,
      $$LocalSettingsTableCreateCompanionBuilder,
      $$LocalSettingsTableUpdateCompanionBuilder,
      (
        LocalSetting,
        BaseReferences<_$AppDatabase, $LocalSettingsTable, LocalSetting>,
      ),
      LocalSetting,
      PrefetchHooks Function()
    >;
typedef $$SeedCatalogEntriesTableCreateCompanionBuilder =
    SeedCatalogEntriesCompanion Function({
      required String canonicalKey,
      required String nameEn,
      required String nameLower,
      required String aisleId,
      Value<int> rowid,
    });
typedef $$SeedCatalogEntriesTableUpdateCompanionBuilder =
    SeedCatalogEntriesCompanion Function({
      Value<String> canonicalKey,
      Value<String> nameEn,
      Value<String> nameLower,
      Value<String> aisleId,
      Value<int> rowid,
    });

class $$SeedCatalogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SeedCatalogEntriesTable> {
  $$SeedCatalogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameLower => $composableBuilder(
    column: $table.nameLower,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeedCatalogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SeedCatalogEntriesTable> {
  $$SeedCatalogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameLower => $composableBuilder(
    column: $table.nameLower,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aisleId => $composableBuilder(
    column: $table.aisleId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeedCatalogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeedCatalogEntriesTable> {
  $$SeedCatalogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get canonicalKey => $composableBuilder(
    column: $table.canonicalKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameLower =>
      $composableBuilder(column: $table.nameLower, builder: (column) => column);

  GeneratedColumn<String> get aisleId =>
      $composableBuilder(column: $table.aisleId, builder: (column) => column);
}

class $$SeedCatalogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeedCatalogEntriesTable,
          SeedCatalogEntry,
          $$SeedCatalogEntriesTableFilterComposer,
          $$SeedCatalogEntriesTableOrderingComposer,
          $$SeedCatalogEntriesTableAnnotationComposer,
          $$SeedCatalogEntriesTableCreateCompanionBuilder,
          $$SeedCatalogEntriesTableUpdateCompanionBuilder,
          (
            SeedCatalogEntry,
            BaseReferences<
              _$AppDatabase,
              $SeedCatalogEntriesTable,
              SeedCatalogEntry
            >,
          ),
          SeedCatalogEntry,
          PrefetchHooks Function()
        > {
  $$SeedCatalogEntriesTableTableManager(
    _$AppDatabase db,
    $SeedCatalogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeedCatalogEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeedCatalogEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeedCatalogEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> canonicalKey = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameLower = const Value.absent(),
                Value<String> aisleId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeedCatalogEntriesCompanion(
                canonicalKey: canonicalKey,
                nameEn: nameEn,
                nameLower: nameLower,
                aisleId: aisleId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String canonicalKey,
                required String nameEn,
                required String nameLower,
                required String aisleId,
                Value<int> rowid = const Value.absent(),
              }) => SeedCatalogEntriesCompanion.insert(
                canonicalKey: canonicalKey,
                nameEn: nameEn,
                nameLower: nameLower,
                aisleId: aisleId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SeedCatalogEntriesTable, SeedCatalogEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SeedCatalogEntriesTable,
                    SeedCatalogEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeedCatalogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeedCatalogEntriesTable,
      SeedCatalogEntry,
      $$SeedCatalogEntriesTableFilterComposer,
      $$SeedCatalogEntriesTableOrderingComposer,
      $$SeedCatalogEntriesTableAnnotationComposer,
      $$SeedCatalogEntriesTableCreateCompanionBuilder,
      $$SeedCatalogEntriesTableUpdateCompanionBuilder,
      (
        SeedCatalogEntry,
        BaseReferences<
          _$AppDatabase,
          $SeedCatalogEntriesTable,
          SeedCatalogEntry
        >,
      ),
      SeedCatalogEntry,
      PrefetchHooks Function()
    >;
typedef $$StarterCatalogEntriesTableCreateCompanionBuilder =
    StarterCatalogEntriesCompanion Function({
      required String country,
      required String language,
      required String json,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$StarterCatalogEntriesTableUpdateCompanionBuilder =
    StarterCatalogEntriesCompanion Function({
      Value<String> country,
      Value<String> language,
      Value<String> json,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$StarterCatalogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $StarterCatalogEntriesTable> {
  $$StarterCatalogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StarterCatalogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $StarterCatalogEntriesTable> {
  $$StarterCatalogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StarterCatalogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StarterCatalogEntriesTable> {
  $$StarterCatalogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StarterCatalogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StarterCatalogEntriesTable,
          StarterCatalogEntry,
          $$StarterCatalogEntriesTableFilterComposer,
          $$StarterCatalogEntriesTableOrderingComposer,
          $$StarterCatalogEntriesTableAnnotationComposer,
          $$StarterCatalogEntriesTableCreateCompanionBuilder,
          $$StarterCatalogEntriesTableUpdateCompanionBuilder,
          (
            StarterCatalogEntry,
            BaseReferences<
              _$AppDatabase,
              $StarterCatalogEntriesTable,
              StarterCatalogEntry
            >,
          ),
          StarterCatalogEntry,
          PrefetchHooks Function()
        > {
  $$StarterCatalogEntriesTableTableManager(
    _$AppDatabase db,
    $StarterCatalogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StarterCatalogEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$StarterCatalogEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$StarterCatalogEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> country = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StarterCatalogEntriesCompanion(
                country: country,
                language: language,
                json: json,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String country,
                required String language,
                required String json,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => StarterCatalogEntriesCompanion.insert(
                country: country,
                language: language,
                json: json,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StarterCatalogEntriesTable, StarterCatalogEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $StarterCatalogEntriesTable,
                    StarterCatalogEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StarterCatalogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StarterCatalogEntriesTable,
      StarterCatalogEntry,
      $$StarterCatalogEntriesTableFilterComposer,
      $$StarterCatalogEntriesTableOrderingComposer,
      $$StarterCatalogEntriesTableAnnotationComposer,
      $$StarterCatalogEntriesTableCreateCompanionBuilder,
      $$StarterCatalogEntriesTableUpdateCompanionBuilder,
      (
        StarterCatalogEntry,
        BaseReferences<
          _$AppDatabase,
          $StarterCatalogEntriesTable,
          StarterCatalogEntry
        >,
      ),
      StarterCatalogEntry,
      PrefetchHooks Function()
    >;
typedef $$SuggestCacheEntriesTableCreateCompanionBuilder =
    SuggestCacheEntriesCompanion Function({
      required String key,
      required String json,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$SuggestCacheEntriesTableUpdateCompanionBuilder =
    SuggestCacheEntriesCompanion Function({
      Value<String> key,
      Value<String> json,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$SuggestCacheEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SuggestCacheEntriesTable> {
  $$SuggestCacheEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SuggestCacheEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SuggestCacheEntriesTable> {
  $$SuggestCacheEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SuggestCacheEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuggestCacheEntriesTable> {
  $$SuggestCacheEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SuggestCacheEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuggestCacheEntriesTable,
          SuggestCacheEntry,
          $$SuggestCacheEntriesTableFilterComposer,
          $$SuggestCacheEntriesTableOrderingComposer,
          $$SuggestCacheEntriesTableAnnotationComposer,
          $$SuggestCacheEntriesTableCreateCompanionBuilder,
          $$SuggestCacheEntriesTableUpdateCompanionBuilder,
          (
            SuggestCacheEntry,
            BaseReferences<
              _$AppDatabase,
              $SuggestCacheEntriesTable,
              SuggestCacheEntry
            >,
          ),
          SuggestCacheEntry,
          PrefetchHooks Function()
        > {
  $$SuggestCacheEntriesTableTableManager(
    _$AppDatabase db,
    $SuggestCacheEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestCacheEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuggestCacheEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SuggestCacheEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestCacheEntriesCompanion(
                key: key,
                json: json,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String json,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SuggestCacheEntriesCompanion.insert(
                key: key,
                json: json,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuggestCacheEntriesTable, SuggestCacheEntry>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SuggestCacheEntriesTable,
                    SuggestCacheEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SuggestCacheEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuggestCacheEntriesTable,
      SuggestCacheEntry,
      $$SuggestCacheEntriesTableFilterComposer,
      $$SuggestCacheEntriesTableOrderingComposer,
      $$SuggestCacheEntriesTableAnnotationComposer,
      $$SuggestCacheEntriesTableCreateCompanionBuilder,
      $$SuggestCacheEntriesTableUpdateCompanionBuilder,
      (
        SuggestCacheEntry,
        BaseReferences<
          _$AppDatabase,
          $SuggestCacheEntriesTable,
          SuggestCacheEntry
        >,
      ),
      SuggestCacheEntry,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$HousesTableTableManager get houses =>
      $$HousesTableTableManager(_db, _db.houses);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$ListsTableTableManager get lists =>
      $$ListsTableTableManager(_db, _db.lists);
  $$StoresTableTableManager get stores =>
      $$StoresTableTableManager(_db, _db.stores);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$HistoryEntriesTableTableManager get historyEntries =>
      $$HistoryEntriesTableTableManager(_db, _db.historyEntries);
  $$ItemPrefsTableTableManager get itemPrefs =>
      $$ItemPrefsTableTableManager(_db, _db.itemPrefs);
  $$PendingOpsTableTableManager get pendingOps =>
      $$PendingOpsTableTableManager(_db, _db.pendingOps);
  $$SyncStatesTableTableManager get syncStates =>
      $$SyncStatesTableTableManager(_db, _db.syncStates);
  $$LocalSettingsTableTableManager get localSettings =>
      $$LocalSettingsTableTableManager(_db, _db.localSettings);
  $$SeedCatalogEntriesTableTableManager get seedCatalogEntries =>
      $$SeedCatalogEntriesTableTableManager(_db, _db.seedCatalogEntries);
  $$StarterCatalogEntriesTableTableManager get starterCatalogEntries =>
      $$StarterCatalogEntriesTableTableManager(_db, _db.starterCatalogEntries);
  $$SuggestCacheEntriesTableTableManager get suggestCacheEntries =>
      $$SuggestCacheEntriesTableTableManager(_db, _db.suggestCacheEntries);
}
