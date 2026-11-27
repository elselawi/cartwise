import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'config.dart';
import 'api/models.dart';
import 'db/database.dart';
import 'db/seed_loader.dart';
import 'sync/sync_engine.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(() => db.close());
  return db;
});

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    baseUrl: AppConfig.apiOrigin,
    tokenStore: ref.watch(tokenStoreProvider),
  );
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(
    db: ref.watch(databaseProvider),
    api: ref.watch(apiClientProvider),
    onHouseUnavailable: (houseId) async {
      await ref.read(activeHouseIdProvider.notifier).clear();
      try {
        await ref.read(sessionControllerProvider.notifier).refresh();
      } catch (_) {
        // The next sign-in or foreground refresh reconciles the house list.
      }
    },
  );
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});

class SessionController extends AsyncNotifier<SessionState> {
  @override
  Future<SessionState> build() async {
    final db = ref.watch(databaseProvider);
    final api = ref.watch(apiClientProvider);
    final token = await api.tokens.read();
    if (token == null) return SessionState.signedOut;
    try {
      final data = await api.me();
      final state = _parse(data);
      await _cache(state, db);
      return state;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await api.tokens.clear();
        return SessionState.signedOut;
      }
      final cachedUser = await db.getSetting('session.user');
      final cachedHouses = await db.getSetting('session.houses');
      if (cachedUser != null) {
        return SessionState(
          user: AuthUser.fromJson(
            jsonDecode(cachedUser) as Map<String, dynamic>,
          ),
          houses: cachedHouses == null
              ? const []
              : (jsonDecode(cachedHouses) as List)
                    .whereType<Map>()
                    .map(
                      (e) =>
                          HouseMembership.fromJson(e.cast<String, dynamic>()),
                    )
                    .toList(),
        );
      }
      return SessionState.signedOut;
    }
  }

  SessionState _parse(Map<String, dynamic> data) {
    final user = AuthUser.fromJson(
      (data['user'] as Map).cast<String, dynamic>(),
    );
    final houses = ((data['houses'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => HouseMembership.fromJson(e.cast<String, dynamic>()))
        .toList();
    return SessionState(user: user, houses: houses);
  }

  Future<void> _cache(SessionState state, AppDatabase db) async {
    if (state.user == null) return;
    await db.setSetting(
      'session.user',
      jsonEncode({
        'id': state.user!.id,
        'email': state.user!.email,
        'displayName': state.user!.displayName,
        'color': state.user!.color,
        'locale': state.user!.locale,
        'emailVerified': state.user!.emailVerified,
      }),
    );
    await db.setSetting(
      'session.houses',
      jsonEncode(
        state.houses
            .map((h) => {'id': h.id, 'name': h.name, 'role': h.role})
            .toList(),
      ),
    );
  }

  Future<void> _loadAfterAuth() async {
    final data = await ref.read(apiClientProvider).me();
    final newState = _parse(data);
    await _cache(newState, ref.read(databaseProvider));
    state = AsyncData(newState);
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    try {
      await ref.read(apiClientProvider).login(email: email, password: password);
      await _loadAfterAuth();
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> register(
    String email,
    String password,
    String displayName,
  ) async {
    state = const AsyncLoading();
    try {
      await ref
          .read(apiClientProvider)
          .register(email: email, password: password, displayName: displayName);
      await _loadAfterAuth();
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<SessionState> refresh() async {
    final data = await ref.read(apiClientProvider).me();
    final newState = _parse(data);
    await _cache(newState, ref.read(databaseProvider));
    state = AsyncData(newState);
    return newState;
  }

  Future<void> logout() async {
    try {
      await ref.read(syncEngineProvider).stop();
    } catch (_) {}
    await ref.read(apiClientProvider).logout();
    final db = ref.read(databaseProvider);
    await db.deleteSetting('session.user');
    await db.deleteSetting('session.houses');
    await db.deleteSetting('activeHouseId');
    state = const AsyncData(SessionState.signedOut);
  }

  Future<void> deleteAccount() async {
    await ref.read(apiClientProvider).deleteAccount();
    await logout();
  }
}

final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, SessionState>(
      SessionController.new,
    );

class ActiveHouseController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    final db = ref.watch(databaseProvider);
    final session = await ref.watch(sessionControllerProvider.future);
    final saved = await db.getSetting('activeHouseId');
    // Membership in the signed-in session is authoritative. A stale local
    // house row must never keep a deleted/inaccessible house selected.
    if (saved != null &&
        saved.isNotEmpty &&
        session.houses.any((h) => h.id == saved)) {
      return saved;
    }
    if (session.houses.isNotEmpty) {
      final id = session.houses.first.id;
      await db.setSetting('activeHouseId', id);
      return id;
    }
    return null;
  }

  Future<void> select(String houseId) async {
    await ref.read(databaseProvider).setSetting('activeHouseId', houseId);
    state = AsyncData(houseId);
  }

  Future<void> clear() async {
    await ref.read(databaseProvider).deleteSetting('activeHouseId');
    state = const AsyncData(null);
  }
}

final activeHouseIdProvider =
    AsyncNotifierProvider<ActiveHouseController, String?>(
      ActiveHouseController.new,
    );

final housesStreamProvider = StreamProvider<List<House>>((ref) {
  return ref.watch(databaseProvider).watchHouses();
});

final houseProvider = StreamProvider.family<House?, String>((ref, id) {
  return ref.watch(databaseProvider).watchHouse(id);
});

final membersProvider = StreamProvider.family<List<Member>, String>((
  ref,
  houseId,
) {
  return ref.watch(databaseProvider).watchMembers(houseId);
});

final listsProvider = StreamProvider.family<List<ListEntry>, String>((
  ref,
  houseId,
) {
  return ref.watch(databaseProvider).watchLists(houseId);
});

final storesProvider = StreamProvider.family<List<Store>, String>((
  ref,
  houseId,
) {
  return ref.watch(databaseProvider).watchStores(houseId);
});

typedef ListKey = ({String houseId, String listId});

final openItemsProvider = StreamProvider.family<List<Item>, ListKey>((
  ref,
  key,
) {
  return ref.watch(databaseProvider).watchOpenItems(key.houseId, key.listId);
});

typedef TripKey = ({String houseId, String tripId});

final activeTripProvider = StreamProvider.family<Trip?, String>((ref, houseId) {
  return ref.watch(databaseProvider).watchActiveTrip(houseId);
});

final tripItemsProvider = StreamProvider.family<List<Item>, TripKey>((
  ref,
  key,
) {
  return ref.watch(databaseProvider).watchTripItems(key.houseId, key.tripId);
});

final finishedTripsProvider = StreamProvider.family<List<Trip>, String>((
  ref,
  houseId,
) {
  return ref.watch(databaseProvider).watchFinishedTrips(houseId);
});

final historyProvider = StreamProvider.family<List<HistoryEntry>, String>((
  ref,
  houseId,
) {
  return ref.watch(databaseProvider).watchHistory(houseId);
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  return ref.watch(syncEngineProvider).statusStream;
});

final aiStateProvider = StreamProvider<String?>((ref) {
  final engine = ref.watch(syncEngineProvider);
  final controller = StreamController<String?>();
  controller.add(engine.aiState.value);
  void listener() => controller.add(engine.aiState.value);
  engine.aiState.addListener(listener);
  ref.onDispose(() {
    engine.aiState.removeListener(listener);
    controller.close();
  });
  return controller.stream;
});

final aiStatusProvider = FutureProvider.family<AiStatus, String>((
  ref,
  houseId,
) async {
  return ref.watch(apiClientProvider).aiStatus(houseId);
});

final countriesProvider = FutureProvider<List<CountryOption>>((ref) async {
  final raw = await rootBundle.loadString('assets/data/countries.json');
  return (jsonDecode(raw) as List)
      .whereType<Map>()
      .map((e) => CountryOption.fromJson(e.cast<String, dynamic>()))
      .toList();
});

class LocalSettings {
  const LocalSettings({
    this.themeMode = ThemeMode.system,
    this.openKeyboard = true,
    this.haptics = true,
  });
  final ThemeMode themeMode;
  final bool openKeyboard;
  final bool haptics;

  LocalSettings copyWith({
    ThemeMode? themeMode,
    bool? openKeyboard,
    bool? haptics,
  }) => LocalSettings(
    themeMode: themeMode ?? this.themeMode,
    openKeyboard: openKeyboard ?? this.openKeyboard,
    haptics: haptics ?? this.haptics,
  );
}

class LocalSettingsController extends AsyncNotifier<LocalSettings> {
  @override
  Future<LocalSettings> build() async {
    final db = ref.watch(databaseProvider);
    final theme = await db.getSetting('theme');
    return LocalSettings(
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      openKeyboard: (await db.getSetting('openKeyboard')) != 'false',
      haptics: (await db.getSetting('haptics')) != 'false',
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    await ref
        .read(databaseProvider)
        .setSetting(
          'theme',
          mode == ThemeMode.light
              ? 'light'
              : mode == ThemeMode.dark
              ? 'dark'
              : 'system',
        );
    state = AsyncData(
      (state.value ?? const LocalSettings()).copyWith(themeMode: mode),
    );
  }

  Future<void> setOpenKeyboard(bool value) async {
    await ref
        .read(databaseProvider)
        .setSetting('openKeyboard', value.toString());
    state = AsyncData(
      (state.value ?? const LocalSettings()).copyWith(openKeyboard: value),
    );
  }

  Future<void> setHaptics(bool value) async {
    await ref.read(databaseProvider).setSetting('haptics', value.toString());
    state = AsyncData(
      (state.value ?? const LocalSettings()).copyWith(haptics: value),
    );
  }
}

final localSettingsProvider =
    AsyncNotifierProvider<LocalSettingsController, LocalSettings>(
      LocalSettingsController.new,
    );

Future<void> bootstrapDatabase(AppDatabase db) async {
  await ensureSeedCatalog(db);
}

final itemProvider = StreamProvider.family<Item?, String>((ref, id) {
  return ref.watch(databaseProvider).watchItem(id);
});

final restockProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, houseId) {
      return ref.watch(apiClientProvider).restock(houseId);
    });

final missingItemsProvider = StreamProvider.family<List<Item>, ListKey>((
  ref,
  key,
) {
  return ref
      .watch(databaseProvider)
      .watchItemsByStatus(key.houseId, key.listId, 'not_found');
});
