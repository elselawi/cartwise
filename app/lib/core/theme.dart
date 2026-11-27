import 'package:flutter/material.dart';

const Color kSeed = Color(0xFF2E7D5B);

class AppTheme {
  static ThemeData light({bool arabic = false}) =>
      _build(Brightness.light, arabic: arabic);
  static ThemeData dark({bool arabic = false}) =>
      _build(Brightness.dark, arabic: arabic);

  static TextStyle _buttonTextStyle(bool arabic) => TextStyle(
    fontFamily: arabic ? 'NotoSansArabic' : 'Inter',
    fontFamilyFallback: const ['NotoEmoji', 'NotoSansSymbols2'],
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  static ThemeData _build(Brightness brightness, {required bool arabic}) {
    final scheme = ColorScheme.fromSeed(
      seedColor: kSeed,
      brightness: brightness,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      // Use the bundled Arabic family as the primary face for Arabic so the
      // CanvasKit fallback manager never reaches for fonts.gstatic.com.
      fontFamily: arabic ? 'NotoSansArabic' : 'Inter',
      fontFamilyFallback: [
        if (!arabic) 'NotoSansArabic',
        if (arabic) 'Inter',
        'NotoEmoji',
        'NotoSansSymbols2',
      ],
      visualDensity: VisualDensity.standard,
    );
    return base.copyWith(
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF7F8F6)
          : const Color(0xFF111412),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _buttonTextStyle(arabic),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _buttonTextStyle(arabic),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.5),
      ),
      listTileTheme: const ListTileThemeData(minVerticalPadding: 10),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
