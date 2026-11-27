import 'dart:convert';

import 'package:flutter/services.dart';

import 'database.dart';

const _seedCatalogVersion = 3;

Future<void> ensureSeedCatalog(AppDatabase db) async {
  final installed = await db.getSetting('seed_catalog_version');
  if (installed == '$_seedCatalogVersion' && await db.seedCatalogCount() > 0) {
    return;
  }
  final raw = await rootBundle.loadString('assets/data/catalog_seed.json');
  final decoded = jsonDecode(raw);
  final list = switch (decoded) {
    List<dynamic> legacy => legacy.whereType<Map>().toList(),
    Map<String, dynamic> payload =>
      (payload['items'] as List).whereType<Map>().toList(),
    _ => <Map>[],
  };
  await db.transaction(() async {
    await db.delete(db.seedCatalogEntries).go();
    await db.batch((batch) {
      batch.insertAll(
        db.seedCatalogEntries,
        list.map(
          (entry) => SeedCatalogEntriesCompanion.insert(
            canonicalKey: entry['k'] as String,
            nameEn: entry['n'] as String,
            nameLower: (entry['n'] as String).toLowerCase(),
            aisleId: entry['a'] as String,
          ),
        ),
      );
    });
    await db.setSetting('seed_catalog_version', '$_seedCatalogVersion');
  });
}
