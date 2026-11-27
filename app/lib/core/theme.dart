import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const Color kSeed = Color(0xFF0E5A43);

/// The Cartwise visual language: botanical greens, warm paper, citrus and
/// coral accents, generous radii and quiet shadows.
abstract final class AppColors {
  static const ink = Color(0xFF10231C);
  static const forest = Color(0xFF0B3D2E);
  static const pine = Color(0xFF0E5A43);
  static const moss = Color(0xFF3E7C5B);
  static const mint = Color(0xFF67D6A8);
  static const lime = Color(0xFFDDF28B);
  static const citrus = Color(0xFFFFB25C);
  static const coral = Color(0xFFF2765F);
  static const rose = Color(0xFFF5D6CF);
  static const paper = Color(0xFFFCF9F2);
  static const cream = Color(0xFFF6EFE2);
  static const sand = Color(0xFFEDE2D1);
  static const mist = Color(0xFFE9F0EA);
  static const sky = Color(0xFFDDEBF4);
  static const night = Color(0xFF0D1713);
  static const nightRaised = Color(0xFF15231C);
  static const nightLine = Color(0xFF2A3B32);
}

abstract final class AppRadii {
  static const xs = 10.0;
  static const sm = 14.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const xl = 36.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 260);
  static const slow = Duration(milliseconds: 480);
  static const gentle = Curves.easeOutCubic;
  static const spring = Curves.easeOutBack;
}

abstract final class AppShadows {
  static List<BoxShadow> soft(Brightness brightness) => [
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.light ? 0.055 : 0.35,
      ),
      blurRadius: 28,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: Colors.black.withValues(
        alpha: brightness == Brightness.light ? 0.025 : 0.2,
      ),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28),
      blurRadius: 26,
      spreadRadius: -4,
    ),
  ];
}

abstract final class AppGradients {
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B3D2E), Color(0xFF116249), Color(0xFF3E7C5B)],
  );

  static const limeHaze = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF7F4E6), Color(0xFFE7F2D2)],
  );

  static const citrusPop = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFD79C), Color(0xFFF7A35C)],
  );

  static const coralPop = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFC0B0), Color(0xFFF2765F)],
  );

  static const mintGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE5F6EA), Color(0xFFC9EEDC)],
  );

  static const ai = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8DE2C0), Color(0xFF67D6A8), Color(0xFFDDF28B)],
  );

  static LinearGradient darkCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.nightRaised,
      AppColors.nightRaised.withValues(alpha: 0.88),
    ],
  );
}

class AppTheme {
  static ThemeData light({bool arabic = false}) =>
      _build(Brightness.light, arabic: arabic);
  static ThemeData dark({bool arabic = false}) =>
      _build(Brightness.dark, arabic: arabic);

  static TextStyle _buttonTextStyle(bool arabic) => TextStyle(
    fontFamily: arabic ? 'NotoSansArabic' : 'Inter',
    fontFamilyFallback: const ['NotoEmoji', 'NotoSansSymbols2'],
    fontWeight: FontWeight.w700,
    fontSize: 15.5,
    letterSpacing: 0.1,
  );

  static ThemeData _build(Brightness brightness, {required bool arabic}) {
    final light = brightness == Brightness.light;
    final seeded = ColorScheme.fromSeed(
      seedColor: kSeed,
      brightness: brightness,
    );
    final scheme = seeded.copyWith(
      primary: light ? AppColors.pine : const Color(0xFF6BDFAF),
      onPrimary: light ? Colors.white : const Color(0xFF002117),
      primaryContainer: light
          ? const Color(0xFFD8F1E4)
          : const Color(0xFF0F4C3A),
      onPrimaryContainer: light
          ? const Color(0xFF073B2C)
          : const Color(0xFFB8F2D8),
      secondary: light ? const Color(0xFFC56A42) : const Color(0xFFFFB59A),
      onSecondary: light ? Colors.white : const Color(0xFF55200E),
      secondaryContainer: light
          ? const Color(0xFFFFE6D8)
          : const Color(0xFF6A3421),
      onSecondaryContainer: light
          ? const Color(0xFF4A1D0B)
          : const Color(0xFFFFDBCF),
      tertiary: light ? const Color(0xFF7A5A00) : const Color(0xFFEBC56A),
      onTertiary: light ? Colors.white : const Color(0xFF3D2E00),
      tertiaryContainer: light
          ? const Color(0xFFFFE9AE)
          : const Color(0xFF5A4600),
      onTertiaryContainer: light
          ? const Color(0xFF3E2F00)
          : const Color(0xFFFFE69F),
      surface: light ? AppColors.paper : AppColors.night,
      onSurface: light ? AppColors.ink : const Color(0xFFF3F7F1),
      onSurfaceVariant: light
          ? const Color(0xFF57645C)
          : const Color(0xFFB5C5BA),
      surfaceContainerLowest: light ? Colors.white : const Color(0xFF09120E),
      surfaceContainerLow: light
          ? const Color(0xFFFFFDF8)
          : const Color(0xFF121F18),
      surfaceContainer: light
          ? const Color(0xFFF9F4EA)
          : const Color(0xFF17261E),
      surfaceContainerHigh: light
          ? const Color(0xFFF3EBDD)
          : const Color(0xFF1D2E25),
      surfaceContainerHighest: light
          ? const Color(0xFFEDE3D3)
          : const Color(0xFF25372D),
      outline: light ? const Color(0xFFB5AFA2) : const Color(0xFF8A9B8F),
      outlineVariant: light ? const Color(0xFFE1D7C7) : AppColors.nightLine,
      error: light ? const Color(0xFFC44738) : const Color(0xFFFFB4A8),
      errorContainer: light ? const Color(0xFFFFDAD3) : const Color(0xFF5E251C),
      onErrorContainer: light
          ? const Color(0xFF410E06)
          : const Color(0xFFFFDAD3),
      inverseSurface: light ? AppColors.forest : AppColors.cream,
      onInverseSurface: light ? AppColors.cream : AppColors.forest,
    );

    final family = arabic ? 'NotoSansArabic' : 'Inter';
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: family,
      fontFamilyFallback: [
        if (!arabic) 'NotoSansArabic',
        if (arabic) 'Inter',
        'NotoEmoji',
        'NotoSansSymbols2',
      ],
      visualDensity: VisualDensity.standard,
    );

    final text = base.textTheme.copyWith(
      displayLarge: base.textTheme.displayLarge?.copyWith(
        fontSize: 58,
        height: 0.98,
        fontWeight: FontWeight.w800,
        letterSpacing: -2.2,
      ),
      displayMedium: base.textTheme.displayMedium?.copyWith(
        fontSize: 46,
        height: 1.0,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
      ),
      displaySmall: base.textTheme.displaySmall?.copyWith(
        fontSize: 38,
        height: 1.04,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.1,
      ),
      headlineLarge: base.textTheme.headlineLarge?.copyWith(
        fontSize: 32,
        height: 1.08,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 27,
        height: 1.12,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontSize: 22,
        height: 1.18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 15.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      titleSmall: base.textTheme.titleSmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.42,
      ),
      bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 12, height: 1.35),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      labelMedium: base.textTheme.labelMedium?.copyWith(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
      labelSmall: base.textTheme.labelSmall?.copyWith(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
    );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        titleSpacing: 18,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        elevation: 0,
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: selected ? 26 : 23,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.primary, size: 26),
        unselectedIconTheme: IconThemeData(
          color: scheme.onSurfaceVariant,
          size: 23,
        ),
        selectedLabelTextStyle: text.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        unselectedLabelTextStyle: text.labelLarge?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: light
            ? Colors.white.withValues(alpha: 0.82)
            : scheme.surfaceContainerHigh.withValues(alpha: 0.7),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.8),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 54),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: _buttonTextStyle(arabic),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: BorderSide(color: scheme.outlineVariant, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: _buttonTextStyle(arabic),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: _buttonTextStyle(arabic)
              .copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: light
            ? Colors.white.withValues(alpha: 0.72)
            : scheme.surfaceContainerHigh,
        selectedColor: scheme.primaryContainer,
        secondarySelectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.65),
          ),
        ),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.65)),
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
          textStyle: WidgetStatePropertyAll(
            text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return scheme.primary;
            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return scheme.onPrimary;
            return scheme.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        dragHandleColor: scheme.outlineVariant,
        dragHandleSize: const Size(44, 5),
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        titleTextStyle: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.65),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12,
        iconColor: scheme.onSurfaceVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: light ? AppColors.forest : AppColors.cream,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: light ? AppColors.cream : AppColors.forest,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: AppColors.lime,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadii.xs),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer.withValues(alpha: 0.7),
        circularTrackColor: scheme.primaryContainer.withValues(alpha: 0.7),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primaryContainer,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: AppColors.coral,
        textColor: Colors.white,
        textStyle: text.labelSmall?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
