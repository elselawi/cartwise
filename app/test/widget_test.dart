import 'package:cartwise/features/auth/welcome_screen.dart';
import 'package:cartwise/l10n/app_localizations.dart';
import 'package:cartwise/widgets/aisle_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  testWidgets('aisle section header renders the localized label and count', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const AisleSectionHeader(aisleId: 'produce', count: 3, total: '≈ \$7'),
      ),
    );
    expect(find.text('Produce'), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('≈ \$7'), findsOneWidget);
  });

  testWidgets('aisle section header is RTL safe', (tester) async {
    await tester.pumpWidget(
      _app(
        const AisleSectionHeader(aisleId: 'dairy_eggs', count: 2, locale: 'ar'),
        locale: const Locale('ar'),
      ),
    );
    expect(find.text('ألبان وبيض'), findsOneWidget);
    expect(find.text('عنصران'), findsOneWidget);
  });

  testWidgets('importance dots expose a semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(const ImportanceDots(level: 'must')));
    expect(find.bySemanticsLabel(RegExp('Must')), findsWidgets);
    handle.dispose();
  });

  testWidgets('importance dots localize the semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(const ImportanceDots(level: 'must'), locale: const Locale('ar')),
    );
    expect(find.bySemanticsLabel(RegExp('ضروري')), findsWidgets);
    handle.dispose();
  });

  testWidgets('aisle avatar falls back to the aisle emoji', (tester) async {
    await tester.pumpWidget(_app(const AisleAvatar(aisleId: 'bakery')));
    expect(find.text('🥖'), findsOneWidget);
  });

  testWidgets('welcome fits a narrow Arabic phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const WelcomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('المتابعة مع Google'), findsOneWidget);
  });
}
