import 'package:flutter/services.dart';

/// Central haptic vocabulary. The setting is mirrored from [localSettings]
/// in the app root so every interaction respects the user's preference.
abstract final class AppHaptics {
  static bool enabled = true;

  static void select() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void tap() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void success() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void warning() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}
