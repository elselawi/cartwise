import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/db/database.dart';
import 'core/db/seed_loader.dart';
import 'core/haptics.dart';
import 'core/providers.dart';
import 'core/router.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

const String kSentryDsn = String.fromEnvironment('SENTRY_DSN');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) usePathUrlStrategy();
  final container = ProviderContainer();
  await bootstrapDatabase(container.read(databaseProvider));
  if (kSentryDsn.isEmpty) {
    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const CartwiseApp(),
      ),
    );
    return;
  }
  await SentryFlutter.init(
    (options) {
      options.dsn = kSentryDsn;
      options.sendDefaultPii = false;
      options.tracesSampleRate = 0.1;
    },
    appRunner: () => runApp(
      UncontrolledProviderScope(
        container: container,
        child: const CartwiseApp(),
      ),
    ),
  );
}

class CartwiseApp extends ConsumerWidget {
  const CartwiseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(localSettingsProvider).value;
    AppHaptics.enabled = settings?.haptics ?? true;
    final activeHouse = ref.watch(activeHouseIdProvider).value;
    final house = activeHouse == null
        ? null
        : ref.watch(houseProvider(activeHouse)).value;
    final arabic =
        house?.language == 'ar' ||
        (house == null &&
            WidgetsBinding.instance.platformDispatcher.locale.languageCode ==
                'ar');
    final locale = arabic ? const Locale('ar') : const Locale('en');
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Cartwise',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(arabic: arabic),
      darkTheme: AppTheme.dark(arabic: arabic),
      themeMode: settings?.themeMode ?? ThemeMode.system,
      routerConfig: router,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

/// Kept for tests that need the bundled seed catalog.
Future<void> prepareTestDatabase(AppDatabase db) => ensureSeedCatalog(db);
