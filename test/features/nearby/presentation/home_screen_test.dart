import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';
import 'package:salam/features/nearby/presentation/home_screen.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';
import 'package:salam/features/nearby/presentation/nearby_details.dart';
import 'package:salam/features/reporting/data/location_service.dart';

import '../../../support/auth_data.dart';
import '../../../support/fake_my_reports.dart';
import '../../../support/fake_reporting.dart';
import '../../../support/phone_view.dart';
import '../../../support/pump_component.dart';
import '../../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  late int newReports;
  late List<String> opened;
  setUp(() {
    fake = FakeReporting();
    newReports = 0;
    opened = [];
  });

  Future<void> open(WidgetTester tester) async {
    usePhoneView(tester, const Size(360, 1200));
    await pumpComponent(
      tester,
      HomeScreen(onReport: () => newReports++, onOpenMine: opened.add),
      overrides: [
        ...fake.overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    await tester.pump();
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('starts a new report', (tester) async {
    await open(tester);
    await tap(tester, 'Report a problem');

    expect(newReports, 1);
  });

  testWidgets('shows the reports within 5 km, without asking anything', (
    tester,
  ) async {
    fake.nearby = [
      nearbyJson(),
      nearbyJson(id: 'report-2', status: 'submitted', isMine: true),
      nearbyJson(id: 'report-3', isConfirmedByMe: true),
    ];
    await open(tester);

    expect(fake.calls, ['locate quietly', 'nearby null 5000']);
    expect(find.byType(NearbyCard), findsNWidgets(3));
    expect(find.textContaining('12 m away'), findsNWidgets(3));
    expect(find.text('Confirmed by 2 people'), findsOneWidget);
    expect(find.text('You sent this report.'), findsOneWidget);
    expect(find.text('You have already confirmed it.'), findsOneWidget);
    expect(find.textContaining('nearest reports'), findsNothing);
  });

  testWidgets('says when there is nothing, or more than it shows', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('No open report'), findsOneWidget);

    fake.nearby = [for (var i = 0; i < 50; i++) nearbyJson(id: '$i')];
    await tester.fling(
      find.textContaining('No open report'),
      const Offset(0, 600),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('Only the 50 nearest reports are shown.'), findsOneWidget);
  });

  testWidgets('asks for the permission only when the user wants it', (
    tester,
  ) async {
    fake.locationFailure = const LocationFailure(LocationProblem.denied);
    await open(tester);
    expect(find.textContaining('Allow the app'), findsOneWidget);

    fake
      ..locationFailure = null
      ..nearby = [nearbyJson()];
    await tap(tester, 'Allow');
    expect(fake.calls, ['locate quietly', 'locate', 'nearby null 5000']);
    expect(find.byType(NearbyCard), findsOneWidget);
  });

  testWidgets('looks again after the settings of the phone', (tester) async {
    fake.locationFailure = const LocationFailure(LocationProblem.off);
    await open(tester);
    await tap(tester, 'Open the settings');
    expect(fake.calls.last, 'settings off');

    fake
      ..locationFailure = null
      ..nearby = [nearbyJson()];
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(NearbyCard), findsOneWidget);
  });

  testWidgets('loads, fails, and tries again', (tester) async {
    fake.pause = Completer();
    await open(tester);
    expect(find.byType(LoadingCards), findsOneWidget);

    fake.nearbyFailure = const NetworkFailure();
    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake
      ..nearbyFailure = null
      ..nearby = [nearbyJson()];
    await tap(tester, 'Try again');
    expect(find.byType(NearbyCard), findsOneWidget);
  });

  testWidgets('without internet, the reports stay, with a warning', (
    tester,
  ) async {
    fake.nearby = [nearbyJson()];
    await open(tester);
    fake.nearbyFailure = const NetworkFailure();
    await tester.fling(find.byType(NearbyCard), const Offset(0, 600), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(NearbyCard), findsOneWidget);
    expect(find.textContaining('may have changed'), findsOneWidget);
  });

  testWidgets('shows my latest report, open or finished', (tester) async {
    fake.myReports
      ..open = [
        [myReport('old', createdAt: '2026-12-01T10:00:00Z')],
      ]
      ..finished = [
        [myReport('new', status: 'closed', createdAt: '2026-12-02T10:00:00Z')],
      ];
    await open(tester);
    expect(find.text('Your latest report'), findsOneWidget);
    expect(find.byType(ReportCard), findsOneWidget);
    await tester.tap(find.byType(ReportCard));
    expect(opened, ['new']);
  });

  testWidgets('leaves my latest report out when there is none', (tester) async {
    await open(tester);
    expect(find.text('Your latest report'), findsNothing);
  });

  testWidgets('a card opens its report, which hides what is not verified', (
    tester,
  ) async {
    fake.nearby = [nearbyJson(status: 'submitted', description: '')];
    await open(tester);
    await tester.tap(find.byType(NearbyCard));
    await tester.pumpAndSettle();

    expect(find.byType(NearbyDetails), findsOneWidget);
    expect(find.textContaining('once it has been verified'), findsOneWidget);
    expect(find.text('Follow this report'), findsNothing);
  });
}
