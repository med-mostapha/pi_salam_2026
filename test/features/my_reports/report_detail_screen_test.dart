import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/widgets/place_map.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/my_reports/presentation/report_detail_screen.dart';

import '../../support/fake_my_reports.dart';
import '../../support/fake_reporting.dart';
import '../../support/fixtures.dart';
import '../../support/local_server.dart';
import '../../support/phone_view.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeMyReports fake;
  setUp(() => fake = FakeMyReports());

  /// Opens a real answer of the server on a page that is high enough to show
  /// it whole.
  Future<void> open(
    WidgetTester tester, {
    String? fixture,
    Map<String, Object?> changes = const {},
    String language = 'en',
  }) async {
    if (fixture != null) {
      fake.detail = MyReportDetail.fromJson(
        reportFixture(fixture)..addAll(changes),
      );
    }
    usePhoneView(tester, const Size(360, 2400));
    await pumpComponent(
      tester,
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ...FakeReporting().overrides,
          appConfigProvider.overrideWithValue(localConfig(8000)),
          myReportsRepositoryProvider.overrideWithValue(fake),
        ],
        child: const ReportDetailScreen('report-1'),
      ),
      language: language,
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows what was sent', (tester) async {
    await open(tester, fixture: 'verified');

    expect(fake.calls, ['read report-1']);
    expect(find.text('Pothole'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
    expect(find.textContaining('A deep hole'), findsOneWidget);
    expect(find.textContaining('Near the market'), findsOneWidget);
    expect(find.text(fake.detail!.report.reference), findsOneWidget);
    expect(find.text('People are in danger'), findsNothing);
  });

  testWidgets('shows the place on a map', (tester) async {
    await open(tester, fixture: 'verified');

    expect(
      tester.widget<PlaceMap>(find.byType(PlaceMap)).place,
      fake.detail!.report.point,
    );
  });

  testWidgets('tells what happened, without the name of the team', (
    tester,
  ) async {
    await open(tester, fixture: 'closed');

    for (final step in [
      'You sent the report.',
      'An operator verified it.',
      'A team was assigned.',
      'The work started.',
      'The team finished. Its work is being checked.',
      'The problem is solved.',
    ]) {
      expect(find.text(step), findsOneWidget, reason: step);
    }
    expect(find.textContaining('Filled with asphalt.'), findsOneWidget);
    expect(find.textContaining('Team North'), findsNothing);
  });

  testWidgets('gives the reason of a refusal', (tester) async {
    await open(tester, fixture: 'rejected');

    expect(find.text('Not accepted'), findsOneWidget);
    expect(
      find.text('Reason: \u2068The photo does not show a road.\u2069'),
      findsOneWidget,
    );
  });

  testWidgets('the badge follows the status, not the last step', (
    tester,
  ) async {
    await open(tester, fixture: 'sent_back');
    expect(fake.detail!.timeline.last.type, ReportEventType.resolved);
    expect(
      tester.widget<StatusBadge>(find.byType(StatusBadge)).status,
      ReportStatus.inProgress,
    );
    expect(find.textContaining('working on it again'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(tester, fixture: 'resolved');
    expect(
      tester.widget<StatusBadge>(find.byType(StatusBadge)).status,
      ReportStatus.resolved,
    );
    expect(find.textContaining('working on it again'), findsNothing);
  });

  testWidgets('explains a grouped report, without a wrong number', (
    tester,
  ) async {
    await open(
      tester,
      fixture: 'grouped',
      changes: {'confirmation_count': 777},
    );

    expect(fake.detail!.report.confirmationCount, 777);
    expect(find.textContaining('handled together'), findsOneWidget);
    expect(find.textContaining('777'), findsNothing);
    // The note of this step is the reference of someone else's report.
    final step = fake.detail!.timeline.firstWhere(
      (event) => event.type == ReportEventType.grouped,
    );
    expect(step.note, isNotEmpty);
    expect(find.textContaining(step.note), findsNothing);
  });

  testWidgets('leaves out what the user did not give', (tester) async {
    await open(
      tester,
      fixture: 'verified',
      changes: {'address': '', 'people_in_danger': true},
    );

    expect(find.text('Landmark'), findsNothing);
    expect(find.text('People are in danger'), findsOneWidget);
  });

  testWidgets('the reference is read from left to right in Arabic', (
    tester,
  ) async {
    await open(tester, fixture: 'verified', language: 'ar');

    expect(
      tester
          .widget<Text>(find.text(fake.detail!.report.reference))
          .textDirection,
      TextDirection.ltr,
    );
  });

  testWidgets('a report of someone else is not found', (tester) async {
    fake.failure = const NotFoundFailure();
    await open(tester);

    expect(find.textContaining('was not found'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('loads, fails, and tries again', (tester) async {
    fake
      ..pause = Completer()
      ..failure = const TimeoutFailure();
    await open(tester);
    expect(find.byType(LoadingCards), findsOneWidget);
    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);

    fake
      ..failure = null
      ..detail = MyReportDetail.fromJson(reportFixture('closed'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Resolved'), findsOneWidget);
  });

  testWidgets('without internet, the report stays, with a warning', (
    tester,
  ) async {
    await open(tester, fixture: 'verified');
    fake.failure = const NetworkFailure();
    await tester.fling(
      find.textContaining('A deep hole'),
      const Offset(0, 600),
      1000,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('A deep hole'), findsOneWidget);
    expect(find.textContaining('may have changed'), findsOneWidget);
  });

  testWidgets('separates the photos of the problem and of the work', (
    tester,
  ) async {
    await open(tester, fixture: 'verified');
    expect(find.text('Photos of the problem'), findsOneWidget);
    expect(find.text('Photos of the work'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await open(tester, fixture: 'closed');
    expect(find.text('Photos of the work'), findsOneWidget);
    expect(find.byType(ServerPhoto), findsNWidgets(2));
  });

  testWidgets('opens the photo that was tapped on the whole screen', (
    tester,
  ) async {
    final photo = (reportFixture('verified')['photos']! as List).first;
    await open(
      tester,
      fixture: 'verified',
      changes: {
        'photos': [photo, photo, photo],
      },
    );
    await tester.tap(find.byType(ServerPhoto).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Photo 2 of 3'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Photo 3 of 3'), findsOneWidget);
    // The test has no internet.
    expect(find.textContaining('photo cannot be shown'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A deep hole'), findsOneWidget);
  });
}
