import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/notifications/presentation/notifications_button.dart';

import '../../support/auth_data.dart';
import '../../support/fake_notifications.dart';
import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeNotifications fake;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeNotifications()
      ..add(newsJson('1'))
      ..add(newsJson('2'))
      ..add(newsJson('3', isRead: true));
  });

  Future<ProviderContainer> open(
    WidgetTester tester, {
    String role = 'citizen',
  }) async {
    await pumpComponent(
      tester,
      NotificationsButton(onPressed: () {}),
      overrides: [
        ...(FakeReporting()..notifications = fake).overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession(role: role).user),
        ),
      ],
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(
      tester.element(find.byType(NotificationsButton)),
    );
  }

  testWidgets('shows the number, and nothing for zero', (tester) async {
    final container = await open(tester);
    expect(find.text('2'), findsOneWidget);
    expect(find.byTooltip('Notifications: 2 unread'), findsOneWidget);

    container.read(unreadCountProvider.notifier).markRead(1);
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
    container.read(unreadCountProvider.notifier).markRead();
    await tester.pump();
    expect(find.byTooltip('Notifications'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('keeps the number when the server does not answer', (
    tester,
  ) async {
    final container = await open(tester);
    fake.failure = const NetworkFailure();
    await container.read(unreadCountProvider.notifier).refresh();
    await tester.pump();
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('asks nothing for an account of the staff', (tester) async {
    await open(tester, role: 'agent');
    expect(fake.calls, isEmpty);
  });
}
