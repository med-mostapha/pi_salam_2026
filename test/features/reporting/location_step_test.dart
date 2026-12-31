import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_map.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/location_step.dart';

import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/pump_component.dart';
import '../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  setUp(() => fake = FakeReporting());

  Future<void> open(WidgetTester tester, {ReportPosition? saved}) async {
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [
          ...fake.overrides,
          appConfigProvider.overrideWithValue(localConfig(8000)),
          reportFlowProvider.overrideWithBuild(
            (ref, _) => ReportFlow(
              step: ReportStep.location,
              draft: ReportDraft.empty().copyWith(
                category: Category.fromJson(categoryJson()),
                position: saved,
              ),
            ),
          ),
        ],
        child: LocationStep(onLeave: () {}),
      ),
    );
    await tester.pump();
  }

  LatLng center(WidgetTester tester) => tester
      .widget<FlutterMap>(find.byType(FlutterMap))
      .mapController!
      .camera
      .center;
  SalamButton confirm(WidgetTester tester) => tester.widget<SalamButton>(
    find.widgetWithText(SalamButton, 'Confirm this place'),
  );
  ReportPosition? chosen(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(LocationStep)))
          .read(reportFlowProvider)
          .draft
          .position;

  testWidgets('goes to the position of the phone', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();

    expect(center(tester).latitude, closeTo(18.1, 1e-6));
    expect(find.textContaining('within 12 m'), findsOneWidget);

    await tester.tap(find.text('Confirm this place'));
    await tester.pump();
    expect(chosen(tester)!.accuracy, 12);
  });

  testWidgets('the pin is exactly on the center of the map', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();

    final icon = tester.getRect(find.byIcon(Icons.location_on));
    // The drawing of the icon ends at 22 of its 24 units.
    final tip = icon.top + icon.height * 22 / 24;
    final map = tester.getRect(find.byType(FlutterMap));
    expect(tip, moreOrLessEquals(map.center.dy, epsilon: 0.5));
    expect(icon.center.dx, map.center.dx);
  });

  testWidgets('the user corrects the place by moving the map', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();
    final before = center(tester);
    await tester.drag(find.byType(FlutterMap), const Offset(0, 100));
    await tester.pumpAndSettle();

    expect(find.textContaining('the place you chose'), findsOneWidget);
    await tester.tap(find.text('Confirm this place'));
    await tester.pump();
    expect(chosen(tester)!.accuracy, 0);
    expect(chosen(tester)!.point.latitude, greaterThan(before.latitude));
  });

  testWidgets('a position that comes late does not move the pin back', (
    tester,
  ) async {
    fake.pause = Completer();
    await open(tester);
    expect(find.textContaining('Looking for your position'), findsOneWidget);
    expect(confirm(tester).onPressed, isNull, reason: 'No place yet.');

    await tester.drag(find.byType(FlutterMap), const Offset(0, 100));
    await tester.pump();
    final placed = center(tester);
    fake.pause!.complete();
    await tester.pumpAndSettle();

    expect(center(tester).latitude, closeTo(placed.latitude, 0.01));
    expect(find.textContaining('the place you chose'), findsOneWidget);
  });

  testWidgets('warns when the position is not precise', (tester) async {
    fake.position = const ReportPosition(LatLng(18.1, -15.9), accuracy: 900.2);
    await open(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('only known within 901 m'), findsOneWidget);
  });

  for (final (problem, text, button, call) in [
    (LocationProblem.off, 'turned off', 'Open the settings', 'settings off'),
    (
      LocationProblem.blocked,
      'may not see',
      'Open the settings',
      'settings blocked',
    ),
    (LocationProblem.denied, 'may not see', 'Allow', 'locate'),
    (LocationProblem.notFound, 'was not found', 'Try again', 'locate'),
  ]) {
    testWidgets('${problem.name}: explains it, and the map still works', (
      tester,
    ) async {
      fake.locationFailure = LocationFailure(problem);
      await open(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining(text), findsOneWidget);
      expect(confirm(tester).onPressed, isNull);

      fake.calls.clear();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(fake.calls, [call]);

      await tester.drag(find.byType(FlutterMap), const Offset(50, 0));
      await tester.pumpAndSettle();
      expect(confirm(tester).onPressed, isNotNull);
    });
  }

  testWidgets('tries again after a visit to the settings', (tester) async {
    fake.locationFailure = const LocationFailure(LocationProblem.off);
    await open(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the settings'));
    fake.locationFailure = null;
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

    expect(find.textContaining('within 12 m'), findsOneWidget);
  });

  testWidgets('coming back keeps the place that was chosen', (tester) async {
    await open(tester, saved: const ReportPosition(LatLng(18.2, -15.8)));
    await tester.pumpAndSettle();

    expect(center(tester).latitude, closeTo(18.2, 1e-6));
    expect(fake.calls, isEmpty);
  });

  group('without a map', () {
    setUp(() => fake.mapImages = MapImages.fail);

    testWidgets('says so, and sends the position of the phone', (tester) async {
      await open(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('map cannot be shown'), findsOneWidget);
      expect(find.textContaining('Your position will be sent'), findsOneWidget);
      expect(find.byTooltip('My position'), findsNothing);

      await tester.tap(find.text('Confirm this place'));
      await tester.pump();
      expect(chosen(tester)!.accuracy, 12);
    });

    testWidgets('nobody can place the pin blindly', (tester) async {
      fake.locationFailure = const LocationFailure(LocationProblem.denied);
      await open(tester);
      await tester.pumpAndSettle();
      final before = center(tester);
      expect(find.textContaining('Allow it to give'), findsOneWidget);
      await tester.dragFrom(const Offset(20, 200), const Offset(0, 80));
      await tester.pumpAndSettle();

      expect(center(tester), before);
      expect(confirm(tester).onPressed, isNull);
    });

    testWidgets('the map comes back with "Try again"', (tester) async {
      fake.locationFailure = const LocationFailure(LocationProblem.denied);
      await open(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('map cannot be shown'), findsOneWidget);

      fake.mapImages = MapImages.load;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.textContaining('map cannot be shown'), findsNothing);

      await tester.drag(find.byType(FlutterMap), const Offset(0, 80));
      await tester.pumpAndSettle();
      expect(confirm(tester).onPressed, isNotNull);
    });

    testWidgets('a place moved to where the map is missing is not kept', (
      tester,
    ) async {
      fake.mapImages = MapImages.load;
      await open(tester);
      await tester.pumpAndSettle();
      fake.mapImages = MapImages.fail;
      for (var i = 0; i < 8; i++) {
        if (find.text('Try again').evaluate().isNotEmpty) break;
        await tester.drag(find.byType(FlutterMap), const Offset(0, 200));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('Without the map'), findsOneWidget);
      expect(confirm(tester).onPressed, isNull);

      await tester.tap(find.text('My position'));
      await tester.pumpAndSettle();
      expect(confirm(tester).onPressed, isNotNull);
    });

    testWidgets('a place confirmed before is kept', (tester) async {
      await open(tester, saved: const ReportPosition(LatLng(18.2, -15.8)));
      await tester.pumpAndSettle();

      expect(find.textContaining('chose before is kept'), findsOneWidget);
      expect(confirm(tester).onPressed, isNotNull);
    });

    testWidgets('a map that never answers is explained after 10 seconds', (
      tester,
    ) async {
      fake.mapImages = MapImages.hang;
      await open(tester);
      await tester.pump(const Duration(seconds: 9));
      expect(find.textContaining('map cannot be shown'), findsNothing);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('map cannot be shown'), findsOneWidget);
    });
  });

  testWidgets('names the authors of the map', (tester) async {
    await open(tester);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(SalamMap),
        matching: find.text('© OpenStreetMap contributors'),
      ),
      findsOneWidget,
    );
  });
}
