# Cartwise Flutter client

One codebase for Android, iOS, Web (installable PWA), Windows, macOS and Linux. The UI reads only from a local drift/SQLite replica; a sync engine drains an outbox to the Worker and applies per-field LWW deltas.

## Run locally

```bash
flutter pub get
flutter gen-l10n
flutter run -d chrome --dart-define=API_ORIGIN=http://localhost:8787
```

Android emulators default to `http://10.0.2.2:8787`; desktop and iOS simulators default to `http://localhost:8787` when `API_ORIGIN` is omitted. Production builds must pass the public Worker origin. Sign-in is Google-only; the Worker needs `GOOGLE_CLIENT_ID`/`GOOGLE_CLIENT_SECRET` and the local redirect URI registered in Google Cloud.

## Build

```bash
flutter build web --wasm --no-web-resources-cdn --release
flutter build apk --debug                              # quick device check
flutter build appbundle --release --dart-define=API_ORIGIN=https://your.domain
flutter build ios --release --no-codesign --dart-define=API_ORIGIN=https://your.domain
flutter build macos --release --dart-define=API_ORIGIN=https://your.domain
```

The web build needs the matching `web/sqlite3.wasm` and `web/drift_worker.dart.js` from `sqlite3.dart` / drift. Recompile the worker with `dart compile js -O2 -o web/drift_worker.dart.js web/drift_worker.dart` after changing it.

## Test

```bash
flutter analyze
flutter test
```

The shared price and quantity vectors in `../contracts/fixtures/` are asserted by both the Dart and TypeScript test suites.
