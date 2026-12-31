import 'dart:ui' show Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/l10n/language.dart';

import '../support/auth_data.dart';
import '../support/fake_reporting.dart';
import '../support/local_server.dart';

void main() {
  Future<void> startApp(
    WidgetTester tester, [
    AppLanguage language = AppLanguage.en,
  ]) async {
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: language,
        savedSession: savedSession(),
        overrides: FakeReporting().overrides,
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(BottomBar), matching: find.text(label));
  Finder title(String text) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(text));

  bool isSelected(WidgetTester tester, String label) =>
      tester.getSemantics(tab(label)).flagsCollection.isSelected ==
      Tristate.isTrue;

  testWidgets('each tab opens its page and is marked', (tester) async {
    await startApp(tester);
    expect(title('Salam'), findsOneWidget);
    expect(isSelected(tester, 'Home'), isTrue);

    const pages = {
      'Map': 'Map',
      'Reports': 'My reports',
      'Profile': 'Profile',
      'Home': 'Salam',
    };
    for (final MapEntry(key: label, value: page) in pages.entries) {
      await tester.tap(tab(label));
      await tester.pumpAndSettle();

      expect(title(page), findsOneWidget);
      for (final other in pages.keys) {
        expect(isSelected(tester, other), other == label, reason: other);
      }
    }
  });

  testWidgets('Report covers the tabs, and Back returns to the same tab', (
    tester,
  ) async {
    await startApp(tester);
    await tester.tap(tab('Map'));
    await tester.pumpAndSettle();

    await tester.tap(tab('Report'));
    await tester.pumpAndSettle();
    expect(title('New report'), findsOneWidget);
    expect(find.byType(BottomBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(title('Map'), findsOneWidget);

    await tester.tap(tab('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(title('Map'), findsOneWidget);
  });

  testWidgets('the Back button goes to the first tab, then closes the app', (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await startApp(tester);
    await tester.tap(tab('Profile'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(title('Salam'), findsOneWidget);
    expect(calls, isNot(contains('SystemNavigator.pop')));

    await tester.binding.handlePopRoute();
    expect(calls, contains('SystemNavigator.pop'));
  });

  const labels = {
    AppLanguage.en: ['Home', 'Map', 'Report', 'Reports', 'Profile'],
    AppLanguage.fr: ['Accueil', 'Carte', 'Signaler', 'Suivi', 'Profil'],
    AppLanguage.ar: ['الرئيسية', 'الخريطة', 'إبلاغ', 'بلاغاتي', 'حسابي'],
  };
  for (final MapEntry(key: language, value: names) in labels.entries) {
    testWidgets('${language.name}: the bar follows the reading direction', (
      tester,
    ) async {
      await startApp(tester, language);

      final positions = [
        for (final name in names) tester.getCenter(tab(name)).dx,
      ];
      final sorted = [...positions]..sort();
      expect(
        positions,
        language == AppLanguage.ar ? sorted.reversed.toList() : sorted,
      );
      // The Report button is exactly in the middle.
      expect(positions[2], tester.getCenter(find.byType(BottomBar)).dx);
    });
  }
}
