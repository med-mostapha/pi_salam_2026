import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/data/session.dart';
import 'package:salam/features/auth/data/session_store.dart';
import 'package:salam/l10n/language.dart';

import '../support/auth_data.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_reporting.dart';
import '../support/local_server.dart';
import '../support/open_page.dart';

void main() {
  late FakeAuthRepository server;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeAuthRepository();
  });

  /// Starts the app again, with what the phone has kept.
  Future<void> startApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: await readSavedSession(),
        overrides: [
          ...FakeReporting().overrides,
          authRepositoryProvider.overrideWithValue(server),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '22111222');
    await tester.tap(find.text('Send the code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
  }

  testWidgets('signs in with a code, and stays signed in after a restart', (
    tester,
  ) async {
    await startApp(tester);
    expect(find.byType(BottomBar), findsNothing);
    await signIn(tester);
    expect(find.byType(BottomBar), findsOneWidget);

    await startApp(tester);
    expect(find.byType(BottomBar), findsOneWidget);
  });

  testWidgets('Back goes from the code to the number', (tester) async {
    await startApp(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '22111222');
    await tester.tap(find.text('Send the code'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the code'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Your phone number'), findsOneWidget);
    expect(find.text('22111222'), findsOneWidget);
  });

  testWidgets('no tab opens without a session', (tester) async {
    await startApp(tester);
    for (final page in [AppRoutes.home, AppRoutes.newReport]) {
      await openPage(tester, page);
      expect(find.text('Continue'), findsOneWidget, reason: page);
    }
    await openPage(tester, AppRoutes.code);
    expect(find.text('Your phone number'), findsOneWidget);
  });

  testWidgets('an expired session asks for the number and says why', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    await UserStore().write(savedSession().user);
    await TokenStore().start(savedSession().tokens);
    await startApp(tester);
    expect(find.byType(BottomBar), findsOneWidget);

    await ProviderScope.containerOf(tester.element(find.byType(SalamApp)))
        .read(tokenStoreProvider)
        .expire();
    await tester.pumpAndSettle();

    expect(find.byType(BottomBar), findsNothing);
    expect(find.textContaining('session has expired'), findsOneWidget);
    expect(find.text('Your phone number'), findsOneWidget);
  });

  for (final (action, name) in [('Save', 'Mariem'), ('Not now', '')]) {
    testWidgets('$action: a new user goes from the name to Home', (
      tester,
    ) async {
      server.session = Session.fromJson(sessionJson(isNewUser: true));
      await startApp(tester);
      await signIn(tester);
      expect(find.text('Your name'), findsOneWidget);
      expect(find.byType(BottomBar), findsNothing);

      await tester.enterText(find.byType(TextField), name);
      await tester.pump();
      await tester.tap(find.text(action));
      await tester.pumpAndSettle();
      expect(find.byType(BottomBar), findsOneWidget);
      expect((await UserStore().read())!.fullName, name);
    });
  }

  testWidgets('a field agent can only use another number', (tester) async {
    server.session = savedSession(role: 'agent');
    await startApp(tester);
    await signIn(tester);
    expect(find.text('Account not supported'), findsOneWidget);
    expect(find.textContaining('22\u00A011\u00A012\u00A022'), findsOneWidget);

    await openPage(tester, AppRoutes.home);
    expect(find.byType(BottomBar), findsNothing);

    await tester.tap(find.text('Use another number'));
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
    expect(await readSavedSession(), isNull);
  });

  testWidgets('a citizen who becomes an agent leaves the tabs', (tester) async {
    await UserStore().write(savedSession().user);
    await TokenStore().start(savedSession().tokens);
    server.user = userJson(role: 'agent');
    await startApp(tester);

    expect(find.byType(BottomBar), findsNothing);
    expect(find.text('Account not supported'), findsOneWidget);
  });
}
