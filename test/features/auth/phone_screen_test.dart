import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/presentation/phone_screen.dart';

import '../../support/fake_auth_repository.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeAuthRepository server;
  late int codesSent;

  setUp(() {
    server = FakeAuthRepository();
    codesSent = 0;
  });

  Future<void> open(WidgetTester tester, {String language = 'en'}) =>
      pumpComponent(
        tester,
        ProviderScope(
          retry: neverRetry,
          overrides: [authRepositoryProvider.overrideWithValue(server)],
          child: PhoneScreen(onCodeSent: () => codesSent++),
        ),
        language: language,
      );

  Future<void> send(WidgetTester tester, String phone) async {
    await tester.enterText(find.byType(TextField), phone);
    await tester.tap(find.byType(SalamButton));
    await tester.pump();
  }

  for (final (language, phone) in [('fr', '22 11 12 22'), ('ar', '٢٢١١١٢٢٢')]) {
    testWidgets('$language: asks for a code in this language', (tester) async {
      await open(tester, language: language);
      await send(tester, phone);

      expect(server.calls, ['request +22222111222 $language']);
      expect(codesSent, 1);
    });
  }

  testWidgets('the number stays from left to right in Arabic', (tester) async {
    await open(tester, language: 'ar');
    await tester.enterText(find.byType(TextField), '2211');

    expect(
      tester.getCenter(find.text('+222')).dx,
      lessThan(tester.getTopLeft(find.byType(EditableText)).dx),
    );
    await tester.tap(find.byType(SalamButton));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.textContaining('الثمانية'))),
      TextDirection.rtl,
    );
  });

  testWidgets('a number that is too short is not sent', (tester) async {
    await open(tester);
    await send(tester, '2211');
    expect(find.textContaining('8 digits'), findsOneWidget);
    expect(server.calls, isEmpty);

    await tester.enterText(find.byType(TextField), '22111');
    await tester.pumpAndSettle();
    expect(find.textContaining('8 digits'), findsNothing);
  });

  testWidgets('the server can refuse the number', (tester) async {
    server.failure = const InvalidRequestFailure({
      'phone': ['Enter a valid phone number.'],
    });
    await open(tester);
    await send(tester, '99999999');
    await tester.pump();

    expect(find.textContaining('8 digits'), findsOneWidget);
    expect(codesSent, 0);
  });

  testWidgets('waits for the answer and asks only once', (tester) async {
    server.pause = Completer();
    await open(tester);
    await send(tester, '22111222');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(SalamButton));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(server.calls, hasLength(1));

    server.pause!.complete();
    await tester.pumpAndSettle();
    expect(codesSent, 1);
  });

  testWidgets('without a connection, the number stays and can be sent again', (
    tester,
  ) async {
    server.failure = const NetworkFailure();
    await open(tester);
    await send(tester, '22111222');
    await tester.pump();
    expect(find.textContaining('cannot be reached'), findsOneWidget);
    expect(find.text('22111222'), findsOneWidget);
    expect(codesSent, 0);

    server.failure = null;
    await tester.tap(find.byType(SalamButton));
    await tester.pumpAndSettle();
    expect(codesSent, 1);
  });

  testWidgets('counts down until the server accepts again', (tester) async {
    server.failure = const TooManyRequestsFailure(
      retryAfter: Duration(seconds: 62),
    );
    await open(tester);
    await send(tester, '22111222');
    await tester.pump();
    expect(find.textContaining('Wait 1:02'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Wait 0:59'), findsOneWidget);
    await tester.tap(find.byType(SalamButton));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(server.calls, hasLength(1));

    server.failure = null;
    await tester.pump(const Duration(seconds: 59));
    expect(find.textContaining('Wait'), findsNothing);
    await tester.tap(find.byType(SalamButton));
    await tester.pumpAndSettle();
    expect(codesSent, 1);
  });

  testWidgets('goes back to the code that was just sent', (tester) async {
    await open(tester);
    await send(tester, '22111222');
    await tester.tap(find.byType(SalamButton));
    await tester.pump();
    expect(codesSent, 2);
    expect(server.calls, hasLength(1), reason: 'The same code is still good.');

    await send(tester, '33111222');
    expect(server.calls, hasLength(2));
  });
}
