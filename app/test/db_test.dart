import 'package:cartwise/core/db/database.dart';
import 'package:cartwise/core/db/database_mutations.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('local writes enqueue the outbox and apply server changes', () async {
    await db
        .into(db.houses)
        .insert(
          HousesCompanion.insert(
            id: 'H',
            name: 'Home',
            ownerId: 'U',
            countryCode: 'IQ',
            cityGeonameId: 1,
            cityName: 'Baghdad',
            currency: 'IQD',
            currencyExp: 3,
            language: 'en',
            timezone: 'Asia/Baghdad',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await db.upsertLocalList(
      houseId: 'H',
      hlc: '1764230400000-0000-test',
      name: 'Groceries',
    );
    final list = (await db.listsFor('H')).single;
    final item = await db.createLocalItem(
      houseId: 'H',
      listId: list.id,
      rawText: '2 kg tomatoes',
      name: 'tomatoes',
      createdBy: 'U',
      hlc: '1764230400001-0000-test',
      aisleId: 'produce',
    );
    expect(item.quantity, 2);
    expect(item.unit, 'kg');
    final ops = await db.pendingForHouse('H');
    expect(ops, hasLength(2));
    await db.deleteOps([ops.last.id]);

    await db.applyChanges('H', {
      'items': [
        {
          'id': 'server-item',
          'listId': list.id,
          'rawText': 'milk',
          'name': 'milk',
          'aisleId': 'dairy_eggs',
          'status': 'open',
          'enrichState': 'done',
          'createdBy': 'U',
          'createdAt': 1,
          'updatedAt': 1,
          'seq': 5,
          'priceTypMinor': 250,
          'priceBasisValue': 1,
          'priceBasisUnit': 'l',
        },
      ],
      'house': {
        'id': 'H',
        'name': 'Home',
        'ownerId': 'U',
        'countryCode': 'IQ',
        'cityGeonameId': 1,
        'cityName': 'Baghdad',
        'currency': 'IQD',
        'currencyExp': 3,
        'language': 'en',
        'timezone': 'Asia/Baghdad',
        'profile': {'adults': 2, 'children': 0, 'babies': 0, 'pets': 0},
        'diet': <String>[],
        'settings': <String, dynamic>{},
        'aiBudgetUsdMicros': 3000000,
        'aiState': 'ok',
        'seq': 6,
        'createdAt': 1,
        'updatedAt': 2,
        'deletedAt': null,
      },
    }, cursor: '6');
    final open = await db.openItems('H', list.id);
    expect(open.any((i) => i.id == 'server-item'), isTrue);
    expect(await db.syncCursor('H'), '6');
  });

  test(
    'server rows never overwrite an item with pending local edits',
    () async {
      await db
          .into(db.houses)
          .insert(
            HousesCompanion.insert(
              id: 'H2',
              name: 'Home',
              ownerId: 'U',
              countryCode: 'IQ',
              cityGeonameId: 1,
              cityName: 'Baghdad',
              currency: 'IQD',
              currencyExp: 3,
              language: 'en',
              timezone: 'Asia/Baghdad',
              createdAt: 1,
              updatedAt: 1,
            ),
          );
      await db.upsertLocalList(
        houseId: 'H2',
        hlc: '1764230400000-0000-test',
        name: 'Groceries',
      );
      final list = (await db.listsFor('H2')).single;
      final item = await db.createLocalItem(
        houseId: 'H2',
        listId: list.id,
        rawText: 'milk',
        name: 'milk',
        createdBy: 'U',
        hlc: '1764230400001-0000-test',
      );
      await db.applyChanges('H2', {
        'items': [
          {
            'id': item.id,
            'listId': list.id,
            'rawText': 'milk',
            'name': 'SERVER NAME',
            'seq': 9,
          },
        ],
      }, cursor: '9');
      final fresh = await db.itemById(item.id);
      expect(fresh?.name, 'milk');
    },
  );

  test('seed lookup handles plurals, qualifiers and Arabic', () async {
    await db.batch((batch) {
      for (final entry in [
        ('milk', 'dairy_eggs', 'k-milk'),
        ('paper towels', 'paper_goods', 'k-paper'),
        ('tomato', 'produce', 'k-tomato'),
        ('حليب', 'dairy_eggs', 'k-milk-ar'),
      ]) {
        batch.insert(
          db.seedCatalogEntries,
          SeedCatalogEntriesCompanion.insert(
            canonicalKey: entry.$3,
            nameEn: entry.$1,
            nameLower: entry.$1,
            aisleId: entry.$2,
          ),
        );
      }
    });

    expect((await db.lookupSeed('organic whole milk'))?.aisleId, 'dairy_eggs');
    expect((await db.lookupSeed('paper towel'))?.aisleId, 'paper_goods');
    expect((await db.lookupSeed('fresh tomatoes'))?.aisleId, 'produce');
    expect((await db.lookupSeed('حليب'))?.aisleId, 'dairy_eggs');
  });

  test('resync wipe keeps rows with pending local mutations', () async {
    await db
        .into(db.houses)
        .insert(
          HousesCompanion.insert(
            id: 'HR',
            name: 'Home',
            ownerId: 'U',
            countryCode: 'IQ',
            cityGeonameId: 1,
            cityName: 'Baghdad',
            currency: 'IQD',
            currencyExp: 3,
            language: 'en',
            timezone: 'Asia/Baghdad',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await db.upsertLocalList(
      houseId: 'HR',
      hlc: '1764230400000-0000-test',
      name: 'Groceries',
    );
    final list = (await db.listsFor('HR')).single;
    final local = await db.createLocalItem(
      houseId: 'HR',
      listId: list.id,
      rawText: 'local milk',
      name: 'local milk',
      createdBy: 'U',
      hlc: '1764230400001-0000-test',
    );
    await db.applyChanges('HR', {
      'items': [
        {
          'id': 'remote-only',
          'listId': list.id,
          'rawText': 'remote',
          'name': 'remote',
          'status': 'open',
          'enrichState': 'done',
          'createdBy': 'U',
          'createdAt': 1,
          'updatedAt': 1,
          'seq': 5,
        },
      ],
    }, cursor: '5');
    expect(await db.itemById('remote-only'), isNotNull);

    await db.clearSyncedData();

    expect(await db.itemById(local.id), isNotNull);
    expect(await db.itemById('remote-only'), isNull);
    expect(await db.pendingForHouse('HR'), isNotEmpty);
    expect(await db.syncCursor('HR'), isNull);
  });

  test(
    'country starter catalog supplies suggestions when online data exists',
    () async {
      await db.putStarterCatalog(
        'IQ',
        'ar',
        '{"version":1,"items":[{"n":"عيش","a":"bakery","k":"k-bread-ar"}]}',
      );
      final hits = await db.suggestSeed('عي', country: 'IQ', language: 'ar');
      expect(hits.map((e) => e.aisleId), contains('bakery'));
      expect(
        (await db.lookupSeed('عيش', country: 'IQ', language: 'ar'))?.aisleId,
        'bakery',
      );
    },
  );
}
