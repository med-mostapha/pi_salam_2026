import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/features/notifications/presentation/notification_tile.dart';
import 'package:salam/l10n/language.dart';

import '../support/auth_data.dart';
import '../support/fake_notifications.dart';
import '../support/fake_reporting.dart';
import '../support/local_server.dart';

void main() {
  testWidgets('counts the news again when the app returns to the front', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final fake = FakeReporting();
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: savedSession(),
        overrides: fake.overrides,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNothing);
    expect(find.text('Recent updates'), findsNothing);

    fake.notifications.add(newsJson('1'));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Recent updates'), findsOneWidget);
    expect(find.byType(NotificationTile), findsOneWidget);
  });

  testWidgets('says when the phone has no network', (tester) async {
    final fake = FakeReporting();
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: savedSession(),
        overrides: fake.overrides,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet'), findsNothing);

    fake.network.add(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet'), findsOneWidget);

    fake.network.add(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet'), findsNothing);
  });
}
