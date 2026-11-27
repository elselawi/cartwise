import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

part 'database.g.dart';

DatabaseConnection _openConnection() {
  if (kIsWeb) {
    return driftDatabase(
      name: 'cartwise',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.dart.js'),
      ),
    );
  }
  return driftDatabase(name: 'cartwise');
}

class Houses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ownerId => text()();
  TextColumn get countryCode => text()();
  IntColumn get cityGeonameId => integer()();
  TextColumn get cityName => text()();
  TextColumn get currency => text()();
  IntColumn get currencyExp => integer()();
  TextColumn get language => text()();
  TextColumn get timezone => text()();
  TextColumn get profileJson => text().withDefault(const Constant('{}'))();
  TextColumn get dietJson => text().withDefault(const Constant('[]'))();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();
  IntColumn get aiBudgetUsdMicros =>
      integer().withDefault(const Constant(3000000))();
  TextColumn get aiState => text().withDefault(const Constant('no_key'))();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Members extends Table {
  TextColumn get houseId => text()();
  TextColumn get userId => text()();
  TextColumn get role => text()();
  IntColumn get joinedAt => integer()();
  TextColumn get displayName => text()();
  TextColumn get color => text()();
  IntColumn get removedAt => integer().nullable()();
  IntColumn get seq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {houseId, userId};
}

@DataClassName('ListEntry')
class Lists extends Table {
  TextColumn get id => text()();
  TextColumn get houseId => text()();
  TextColumn get name => text()();
  TextColumn get emoji => text().withDefault(const Constant('🛒'))();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Stores extends Table {
  TextColumn get id => text()();
  TextColumn get houseId => text()();
  TextColumn get name => text()();
  TextColumn get sectionOrderJson => text()();
  IntColumn get tripsLearned => integer().withDefault(const Constant(0))();
  IntColumn get lastUsedAt => integer().nullable()();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Items extends Table {
  TextColumn get id => text()();
  TextColumn get houseId => text()();
  TextColumn get listId => text()();
  TextColumn get rawText => text()();
  TextColumn get name => text()();
  TextColumn get nameSource => text().withDefault(const Constant('raw'))();
  TextColumn get nameEn => text().nullable()();
  TextColumn get canonicalKey => text().nullable()();
  RealColumn get quantity => real().nullable()();
  TextColumn get unit => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get aisleId => text().withDefault(const Constant('other'))();
  TextColumn get aisleSource => text().withDefault(const Constant('local'))();
  RealColumn get aisleConf => real().nullable()();
  RealColumn get importance => real().nullable()();
  TextColumn get importanceLevel => text().nullable()();
  TextColumn get importanceSource => text().nullable()();
  IntColumn get priceTypMinor => integer().nullable()();
  IntColumn get priceLowMinor => integer().nullable()();
  IntColumn get priceHighMinor => integer().nullable()();
  RealColumn get priceBasisValue => real().nullable()();
  TextColumn get priceBasisUnit => text().nullable()();
  RealColumn get pricePieceG => real().nullable()();
  TextColumn get priceSource => text().nullable()();
  RealColumn get priceConf => real().nullable()();
  TextColumn get altJson => text().nullable()();
  TextColumn get dupOf => text().nullable()();
  TextColumn get photoKey => text().nullable()();
  TextColumn get photoSource => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))();
  TextColumn get checkedBy => text().nullable()();
  IntColumn get checkedAt => integer().nullable()();
  IntColumn get pricePaidMinor => integer().nullable()();
  TextColumn get tripId => text().nullable()();
  TextColumn get enrichState => text().withDefault(const Constant('none'))();
  IntColumn get enrichAttempts => integer().withDefault(const Constant(0))();
  BoolColumn get needsClarification =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get dietConflict => boolean().withDefault(const Constant(false))();
  TextColumn get createdBy => text()();
  TextColumn get clocksJson => text().withDefault(const Constant('{}'))();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Trips extends Table {
  TextColumn get id => text()();
  TextColumn get houseId => text()();
  TextColumn get storeId => text().nullable()();
  TextColumn get listId => text().nullable()();
  TextColumn get status => text()();
  TextColumn get startedBy => text()();
  IntColumn get startedAt => integer()();
  IntColumn get endedAt => integer().nullable()();
  IntColumn get budgetMinor => integer().nullable()();
  IntColumn get estTotalMinor => integer().nullable()();
  IntColumn get actualTotalMinor => integer().nullable()();
  IntColumn get itemsBought => integer().nullable()();
  IntColumn get itemsMissing => integer().nullable()();
  TextColumn get claimsJson => text().withDefault(const Constant('{}'))();
  TextColumn get checkOrderJson => text().withDefault(const Constant('[]'))();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();
  IntColumn get deletedAt => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class HistoryEntries extends Table {
  TextColumn get id => text()();
  TextColumn get houseId => text()();
  TextColumn get canonicalKey => text()();
  TextColumn get name => text()();
  TextColumn get aisleId => text()();
  RealColumn get quantity => real().nullable()();
  TextColumn get unit => text().nullable()();
  IntColumn get pricePaidMinor => integer().nullable()();
  RealColumn get priceBasisValue => real().nullable()();
  TextColumn get priceBasisUnit => text().nullable()();
  TextColumn get currency => text()();
  IntColumn get currencyExp => integer()();
  IntColumn get boughtAt => integer()();
  TextColumn get tripId => text().nullable()();
  IntColumn get seq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class ItemPrefs extends Table {
  TextColumn get houseId => text()();
  TextColumn get canonicalKey => text()();
  TextColumn get preferredBrand => text().nullable()();
  IntColumn get altDismissedAt => integer().nullable()();
  IntColumn get restockSnoozedUntil => integer().nullable()();
  IntColumn get seq => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {houseId, canonicalKey};
}

class PendingOps extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get mutationId => text()();
  TextColumn get houseId => text()();
  TextColumn get type => text()();
  TextColumn get hlc => text()();
  TextColumn get dataJson => text()();
  IntColumn get createdAt => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
}

class SyncStates extends Table {
  TextColumn get houseId => text()();
  TextColumn get cursor => text().nullable()();
  IntColumn get lastSyncedAt => integer().nullable()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {houseId};
}

class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class SeedCatalogEntries extends Table {
  TextColumn get canonicalKey => text()();
  TextColumn get nameEn => text()();
  TextColumn get nameLower => text()();
  TextColumn get aisleId => text()();

  @override
  Set<Column> get primaryKey => {canonicalKey};
}

class StarterCatalogEntries extends Table {
  TextColumn get country => text()();
  TextColumn get language => text()();
  TextColumn get json => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {country, language};
}

class SuggestCacheEntries extends Table {
  TextColumn get key => text()();
  TextColumn get json => text()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Houses,
    Members,
    Lists,
    Stores,
    Items,
    Trips,
    HistoryEntries,
    ItemPrefs,
    PendingOps,
    SyncStates,
    LocalSettings,
    SeedCatalogEntries,
    StarterCatalogEntries,
    SuggestCacheEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.open() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> applyChanges(
    String houseId,
    Map<String, dynamic> changes, {
    String? cursor,
    bool hasMore = false,
  }) async {
    await transaction(() async {
      final house = changes['house'];
      if (house is Map<String, dynamic>) await _upsertHouse(house);
      for (final raw in _listOf(changes['members'])) {
        await _upsertMember(houseId, raw);
      }
      for (final raw in _listOf(changes['lists'])) {
        await _upsertList(houseId, raw);
      }
      for (final raw in _listOf(changes['stores'])) {
        await _upsertStore(houseId, raw);
      }
      for (final raw in _listOf(changes['items'])) {
        await _upsertItem(houseId, raw);
      }
      for (final raw in _listOf(changes['trips'])) {
        await _upsertTrip(houseId, raw);
      }
      for (final raw in _listOf(changes['history'])) {
        await _upsertHistory(houseId, raw);
      }
      for (final raw in _listOf(changes['prefs'])) {
        await _upsertPref(houseId, raw);
      }
      if (cursor != null) {
        await into(syncStates).insertOnConflictUpdate(
          SyncStatesCompanion.insert(
            houseId: houseId,
            cursor: Value(cursor),
            lastSyncedAt: Value(DateTime.now().millisecondsSinceEpoch),
            schemaVersion: const Value(1),
          ),
        );
      }
    });
  }

  List<Map<String, dynamic>> _listOf(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
  }

  Future<void> _upsertHouse(Map<String, dynamic> h) async {
    await into(houses).insertOnConflictUpdate(
      HousesCompanion.insert(
        id: h['id'] as String,
        name: h['name'] as String,
        ownerId: h['ownerId'] as String,
        countryCode: h['countryCode'] as String,
        cityGeonameId: (h['cityGeonameId'] as num).toInt(),
        cityName: h['cityName'] as String,
        currency: h['currency'] as String,
        currencyExp: (h['currencyExp'] as num).toInt(),
        language: h['language'] as String,
        timezone: h['timezone'] as String,
        profileJson: Value(jsonEncode(h['profile'] ?? {})),
        dietJson: Value(jsonEncode(h['diet'] ?? [])),
        settingsJson: Value(jsonEncode(h['settings'] ?? {})),
        aiBudgetUsdMicros: Value(
          (h['aiBudgetUsdMicros'] as num?)?.toInt() ?? 3000000,
        ),
        aiState: Value(h['aiState'] as String? ?? 'no_key'),
        seq: Value((h['seq'] as num?)?.toInt() ?? 0),
        createdAt: (h['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (h['updatedAt'] as num?)?.toInt() ?? 0,
        deletedAt: Value((h['deletedAt'] as num?)?.toInt()),
      ),
    );
  }

  Future<void> _upsertMember(String houseId, Map<String, dynamic> m) async {
    await into(members).insertOnConflictUpdate(
      MembersCompanion.insert(
        houseId: houseId,
        userId: m['userId'] as String,
        role: m['role'] as String? ?? 'member',
        joinedAt: (m['joinedAt'] as num?)?.toInt() ?? 0,
        displayName: m['displayName'] as String? ?? '',
        color: m['color'] as String? ?? '#2E7D5B',
        removedAt: Value((m['removedAt'] as num?)?.toInt()),
        seq: Value((m['seq'] as num?)?.toInt() ?? 0),
      ),
    );
  }

  Future<void> _upsertList(String houseId, Map<String, dynamic> l) async {
    await into(lists).insertOnConflictUpdate(
      ListsCompanion.insert(
        id: l['id'] as String,
        houseId: houseId,
        name: l['name'] as String,
        emoji: Value(l['emoji'] as String? ?? '🛒'),
        sort: Value((l['sort'] as num?)?.toInt() ?? 0),
        seq: Value((l['seq'] as num?)?.toInt() ?? 0),
        updatedAt: (l['updatedAt'] as num?)?.toInt() ?? 0,
        deletedAt: Value((l['deletedAt'] as num?)?.toInt()),
      ),
    );
  }

  Future<void> _upsertStore(String houseId, Map<String, dynamic> s) async {
    await into(stores).insertOnConflictUpdate(
      StoresCompanion.insert(
        id: s['id'] as String,
        houseId: houseId,
        name: s['name'] as String,
        sectionOrderJson: jsonEncode(s['sectionOrder'] ?? []),
        tripsLearned: Value((s['tripsLearned'] as num?)?.toInt() ?? 0),
        lastUsedAt: Value((s['lastUsedAt'] as num?)?.toInt()),
        seq: Value((s['seq'] as num?)?.toInt() ?? 0),
        updatedAt: (s['updatedAt'] as num?)?.toInt() ?? 0,
        deletedAt: Value((s['deletedAt'] as num?)?.toInt()),
      ),
    );
  }

  Future<bool> _hasPendingFor(String houseId, String itemId) async {
    final ops = await (select(
      pendingOps,
    )..where((o) => o.houseId.equals(houseId) & o.type.like('item.%'))).get();
    for (final op in ops) {
      try {
        final data = jsonDecode(op.dataJson) as Map<String, dynamic>;
        if (data['id'] == itemId ||
            data['keepId'] == itemId ||
            data['dropId'] == itemId) {
          return true;
        }
      } catch (_) {
        // ignore malformed local ops
      }
    }
    return false;
  }

  Future<void> _upsertItem(String houseId, Map<String, dynamic> i) async {
    final id = i['id'] as String;
    if (await _hasPendingFor(houseId, id)) return;
    if (i['deletedAt'] != null) {
      await (update(items)..where((t) => t.id.equals(id))).write(
        ItemsCompanion(deletedAt: Value((i['deletedAt'] as num).toInt())),
      );
      return;
    }
    await into(items).insertOnConflictUpdate(
      ItemsCompanion.insert(
        id: id,
        houseId: houseId,
        listId: i['listId'] as String,
        rawText: i['rawText'] as String? ?? '',
        name: i['name'] as String,
        nameSource: Value(i['nameSource'] as String? ?? 'raw'),
        nameEn: Value(i['nameEn'] as String?),
        canonicalKey: Value(i['canonicalKey'] as String?),
        quantity: Value((i['quantity'] as num?)?.toDouble()),
        unit: Value(i['unit'] as String?),
        note: Value(i['note'] as String?),
        aisleId: Value(i['aisleId'] as String? ?? 'other'),
        aisleSource: Value(i['aisleSource'] as String? ?? 'local'),
        aisleConf: Value((i['aisleConf'] as num?)?.toDouble()),
        importance: Value((i['importance'] as num?)?.toDouble()),
        importanceLevel: Value(i['importanceLevel'] as String?),
        importanceSource: Value(i['importanceSource'] as String?),
        priceTypMinor: Value((i['priceTypMinor'] as num?)?.toInt()),
        priceLowMinor: Value((i['priceLowMinor'] as num?)?.toInt()),
        priceHighMinor: Value((i['priceHighMinor'] as num?)?.toInt()),
        priceBasisValue: Value((i['priceBasisValue'] as num?)?.toDouble()),
        priceBasisUnit: Value(i['priceBasisUnit'] as String?),
        pricePieceG: Value((i['pricePieceG'] as num?)?.toDouble()),
        priceSource: Value(i['priceSource'] as String?),
        priceConf: Value((i['priceConf'] as num?)?.toDouble()),
        altJson: Value(i['alt'] == null ? null : jsonEncode(i['alt'])),
        dupOf: Value(i['dupOf'] as String?),
        photoKey: Value(i['photoKey'] as String?),
        photoSource: Value(i['photoSource'] as String?),
        status: Value(i['status'] as String? ?? 'open'),
        checkedBy: Value(i['checkedBy'] as String?),
        checkedAt: Value((i['checkedAt'] as num?)?.toInt()),
        pricePaidMinor: Value((i['pricePaidMinor'] as num?)?.toInt()),
        tripId: Value(i['tripId'] as String?),
        enrichState: Value(i['enrichState'] as String? ?? 'none'),
        enrichAttempts: Value((i['enrichAttempts'] as num?)?.toInt() ?? 0),
        needsClarification: Value(i['needsClarification'] as bool? ?? false),
        dietConflict: Value(i['dietConflict'] as bool? ?? false),
        createdBy: i['createdBy'] as String? ?? '',
        clocksJson: Value(jsonEncode(i['clocks'] ?? {})),
        seq: Value((i['seq'] as num?)?.toInt() ?? 0),
        createdAt: (i['createdAt'] as num?)?.toInt() ?? 0,
        updatedAt: (i['updatedAt'] as num?)?.toInt() ?? 0,
        deletedAt: const Value(null),
      ),
    );
  }

  Future<void> _upsertTrip(String houseId, Map<String, dynamic> t) async {
    await into(trips).insertOnConflictUpdate(
      TripsCompanion.insert(
        id: t['id'] as String,
        houseId: houseId,
        storeId: Value(t['storeId'] as String?),
        listId: Value(t['listId'] as String?),
        status: t['status'] as String,
        startedBy: t['startedBy'] as String,
        startedAt: (t['startedAt'] as num?)?.toInt() ?? 0,
        endedAt: Value((t['endedAt'] as num?)?.toInt()),
        budgetMinor: Value((t['budgetMinor'] as num?)?.toInt()),
        estTotalMinor: Value((t['estTotalMinor'] as num?)?.toInt()),
        actualTotalMinor: Value((t['actualTotalMinor'] as num?)?.toInt()),
        itemsBought: Value((t['itemsBought'] as num?)?.toInt()),
        itemsMissing: Value((t['itemsMissing'] as num?)?.toInt()),
        claimsJson: Value(jsonEncode(t['claims'] ?? {})),
        checkOrderJson: Value(jsonEncode(t['checkOrder'] ?? [])),
        seq: Value((t['seq'] as num?)?.toInt() ?? 0),
        updatedAt: (t['updatedAt'] as num?)?.toInt() ?? 0,
        deletedAt: Value((t['deletedAt'] as num?)?.toInt()),
      ),
    );
  }

  Future<void> _upsertHistory(String houseId, Map<String, dynamic> h) async {
    await into(historyEntries).insertOnConflictUpdate(
      HistoryEntriesCompanion.insert(
        id: h['id'] as String,
        houseId: houseId,
        canonicalKey: h['canonicalKey'] as String,
        name: h['name'] as String,
        aisleId: h['aisleId'] as String? ?? 'other',
        quantity: Value((h['quantity'] as num?)?.toDouble()),
        unit: Value(h['unit'] as String?),
        pricePaidMinor: Value((h['pricePaidMinor'] as num?)?.toInt()),
        priceBasisValue: Value((h['priceBasisValue'] as num?)?.toDouble()),
        priceBasisUnit: Value(h['priceBasisUnit'] as String?),
        currency: h['currency'] as String? ?? 'USD',
        currencyExp: (h['currencyExp'] as num?)?.toInt() ?? 2,
        boughtAt: (h['boughtAt'] as num?)?.toInt() ?? 0,
        tripId: Value(h['tripId'] as String?),
        seq: Value((h['seq'] as num?)?.toInt() ?? 0),
      ),
    );
  }

  Future<void> _upsertPref(String houseId, Map<String, dynamic> p) async {
    await into(itemPrefs).insertOnConflictUpdate(
      ItemPrefsCompanion.insert(
        houseId: houseId,
        canonicalKey: p['canonicalKey'] as String,
        preferredBrand: Value(p['preferredBrand'] as String?),
        altDismissedAt: Value((p['altDismissedAt'] as num?)?.toInt()),
        restockSnoozedUntil: Value((p['restockSnoozedUntil'] as num?)?.toInt()),
        seq: Value((p['seq'] as num?)?.toInt() ?? 0),
        updatedAt: (p['updatedAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  Stream<House?> watchHouse(String id) =>
      (select(houses)..where((h) => h.id.equals(id))).watchSingleOrNull();

  Stream<List<House>> watchHouses() =>
      (select(houses)
            ..where((h) => h.deletedAt.isNull())
            ..orderBy([(h) => OrderingTerm.asc(h.createdAt)]))
          .watch();

  Future<House?> houseById(String id) =>
      (select(houses)..where((h) => h.id.equals(id))).getSingleOrNull();

  Stream<List<Member>> watchMembers(String houseId) => (select(
    members,
  )..where((m) => m.houseId.equals(houseId) & m.removedAt.isNull())).watch();

  Stream<List<ListEntry>> watchLists(String houseId) =>
      (select(lists)
            ..where((l) => l.houseId.equals(houseId) & l.deletedAt.isNull())
            ..orderBy([(l) => OrderingTerm.asc(l.sort)]))
          .watch();

  Future<List<ListEntry>> listsFor(String houseId) =>
      (select(lists)
            ..where((l) => l.houseId.equals(houseId) & l.deletedAt.isNull())
            ..orderBy([(l) => OrderingTerm.asc(l.sort)]))
          .get();

  Stream<List<Store>> watchStores(String houseId) =>
      (select(stores)
            ..where((s) => s.houseId.equals(houseId) & s.deletedAt.isNull())
            ..orderBy([(s) => OrderingTerm.asc(s.name)]))
          .watch();

  Stream<List<Item>> watchOpenItems(String houseId, String listId) =>
      (select(items)
            ..where(
              (i) =>
                  i.houseId.equals(houseId) &
                  i.listId.equals(listId) &
                  i.deletedAt.isNull() &
                  i.status.equals('open'),
            )
            ..orderBy([
              (i) => OrderingTerm.asc(i.aisleId),
              (i) => OrderingTerm.asc(i.createdAt),
            ]))
          .watch();

  Stream<List<Item>> watchTripItems(String houseId, String tripId) =>
      (select(items)
            ..where(
              (i) =>
                  i.houseId.equals(houseId) &
                  i.tripId.equals(tripId) &
                  i.deletedAt.isNull(),
            )
            ..orderBy([(i) => OrderingTerm.asc(i.aisleId)]))
          .watch();

  Stream<Trip?> watchActiveTrip(String houseId) =>
      (select(trips)
            ..where(
              (t) =>
                  t.houseId.equals(houseId) &
                  t.status.equals('active') &
                  t.deletedAt.isNull(),
            )
            ..limit(1))
          .watchSingleOrNull();

  Future<Trip?> activeTrip(String houseId) =>
      (select(trips)
            ..where(
              (t) =>
                  t.houseId.equals(houseId) &
                  t.status.equals('active') &
                  t.deletedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<List<Trip>> finishedTrips(String houseId, {int limit = 10}) =>
      (select(trips)
            ..where(
              (t) =>
                  t.houseId.equals(houseId) &
                  t.status.equals('finished') &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(limit))
          .get();

  Stream<List<Trip>> watchFinishedTrips(String houseId, {int limit = 10}) =>
      (select(trips)
            ..where(
              (t) =>
                  t.houseId.equals(houseId) &
                  t.status.equals('finished') &
                  t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
            ..limit(limit))
          .watch();

  Stream<List<HistoryEntry>> watchHistory(String houseId, {int limit = 200}) =>
      (select(historyEntries)
            ..where((h) => h.houseId.equals(houseId))
            ..orderBy([(h) => OrderingTerm.desc(h.boughtAt)])
            ..limit(limit))
          .watch();

  Future<List<HistoryEntry>> historyFor(
    String houseId, {
    int months = 12,
  }) async {
    final since = DateTime.now()
        .subtract(Duration(days: months * 31))
        .millisecondsSinceEpoch;
    return (select(historyEntries)..where(
          (h) =>
              h.houseId.equals(houseId) &
              h.boughtAt.isBiggerOrEqualValue(since),
        ))
        .get();
  }

  Stream<List<ItemPref>> watchPrefs(String houseId) =>
      (select(itemPrefs)..where((p) => p.houseId.equals(houseId))).watch();

  Future<String?> getSetting(String key) async {
    final row = await (select(
      localSettings,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) => into(localSettings)
      .insertOnConflictUpdate(
        LocalSettingsCompanion.insert(key: key, value: value),
      );

  Future<void> deleteSetting(String key) =>
      (delete(localSettings)..where((s) => s.key.equals(key))).go();

  Future<String?> syncCursor(String houseId) async {
    final row = await (select(
      syncStates,
    )..where((s) => s.houseId.equals(houseId))).getSingleOrNull();
    return row?.cursor;
  }

  Future<void> clearSyncedData() async {
    final pending = await select(pendingOps).get();
    final itemIds = <String>{};
    final listIds = <String>{};
    final storeIds = <String>{};
    final tripIds = <String>{};
    void take(Map<String, dynamic> data, String key, Set<String> target) {
      final value = data[key];
      if (value is String && value.isNotEmpty) target.add(value);
    }

    for (final op in pending) {
      Map<String, dynamic> data;
      try {
        data = (jsonDecode(op.dataJson) as Map).cast<String, dynamic>();
      } catch (_) {
        continue;
      }
      if (op.type.startsWith('item.')) {
        take(data, 'id', itemIds);
        take(data, 'keepId', itemIds);
        take(data, 'dropId', itemIds);
      } else if (op.type.startsWith('list.')) {
        take(data, 'id', listIds);
      } else if (op.type.startsWith('store.')) {
        take(data, 'id', storeIds);
      } else if (op.type == 'trip.start') {
        take(data, 'id', tripIds);
      } else if (op.type.startsWith('trip.')) {
        take(data, 'tripId', tripIds);
      }
    }

    await transaction(() async {
      // Keep local rows that still have queued mutations; they are re-sent
      // after the full pull instead of being lost with the old cursor.
      if (itemIds.isEmpty) {
        await delete(items).go();
      } else {
        await (delete(items)..where((i) => i.id.isNotIn(itemIds))).go();
      }
      if (listIds.isEmpty) {
        await delete(lists).go();
      } else {
        await (delete(lists)..where((l) => l.id.isNotIn(listIds))).go();
      }
      if (storeIds.isEmpty) {
        await delete(stores).go();
      } else {
        await (delete(stores)..where((s) => s.id.isNotIn(storeIds))).go();
      }
      if (tripIds.isEmpty) {
        await delete(trips).go();
      } else {
        await (delete(trips)..where((t) => t.id.isNotIn(tripIds))).go();
      }
      await delete(historyEntries).go();
      await delete(members).go();
      await delete(itemPrefs).go();
      await delete(houses).go();
      await delete(syncStates).go();
    });
  }

  Future<SeedCatalogEntry?> lookupSeed(
    String text, {
    String? country,
    String? language,
  }) async {
    final normalized = text.toLowerCase().trim();
    if (normalized.isEmpty) return null;
    final entries = <SeedCatalogEntry>[
      ...await select(seedCatalogEntries).get(),
      ...await _starterEntries(country, language),
    ];
    final queryWords = normalized
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    SeedCatalogEntry? best;
    var bestScore = -1;
    for (final entry in entries) {
      final nameWords = entry.nameLower
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty);
      if (nameWords.isEmpty) continue;
      if (!nameWords.every(
        (word) => queryWords.any((q) => _sameWord(word, q)),
      )) {
        continue;
      }
      final score = normalized == entry.nameLower
          ? 1000 + entry.nameLower.length
          : 500 + entry.nameLower.length;
      if (score > bestScore) {
        best = entry;
        bestScore = score;
      }
    }
    return best;
  }

  Future<List<SeedCatalogEntry>> suggestSeed(
    String prefix, {
    int limit = 6,
    String? country,
    String? language,
  }) async {
    final normalized = prefix.toLowerCase().trim();
    if (normalized.isEmpty) return Future.value(const []);
    final rows =
        await customSelect(
              'SELECT * FROM seed_catalog_entries WHERE name_lower LIKE ?1 OR ?2 LIKE name_lower || \'%\' LIMIT ?3',
              variables: [
                Variable.withString('$normalized%'),
                Variable.withString(normalized),
                Variable.withInt(limit),
              ],
              readsFrom: {seedCatalogEntries},
            )
            .map(
              (row) => SeedCatalogEntry(
                canonicalKey: row.read<String>('canonical_key'),
                nameEn: row.read<String>('name_en'),
                nameLower: row.read<String>('name_lower'),
                aisleId: row.read<String>('aisle_id'),
              ),
            )
            .get();
    final starter = (await _starterEntries(country, language)).where((entry) {
      return entry.nameLower.startsWith(normalized) ||
          normalized.startsWith(entry.nameLower);
    });
    final seen = rows.map((e) => e.canonicalKey).toSet();
    final merged = [...rows];
    for (final entry in starter) {
      if (seen.add(entry.canonicalKey)) merged.add(entry);
      if (merged.length >= limit) break;
    }
    return merged.take(limit).toList();
  }

  Future<List<SeedCatalogEntry>> _starterEntries(
    String? country,
    String? language,
  ) async {
    if (country == null || country.isEmpty) return const [];
    final rows = await (select(
      starterCatalogEntries,
    )..where((s) => s.country.equals(country.toUpperCase()))).get();
    final out = <SeedCatalogEntry>[];
    for (final row in rows) {
      if (language != null && language.isNotEmpty && row.language != language) {
        continue;
      }
      try {
        final decoded = jsonDecode(row.json);
        final items = decoded is Map<String, dynamic>
            ? (decoded['items'] as List? ?? const [])
            : (decoded is List ? decoded : const []);
        for (final raw in items.whereType<Map>()) {
          final name = raw['n'] as String?;
          if (name == null || name.isEmpty) continue;
          out.add(
            SeedCatalogEntry(
              canonicalKey: raw['k'] as String? ?? name.toLowerCase(),
              nameEn: name,
              nameLower: name.toLowerCase(),
              aisleId: raw['a'] as String? ?? 'other',
            ),
          );
        }
      } catch (_) {
        // A corrupt cache is ignored; the bundled seed catalog still works.
      }
    }
    return out;
  }

  bool _sameWord(String a, String b) {
    if (a == b) return true;
    bool joins(Set<String> variants, String other) => variants.contains(other);
    Set<String> variants(String word) => {
      word,
      if (word.endsWith('ies') && word.length > 3)
        '${word.substring(0, word.length - 3)}y',
      if (word.endsWith('es') && word.length > 2)
        word.substring(0, word.length - 2),
      if (word.endsWith('s') && word.length > 2)
        word.substring(0, word.length - 1),
    };
    return joins(variants(a), b) || joins(variants(b), a);
  }

  Future<int> seedCatalogCount() async {
    final count = countAll();
    final row = await (selectOnly(
      seedCatalogEntries,
    )..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<List<StarterCatalogEntry>> starterCatalogs(String country) => (select(
    starterCatalogEntries,
  )..where((s) => s.country.equals(country))).get();

  Future<void> putStarterCatalog(
    String country,
    String language,
    String json,
  ) => into(starterCatalogEntries).insertOnConflictUpdate(
    StarterCatalogEntriesCompanion.insert(
      country: country,
      language: language,
      json: json,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    ),
  );

  Future<void> cacheSuggestions(String key, String json) =>
      into(suggestCacheEntries).insertOnConflictUpdate(
        SuggestCacheEntriesCompanion.insert(
          key: key,
          json: json,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

  Future<String?> cachedSuggestions(String key) async {
    final row = await (select(
      suggestCacheEntries,
    )..where((s) => s.key.equals(key))).getSingleOrNull();
    return row?.json;
  }
}

extension ItemQueries on AppDatabase {
  Stream<Item?> watchItem(String id) =>
      (select(items)..where((i) => i.id.equals(id))).watchSingleOrNull();

  Future<Item?> itemById(String id) =>
      (select(items)..where((i) => i.id.equals(id))).getSingleOrNull();

  Future<List<Item>> openItems(String houseId, String listId) =>
      (select(items)..where(
            (i) =>
                i.houseId.equals(houseId) &
                i.listId.equals(listId) &
                i.deletedAt.isNull() &
                i.status.equals('open'),
          ))
          .get();

  Future<List<HistoryEntry>> historyForKey(
    String houseId,
    String canonicalKey,
  ) =>
      (select(historyEntries)
            ..where(
              (h) =>
                  h.houseId.equals(houseId) &
                  h.canonicalKey.equals(canonicalKey),
            )
            ..orderBy([(h) => OrderingTerm.desc(h.boughtAt)])
            ..limit(20))
          .get();
}

extension StatusQueries on AppDatabase {
  Stream<List<Item>> watchItemsByStatus(
    String houseId,
    String listId,
    String status,
  ) =>
      (select(items)
            ..where(
              (i) =>
                  i.houseId.equals(houseId) &
                  i.listId.equals(listId) &
                  i.deletedAt.isNull() &
                  i.status.equals(status),
            )
            ..orderBy([(i) => OrderingTerm.asc(i.aisleId)]))
          .watch();
}
