import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/auth/presentation/name_screen.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeAuthRepository server;
  late int saved;
  late int skipped;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    server = FakeAuthRepository();
    saved = 0;
    skipped = 0;
  });

  Future<void> open(
    WidgetTester tester, {
    bool isNewUser = true,
    String fullName = '',
    String language = 'en',
  }) => pumpComponent(
    tester,
    ProviderScope(
      retry: neverRetry,
      overrides: [
        authRepositoryProvider.overrideWithValue(server),
        savedTokensProvider.overrideWithValue(savedSession().tokens),
        savedUserProvider.overrideWithValue(
          savedSession(fullName: fullName).user,
        ),
      ],
      child: NameScreen(
        onSkip: isNewUser ? () => skipped++ : null,
        onSaved: () => saved++,
      ),
    ),
    language: language,
  );

  for (final (language, name, save) in [
    ('fr', 'Mariem Mint Ahmed', 'Enregistrer'),
    ('ar', 'مريم', 'حفظ'),
  ]) {
    testWidgets('$language: saves the name', (tester) async {
      await open(tester, language: language);
      await tester.enterText(find.byType(TextField), '  $name ');
      await tester.pump();
      await tester.tap(find.text(save));
      await tester.pumpAndSettle();

      expect(server.calls, ['update user $name null']);
      expect(saved, 1);
    });
  }

  testWidgets('a new user can go on without a name', (tester) async {
    await open(tester);
    await tester.tap(find.text('Save'));
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(server.calls, isEmpty, reason: 'There is nothing to save.');

    await tester.tap(find.text('Not now'));
    expect(skipped, 1);
  });

  testWidgets('the name can be changed and deleted later', (tester) async {
    await open(tester, isNewUser: false, fullName: 'Mariem');
    expect(find.text('Mariem'), findsOneWidget);
    expect(find.text('Not now'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(server.calls, ['update user  null']);
    expect(saved, 1);
  });

  testWidgets('without a connection, the name stays in the field', (
    tester,
  ) async {
    server.failure = const NetworkFailure();
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Mariem');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.textContaining('cannot be reached'), findsOneWidget);
    expect(find.text('Mariem'), findsOneWidget);
    expect(saved, 0);
  });

  testWidgets('the name stops at the limit of the server', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'a' * 130);

    expect(find.text('a' * 120), findsOneWidget);
  });
}
