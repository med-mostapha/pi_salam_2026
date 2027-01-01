import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/l10n/language.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/phone_view.dart';
import '../../support/test_database.dart';

void main() {
  late FakeAuthRepository server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    server = FakeAuthRepository();
  });

  Future<void> open(WidgetTester tester, {String language = 'en'}) async {
    server.user = userJson(language: language);
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.values.byName(language),
        savedSession: savedSession(language: language),
        overrides: [
          ...barePhone,
          authRepositoryProvider.overrideWithValue(server),
        ],
      ),
    );
    await openPage(tester, AppRoutes.profile);
    server.calls.clear();
  }

  for (final (language, title, signOut) in [
    ('fr', 'Numéro de téléphone', 'Se déconnecter'),
    ('ar', 'رقم الهاتف', 'تسجيل الخروج'),
  ]) {
    testWidgets('$language: shows the profile', (tester) async {
      await open(tester, language: language);

      expect(find.text(title), findsOneWidget);
      expect(
        find.text('\u2066+222 22\u00A011\u00A012\u00A022\u2069'),
        findsOneWidget,
      );
      expect(find.text(signOut), findsOneWidget);
    });
  }

  testWidgets('the name can be added', (tester) async {
    await open(tester);
    await tester.tap(find.text('Add your name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Mariem');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(server.calls, ['update user Mariem null']);
    expect(find.text('Mariem'), findsOneWidget);
    expect(find.byType(BottomBar), findsOneWidget);
  });

  testWidgets('the language changes at once and goes to the server', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(find.text('اللغة'), findsOneWidget);
    expect(server.calls, ['update user null ar']);
  });

  for (final entry in ['Language', 'Sign out']) {
    testWidgets('$entry: no tab changes behind the sheet', (tester) async {
      await open(tester);
      await tester.tap(find.text(entry));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Home').hitTestable(), findsNothing);
    });
  }

  testWidgets('sign-out asks first', (tester) async {
    await open(tester);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(server.calls, isEmpty);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('sign-out works without a connection', (tester) async {
    await open(tester);
    server
      ..pause = Completer()
      ..failure = const NetworkFailure();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').last);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    server.pause!.complete();
    await tester.pumpAndSettle();
    expect(server.calls, ['sign out']);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.byType(BottomBar), findsNothing);
  });

  testWidgets('no word is cut in the question, on a small phone', (
    tester,
  ) async {
    // The letters of the test font are much wider than the real ones.
    final font = FontLoader('Arimo')
      ..addFont(rootBundle.load('assets/fonts/Arimo-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Arimo-Bold.ttf'));
    await tester.runAsync(font.load);
    usePhoneView(tester, const Size(320, 640), textScale: 2);
    await open(tester, language: 'fr');
    await scrollToEnd(tester);
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    for (final element
        in find.descendant(of: sheet, matching: find.byType(Text)).evaluate()) {
      final text = find.descendant(
        of: find.byElementPredicate((other) => other == element),
        matching: find.byType(RichText),
      );
      final paragraph = tester.renderObject<RenderParagraph>(text);
      expect(
        paragraph.getMinIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(paragraph.constraints.maxWidth),
        reason: '${element.widget}',
      );
    }
  });
}
