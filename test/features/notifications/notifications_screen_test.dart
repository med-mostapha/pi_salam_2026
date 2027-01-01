import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/notifications/presentation/notification_tile.dart';
import 'package:salam/features/notifications/presentation/notifications_screen.dart';

import '../../support/auth_data.dart';
import '../../support/fake_notifications.dart';
import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeNotifications fake;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeNotifications();
  });

  Future<void> open(WidgetTester tester) async {
    await pumpComponent(
      tester,
      const NotificationsScreen(),
      overrides: [
        ...(FakeReporting()..notifications = fake).overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows all the news, or only the unread ones', (tester) async {
    fake
      ..add(newsJson('1'))
      ..add(newsJson('2', isRead: true));
    await open(tester);
    expect(find.byType(NotificationTile), findsNWidgets(2));

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationTile), findsOneWidget);
    expect(fake.calls, containsAll(['all 1', 'unread 1']));
  });

  testWidgets('says when there is nothing', (tester) async {
    await open(tester);
    expect(find.textContaining('No news yet'), findsOneWidget);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('You have read everything.'), findsOneWidget);
  });

  testWidgets('reads the next page near the end', (tester) async {
    fake.pageSize = 10;
    for (var i = 0; i < 15; i++) {
      fake.add(newsJson('$i', isRead: true));
    }
    await open(tester);
    await tester.drag(
      find.byType(NotificationTile).first,
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();
    expect(fake.calls, contains('all 2'));
  });

  testWidgets('offers to try again', (tester) async {
    fake.failure = const NetworkFailure();
    await open(tester);
    fake
      ..failure = null
      ..add(newsJson('1'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationTile), findsOneWidget);
  });
}
