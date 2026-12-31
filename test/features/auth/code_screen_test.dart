import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/presentation/code_screen.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/pump_component.dart';

const _wrongCode = InvalidRequestFailure({
  'code': ['This code is invalid or has expired.'],
});

void main() {
  late FakeAuthRepository server;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeAuthRepository();
  });

  /// Opens the page just after a first code was sent.
  Future<void> open(WidgetTester tester, {String language = 'en'}) async {
    container = ProviderContainer.test(
      retry: neverRetry,
      overrides: [authRepositoryProvider.overrideWithValue(server)],
    );
    // The first code always arrives. What each test prepares comes after.
    final FakeAuthRepository(:failure, :pause) = server;
    server
      ..failure = null
      ..pause = null;
    await container
        .read(signInProvider.notifier)
        .requestCode('+22222111222', AppLanguage.values.byName(language));
    server
      ..failure = failure
      ..pause = pause
      ..calls.clear();
    await pumpComponent(
      tester,
      UncontrolledProviderScope(
        container: container,
        child: const CodeScreen(),
      ),
      language: language,
    );
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump();
    await tester.pump();
  }

  for (final (language, code) in [('fr', '123456'), ('ar', '١٢٣٤٥٦')]) {
    testWidgets('$language: the last digit sends the code', (tester) async {
      server.session = savedSession(language: language);
      await open(tester, language: language);
      expect(find.textContaining('22\u00A011\u00A012\u00A022'), findsOneWidget);

      await type(tester, code);

      expect(server.calls, ['verify +22222111222 123456 $language']);
      expect(container.read(tokenStoreProvider).current!.access, 'access-1');
      expect(container.read(signInProvider).phone, isNull);
    });
  }

  testWidgets('a whole SMS can be pasted', (tester) async {
    await open(tester);
    await type(tester, 'Balagh: your code is 123456. It expires in 5 minutes.');

    expect(server.calls, ['verify +22222111222 123456 en']);
  });

  testWidgets('the phone can propose the code of the SMS', (tester) async {
    await open(tester);

    expect(tester.widget<TextField>(find.byType(TextField)).autofillHints, [
      AutofillHints.oneTimeCode,
    ]);
  });

  testWidgets('a wrong code is explained and can be typed again', (
    tester,
  ) async {
    server.failure = _wrongCode;
    await open(tester);
    await type(tester, '111111');
    expect(find.textContaining('wrong or no longer valid'), findsOneWidget);
    expect(find.text('111111'), findsNothing);
    expect(container.read(tokenStoreProvider).current, isNull);

    server.failure = null;
    await type(tester, '123456');
    expect(container.read(tokenStoreProvider).current, isNotNull);
  });

  testWidgets('a short code is not sent', (tester) async {
    await open(tester);
    await type(tester, '123');
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.textContaining('6 digits'), findsOneWidget);
    expect(server.calls, isEmpty);
  });

  testWidgets('the code is checked only once at a time', (tester) async {
    server.pause = Completer();
    await open(tester);
    await type(tester, '123456');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.widgetWithText(SalamButton, 'Sign in'));
    await tester.pump();
    expect(server.calls, hasLength(1));
    server.pause!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('without a connection, the code stays and can be sent again', (
    tester,
  ) async {
    server.failure = const NetworkFailure();
    await open(tester);
    await type(tester, '123456');
    expect(find.textContaining('cannot be reached'), findsOneWidget);
    expect(find.text('123456'), findsOneWidget);

    server.failure = null;
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(server.calls, hasLength(2));
  });

  testWidgets('waits when the server asks for it', (tester) async {
    server.failure = const TooManyRequestsFailure(
      retryAfter: Duration(seconds: 30),
    );
    await open(tester);
    await type(tester, '123456');
    expect(find.textContaining('Wait 0:30'), findsOneWidget);

    await type(tester, '123');
    await type(tester, '123456');
    expect(server.calls, hasLength(1));

    await tester.pump(const Duration(seconds: 30));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(server.calls, hasLength(2));
  });

  testWidgets('a new code can be asked after 60 seconds', (tester) async {
    await open(tester);
    expect(find.text('New code in 1:00'), findsOneWidget);
    await tester.tap(find.text('New code in 1:00'));
    await tester.pump(const Duration(seconds: 45));
    expect(find.text('New code in 0:15'), findsOneWidget);
    expect(server.calls, isEmpty);

    await tester.pump(const Duration(seconds: 15));
    await tester.tap(find.text('Send a new code'));
    await tester.pumpAndSettle();

    expect(server.calls, ['request +22222111222 en']);
    expect(find.textContaining('a new code'), findsOneWidget);
    expect(find.text('New code in 1:00'), findsOneWidget);
  });

  testWidgets('the wait for a new code is the one of the server', (
    tester,
  ) async {
    server.failure = const TooManyRequestsFailure(
      retryAfter: Duration(minutes: 42),
    );
    await open(tester);
    await tester.pump(const Duration(seconds: 60));
    await tester.tap(find.text('Send a new code'));
    await tester.pumpAndSettle();
    expect(find.text('New code in 42:00'), findsOneWidget);

    // The last code still works.
    server.failure = null;
    await type(tester, '123456');
    expect(container.read(tokenStoreProvider).current, isNotNull);
  });

  testWidgets('after 5 wrong codes, only a new code can work', (tester) async {
    server.failure = _wrongCode;
    await open(tester);
    await tester.pump(const Duration(seconds: 60));
    for (var i = 0; i < 5; i++) {
      expect(find.textContaining('Too many wrong codes'), findsNothing);
      await type(tester, '11111$i');
    }
    expect(find.textContaining('Too many wrong codes'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(server.calls, hasLength(5));

    server.failure = null;
    await tester.tap(find.text('Send a new code'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Too many wrong codes'), findsNothing);
    await type(tester, '123456');
    expect(container.read(tokenStoreProvider).current, isNotNull);
  });

  testWidgets('a connection problem is not a wrong code', (tester) async {
    server.failure = const NetworkFailure();
    await open(tester);
    await type(tester, '123456');

    expect(container.read(signInProvider).wrongCodes, 0);
  });
}
