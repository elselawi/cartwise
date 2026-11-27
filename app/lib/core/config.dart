import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Set with `--dart-define=API_ORIGIN=https://cartwise.alisaleem.workers.dev`.
/// Empty means "same origin" on web, and local development elsewhere.
const String kConfiguredApiOrigin = String.fromEnvironment('API_ORIGIN');

class AppConfig {
  static String get apiOrigin {
    if (kConfiguredApiOrigin.isNotEmpty) return kConfiguredApiOrigin;
    if (kIsWeb) return Uri.base.origin;
    try {
      if (Platform.isAndroid || Platform.isIOS) return 'http://10.0.2.2:8787';
      return 'http://localhost:8787';
    } catch (_) {
      return 'http://localhost:8787';
    }
  }

  static String get webSocketOrigin {
    final uri = Uri.parse(apiOrigin);
    return uri.replace(scheme: uri.scheme == 'https' ? 'wss' : 'ws').toString();
  }

  static const String appVersion = '1.0.0';
  static const int dataSchemaVersion = 1;
  static const bool isTest = bool.fromEnvironment('FLUTTER_TEST');
}
