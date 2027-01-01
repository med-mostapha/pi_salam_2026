import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/notifications/presentation/notification_tile.dart';
import 'package:salam/features/notifications/presentation/notifications_screen.dart';

import '../../support/auth_data.dart';
import '../../support/fake_my_reports.dart';
import '../../support/fake_notifications.dart';
import '../../support/fake_reporting.dart';
import '../../support/fixtures.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeNotifications fake;
  late FakeMyReports reports;
  late List<String> opened;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeNotifications();
    opened = [];
    reports = FakeMyReports()
      ..detail = MyReportDetail.fromJson(reportFixture('closed'));
  });

  Future<FakeReporting> open(WidgetTester tester) async {
    final reporting = FakeReporting()
      ..notifications = fake
      ..myReports = reports;
    await pumpComponent(
      tester,
      NotificationsScreen(
        onOpenReport: opened.add,
        onOpenReports: () => opened.add('all'),
      ),
      overrides: [
        ...reporting.overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    await tester.pumpAndSettle();
    return reporting;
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

  List<bool> dots(WidgetTester tester) => [
    for (final tile in tester.widgetList<NotificationTile>(
      find.byType(NotificationTile),
    ))
      tile.news.isRead,
  ];

  testWidgets('a tap marks one as read, even without an answer', (
    tester,
  ) async {
    fake
      ..add(newsJson('1'))
      ..add(newsJson('2'));
    await open(tester);
    fake.failure = const NetworkFailure();
    await tester.tap(find.byType(NotificationTile).first);
    await tester.pumpAndSettle();
    expect(dots(tester), [true, false]);
    expect(fake.calls, contains('read 1'));
  });

  testWidgets('marks all as read, and says when it failed', (tester) async {
    fake
      ..add(newsJson('1'))
      ..add(newsJson('2'));
    await open(tester);
    fake.failure = const NetworkFailure();
    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();
    expect(dots(tester), [false, false]);
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake.failure = null;
    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();
    expect(dots(tester), [true, true]);
    expect(find.byTooltip('Mark all as read'), findsNothing);
  });

  testWidgets('opens the report, mine or the one that was joined', (
    tester,
  ) async {
    fake
      ..add(newsJson('1', report: 'mine'))
      ..add(newsJson('2', report: 'main'))
      ..add(newsJson('3', report: 'gone'));
    reports
      ..joined['main'] = 'my joined one'
      ..missing.add('gone');
    await open(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(NotificationTile).at(i));
      await tester.pumpAndSettle();
    }
    expect(opened, ['mine', 'my joined one', 'all']);
  });

  testWidgets('says why the report does not open', (tester) async {
    fake.add(newsJson('1'));
    reports.failure = const NetworkFailure();
    await open(tester);
    await tester.tap(find.byType(NotificationTile));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.textContaining('cannot be reached'), findsOneWidget);
  });

  testWidgets('a copy has its date, and is replaced with the network', (
    tester,
  ) async {
    fake
      ..savedAt = DateTime(2026, 12, 31, 14, 5)
      ..add(newsJson('1'));
    final reporting = await open(tester);
    expect(find.textContaining('You are offline'), findsOneWidget);
    expect(find.byType(NotificationTile), findsOneWidget);

    fake.savedAt = null;
    reporting.network.add(false);
    await tester.pump();
    reporting.network.add(true);
    await tester.pumpAndSettle();
    expect(find.textContaining('You are offline'), findsNothing);
  });
}
