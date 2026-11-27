import 'dart:convert';

import 'package:drift/drift.dart';

import '../ids.dart';
import '../quantity.dart';
import 'database.dart';

/// Every local write goes into drift and the outbox in one transaction.
extension LocalMutations on AppDatabase {
  Future<void> _addOp({
    required String houseId,
    required String type,
    required String hlc,
    required Map<String, dynamic> data,
  }) async {
    await into(pendingOps).insert(
      PendingOpsCompanion.insert(
        mutationId: ulid(),
        houseId: houseId,
        type: type,
        hlc: hlc,
        dataJson: jsonEncode(data),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<Item> createLocalItem({
    required String houseId,
    required String listId,
    required String rawText,
    required String name,
    required String createdBy,
    required String hlc,
    String? aisleId,
    String aisleSource = 'local',
    double? quantity,
    String? unit,
    String? note,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = ulid();
    final parsed = parseQuantityPrefix(rawText);
    final qty = quantity ?? parsed.quantity;
    final unitId = unit ?? parsed.unit?.id;
    final item = ItemsCompanion.insert(
      id: id,
      houseId: houseId,
      listId: listId,
      rawText: rawText.length > 160 ? rawText.substring(0, 160) : rawText,
      name: name,
      quantity: Value(qty),
      unit: Value(unitId),
      note: Value(note),
      aisleId: Value(aisleId ?? 'other'),
      aisleSource: Value(aisleSource),
      enrichState: const Value('pending'),
      createdBy: createdBy,
      clocksJson: Value(jsonEncode({'created': hlc, 'deleted': hlc})),
      createdAt: now,
      updatedAt: now,
    );
    await transaction(() async {
      await into(items).insert(item);
      await _addOp(
        houseId: houseId,
        type: 'item.create',
        hlc: hlc,
        data: {
          'id': id,
          'listId': listId,
          'rawText': rawText,
          'name': name,
          'quantity': ?qty,
          'unit': ?unitId,
          'aisleId': ?aisleId,
          'aisleSource': aisleSource,
          'note': ?note,
        },
      );
    });
    return (select(items)..where((i) => i.id.equals(id))).getSingle();
  }

  Future<void> patchLocalItem({
    required String houseId,
    required String itemId,
    required Map<String, dynamic> fields,
    required String hlc,
    String? userId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = await (select(items)..where((i) => i.id.equals(itemId))).getSingleOrNull();
    if (existing == null) return;
    final companion = ItemsCompanion(
      name: fields.containsKey('name') ? Value(fields['name'] as String) : const Value.absent(),
      nameSource: fields.containsKey('name') ? const Value('user') : const Value.absent(),
      quantity: fields.containsKey('quantity')
          ? Value((fields['quantity'] as num?)?.toDouble())
          : const Value.absent(),
      unit: fields.containsKey('unit') ? Value(fields['unit'] as String?) : const Value.absent(),
      note: fields.containsKey('note') ? Value(fields['note'] as String?) : const Value.absent(),
      aisleId: fields.containsKey('aisleId')
          ? Value(fields['aisleId'] as String)
          : const Value.absent(),
      aisleSource:
          fields.containsKey('aisleId') ? const Value('user') : const Value.absent(),
      importanceLevel: fields.containsKey('importanceLevel')
          ? Value(fields['importanceLevel'] as String)
          : const Value.absent(),
      importanceSource:
          fields.containsKey('importanceLevel') ? const Value('user') : const Value.absent(),
      priceTypMinor: fields.containsKey('priceTypMinor')
          ? Value((fields['priceTypMinor'] as num?)?.toInt())
          : const Value.absent(),
      priceSource:
          fields.containsKey('priceTypMinor') ? const Value('user') : const Value.absent(),
      pricePaidMinor: fields.containsKey('pricePaidMinor')
          ? Value((fields['pricePaidMinor'] as num?)?.toInt())
          : const Value.absent(),
      status: fields.containsKey('status') ? Value(fields['status'] as String) : const Value.absent(),
      listId: fields.containsKey('listId') ? Value(fields['listId'] as String) : const Value.absent(),
      photoKey:
          fields.containsKey('photoKey') ? Value(fields['photoKey'] as String?) : const Value.absent(),
      updatedAt: Value(now),
    );
    await transaction(() async {
      await (update(items)..where((i) => i.id.equals(itemId))).write(companion);
      if (fields['status'] != null) {
        final status = fields['status'] as String;
        final trip = await activeTrip(houseId);
        if (status == 'checked') {
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(
              checkedBy: Value(userId),
              checkedAt: Value(now),
              tripId: Value(trip?.id),
            ),
          );
        } else if (status == 'not_found') {
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            ItemsCompanion(
              checkedBy: const Value(null),
              checkedAt: Value(now),
              tripId: Value(trip?.id),
            ),
          );
        } else {
          await (update(items)..where((i) => i.id.equals(itemId))).write(
            const ItemsCompanion(
              checkedBy: Value(null),
              checkedAt: Value(null),
              tripId: Value(null),
            ),
          );
        }
      }
      await _addOp(
        houseId: houseId,
        type: 'item.patch',
        hlc: hlc,
        data: {'id': itemId, 'fields': fields},
      );
    });
  }

  Future<void> deleteLocalItem({
    required String houseId,
    required String itemId,
    required String hlc,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (update(items)..where((i) => i.id.equals(itemId)))
          .write(ItemsCompanion(deletedAt: Value(now)));
      await _addOp(houseId: houseId, type: 'item.delete', hlc: hlc, data: {'id': itemId});
    });
  }

  Future<void> restoreLocalItem({
    required String houseId,
    required String itemId,
    required String hlc,
  }) async {
    await transaction(() async {
      await (update(items)..where((i) => i.id.equals(itemId)))
          .write(const ItemsCompanion(deletedAt: Value(null)));
      await _addOp(houseId: houseId, type: 'item.restore', hlc: hlc, data: {'id': itemId});
    });
  }

  Future<void> mergeLocalItems({
    required String houseId,
    required String keepId,
    required String dropId,
    required String hlc,
  }) async {
    await transaction(() async {
      await (update(items)..where((i) => i.id.equals(dropId)))
          .write(ItemsCompanion(deletedAt: Value(DateTime.now().millisecondsSinceEpoch)));
      await _addOp(
        houseId: houseId,
        type: 'item.merge',
        hlc: hlc,
        data: {'keepId': keepId, 'dropId': dropId},
      );
    });
  }

  Future<void> upsertLocalList({
    required String houseId,
    required String hlc,
    String? id,
    required String name,
    String emoji = '🛒',
    int sort = 0,
  }) async {
    final listId = id ?? ulid();
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await into(lists).insertOnConflictUpdate(
        ListsCompanion.insert(
          id: listId,
          houseId: houseId,
          name: name,
          emoji: Value(emoji),
          sort: Value(sort),
          updatedAt: now,
        ),
      );
      await _addOp(
        houseId: houseId,
        type: 'list.upsert',
        hlc: hlc,
        data: {'id': listId, 'name': name, 'emoji': emoji, 'sort': sort},
      );
    });
  }

  Future<void> deleteLocalList({
    required String houseId,
    required String listId,
    required String hlc,
  }) async {
    await transaction(() async {
      await (update(lists)..where((l) => l.id.equals(listId)))
          .write(ListsCompanion(deletedAt: Value(DateTime.now().millisecondsSinceEpoch)));
      await _addOp(houseId: houseId, type: 'list.delete', hlc: hlc, data: {'id': listId});
    });
  }

  Future<void> upsertLocalStore({
    required String houseId,
    required String hlc,
    String? id,
    required String name,
    required List<String> sectionOrder,
  }) async {
    final storeId = id ?? ulid();
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await into(stores).insertOnConflictUpdate(
        StoresCompanion.insert(
          id: storeId,
          houseId: houseId,
          name: name,
          sectionOrderJson: jsonEncode(sectionOrder),
          updatedAt: now,
        ),
      );
      await _addOp(
        houseId: houseId,
        type: 'store.upsert',
        hlc: hlc,
        data: {'id': storeId, 'name': name, 'sectionOrder': sectionOrder},
      );
    });
  }

  Future<void> deleteLocalStore({
    required String houseId,
    required String storeId,
    required String hlc,
  }) async {
    await transaction(() async {
      await (update(stores)..where((s) => s.id.equals(storeId)))
          .write(StoresCompanion(deletedAt: Value(DateTime.now().millisecondsSinceEpoch)));
      await _addOp(houseId: houseId, type: 'store.delete', hlc: hlc, data: {'id': storeId});
    });
  }

  Future<Trip> startLocalTrip({
    required String houseId,
    required String listId,
    required String startedBy,
    required String hlc,
    String? storeId,
    int? budgetMinor,
  }) async {
    final id = ulid();
    final now = DateTime.now().millisecondsSinceEpoch;
    final trip = TripsCompanion.insert(
      id: id,
      houseId: houseId,
      storeId: Value(storeId),
      listId: Value(listId),
      status: 'active',
      startedBy: startedBy,
      startedAt: now,
      budgetMinor: Value(budgetMinor),
      updatedAt: now,
    );
    await transaction(() async {
      await into(trips).insert(trip);
      await _addOp(
        houseId: houseId,
        type: 'trip.start',
        hlc: hlc,
        data: {
          'id': id,
          'storeId': ?storeId,
          'listId': listId,
          'budgetMinor': ?budgetMinor,
        },
      );
    });
    return (select(trips)..where((t) => t.id.equals(id))).getSingle();
  }

  Future<void> claimLocalSection({
    required String houseId,
    required String tripId,
    required String aisleId,
    required String? userId,
    required String hlc,
  }) async {
    final trip = await (select(trips)..where((t) => t.id.equals(tripId))).getSingleOrNull();
    if (trip == null) return;
    final claims = (jsonDecode(trip.claimsJson) as Map).cast<String, dynamic>();
    if (userId == null) {
      claims.remove(aisleId);
    } else {
      claims[aisleId] = userId;
    }
    await transaction(() async {
      await (update(trips)..where((t) => t.id.equals(tripId)))
          .write(TripsCompanion(claimsJson: Value(jsonEncode(claims))));
      await _addOp(
        houseId: houseId,
        type: 'trip.claim',
        hlc: hlc,
        data: {'tripId': tripId, 'aisleId': aisleId, 'userId': userId},
      );
    });
  }

  Future<void> finishLocalTrip({
    required String houseId,
    required String tripId,
    required String hlc,
    bool carryMissing = true,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (update(trips)..where((t) => t.id.equals(tripId))).write(
        TripsCompanion(status: const Value('finished'), endedAt: Value(now), updatedAt: Value(now)),
      );
      if (carryMissing) {
        await (update(items)..where((i) => i.tripId.equals(tripId) & i.status.equals('not_found')))
            .write(const ItemsCompanion(
          status: Value('open'),
          tripId: Value(null),
          checkedBy: Value(null),
          checkedAt: Value(null),
        ));
      }
      await _addOp(
        houseId: houseId,
        type: 'trip.finish',
        hlc: hlc,
        data: {'tripId': tripId, 'carryMissing': carryMissing},
      );
    });
  }

  Future<void> cancelLocalTrip({
    required String houseId,
    required String tripId,
    required String hlc,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await (update(trips)..where((t) => t.id.equals(tripId)))
          .write(TripsCompanion(status: const Value('cancelled'), endedAt: Value(now)));
      await (update(items)..where((i) => i.tripId.equals(tripId))).write(
        const ItemsCompanion(
          status: Value('open'),
          tripId: Value(null),
          checkedBy: Value(null),
          checkedAt: Value(null),
        ),
      );
      await _addOp(
        houseId: houseId,
        type: 'trip.cancel',
        hlc: hlc,
        data: {'tripId': tripId},
      );
    });
  }

  Future<void> patchHouseLocal({
    required String houseId,
    required String hlc,
    String? name,
    String? language,
    Map<String, dynamic>? profile,
    List<String>? diet,
    Map<String, dynamic>? settings,
  }) async {
    await transaction(() async {
      await (update(houses)..where((h) => h.id.equals(houseId))).write(
        HousesCompanion(
          name: name == null ? const Value.absent() : Value(name),
          language: language == null ? const Value.absent() : Value(language),
          profileJson: profile == null ? const Value.absent() : Value(jsonEncode(profile)),
          dietJson: diet == null ? const Value.absent() : Value(jsonEncode(diet)),
          settingsJson: settings == null ? const Value.absent() : Value(jsonEncode(settings)),
          updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
        ),
      );
      await _addOp(
        houseId: houseId,
        type: 'house.patch',
        hlc: hlc,
        data: {
          'name': ?name,
          'language': ?language,
          'profile': ?profile,
          'diet': ?diet,
          'settings': ?settings,
        },
      );
    });
  }

  Future<List<PendingOp>> pendingForHouse(String houseId, {int limit = 200}) =>
      (select(pendingOps)
            ..where((o) => o.houseId.equals(houseId))
            ..orderBy([(o) => OrderingTerm.asc(o.id)])
            ..limit(limit))
          .get();

  Future<void> deleteOps(List<int> ids) async {
    if (ids.isEmpty) return;
    await (delete(pendingOps)..where((o) => o.id.isIn(ids))).go();
  }

  Future<void> bumpOpAttempts(List<int> ids) async {
    if (ids.isEmpty) return;
    await (update(pendingOps)..where((o) => o.id.isIn(ids)))
        .write(PendingOpsCompanion(attempts: const Value(1)));
  }
}

extension HouseLocalState on AppDatabase {
  Future<void> setHouseAiState(String houseId, String state) async {
    await (update(houses)..where((h) => h.id.equals(houseId)))
        .write(HousesCompanion(aiState: Value(state)));
  }
}
