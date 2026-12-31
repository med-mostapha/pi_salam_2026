import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/salam_map.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/nearby/presentation/map_screen.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';
import 'package:salam/features/nearby/presentation/report_pin.dart';
import 'package:salam/features/reporting/data/location_service.dart';

import '../../../support/auth_data.dart';
import '../../../support/fake_reporting.dart';
import '../../../support/local_server.dart';
import '../../../support/phone_view.dart';
import '../../../support/pump_component.dart';
import '../../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  late List<String> opened;
  setUp(() {
    fake = FakeReporting();
    opened = [];
  });

  Future<void> open(WidgetTester tester) async {
    usePhoneView(tester, const Size(360, 720));
    await pumpComponent(
      tester,
      MapScreen(onOpenMine: opened.add),
      overrides: [
        ...fake.overrides,
        appConfigProvider.overrideWithValue(localConfig(8000)),
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
  }

  /// A report that the map shows when it is at [FakeReporting.position].
  Map<String, Object?> here(String id, {String status = 'verified'}) =>
      nearbyJson(id: id, status: status)
        ..['latitude'] = fake.position.point.latitude
        ..['longitude'] = fake.position.point.longitude;

  MapCamera camera(WidgetTester tester) =>
      tester.widget<SalamMap>(find.byType(SalamMap)).controller.camera;

  testWidgets('goes to the user, and shows the reports there', (tester) async {
    fake.nearby = [here('1'), here('2', status: 'in_progress')];
    await open(tester);

    expect(camera(tester).center, fake.position.point);
    expect(find.byType(ReportPin), findsNWidgets(2));
    expect(find.byType(CenterPin), findsNothing);
    expect(find.text('2 open reports here'), findsOneWidget);
    expect(find.byIcon(Icons.trip_origin), findsNWidgets(2));
    expect(find.byIcon(Icons.construction_outlined), findsOneWidget);
  });

  testWidgets('searches, finds nothing, fails, and tries again', (
    tester,
  ) async {
    fake.pause = Completer();
    await open(tester);
    expect(find.text('Looking for reports…'), findsOneWidget);

    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.text('No open report here.'), findsOneWidget);

    fake.nearbyFailure = const NetworkFailure();
    await tester.tap(find.byTooltip('My position'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake
      ..nearbyFailure = null
      ..nearby = [here('1')];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('1 open report here'), findsOneWidget);
  });

  testWidgets('searches where the map was moved, only when told', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Search this area'), findsNothing);
    final before = fake.calls.length;

    await tester.drag(find.byType(FlutterMap), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(fake.calls, hasLength(before));

    fake.nearby = [here('1')];
    await tester.tap(find.text('Search this area'));
    await tester.pumpAndSettle();
    expect(fake.calls, hasLength(before + 1));
    expect(find.text('1 open report here'), findsOneWidget);
    expect(find.text('Search this area'), findsNothing);
  });

  testWidgets('says when the server has more, or the map is too wide', (
    tester,
  ) async {
    fake.nearby = [for (var i = 0; i < 50; i++) here('$i')];
    await open(tester);
    expect(find.textContaining('Zoom in to see the others'), findsOneWidget);

    fake.nearby = [];
    final map = tester.widget<SalamMap>(find.byType(SalamMap));
    map.controller.move(camera(tester).center, 10);
    map.onMoved!(camera(tester).center);
    await tester.pump();
    await tester.tap(find.text('Search this area'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, 'nearby null 5000');
    expect(find.textContaining('within 5 km of the middle'), findsOneWidget);
  });

  testWidgets('filters by category and by status', (tester) async {
    fake.nearby = [here('1'), here('2', status: 'submitted')];
    await open(tester);

    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(find.text('Fire'), findsNothing, reason: 'No emergency.');
    await tester.tap(find.text('Other incident'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, startsWith('nearby other '));
    expect(find.text('Other incident'), findsOneWidget);
    final searches = fake.calls.length;

    await tester.ensureVisible(find.text('Status'));
    await tester.tap(find.text('Status'));
    await tester.pumpAndSettle();
    expect(find.text('Resolved'), findsNothing, reason: 'Only open reports.');
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.text('1 open report here'), findsOneWidget);
    expect(fake.calls, hasLength(searches));

    await tester.ensureVisible(find.text('Other incident'));
    await tester.tap(find.text('Other incident'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(fake.calls.last, startsWith('nearby null '));
    expect(find.text('1 open report here'), findsOneWidget);
  });

  testWidgets('says why the categories are missing', (tester) async {
    fake.categoryFailure = const NetworkFailure();
    await open(tester);
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake.categoryFailure = null;
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    expect(find.text('Other incident'), findsOneWidget);
    expect(find.textContaining('cannot be reached'), findsNothing);
  });

  testWidgets('a pin opens its report, and mine leads to its page', (
    tester,
  ) async {
    fake.nearby = [here('1')..['is_mine'] = true];
    await open(tester);
    await tester.tap(find.byType(ReportPin));
    await tester.pumpAndSettle();
    expect(find.text('You sent this report.'), findsOneWidget);

    await tester.tap(find.text('Follow this report'));
    await tester.pumpAndSettle();
    expect(opened, ['1']);
    expect(find.text('You sent this report.'), findsNothing);
  });

  testWidgets('without a position, it opens on Nouakchott and explains', (
    tester,
  ) async {
    fake.locationFailure = const LocationFailure(LocationProblem.denied);
    await open(tester);
    expect(camera(tester).center, SalamMap.city);
    expect(fake.calls, contains(startsWith('nearby null ')));
    expect(find.textContaining('the map shows Nouakchott'), findsOneWidget);

    fake.locationFailure = null;
    await tester.ensureVisible(find.text('Allow'));
    await tester.tap(find.text('Allow'));
    await tester.pumpAndSettle();
    expect(camera(tester).center, fake.position.point);
    expect(find.textContaining('Nouakchott'), findsNothing);
  });

  testWidgets('moving the map makes the position unnecessary', (tester) async {
    fake.locationFailure = const LocationFailure(LocationProblem.notFound);
    await open(tester);
    expect(find.text('Try again'), findsOneWidget);
    await tester.drag(find.byType(FlutterMap), const Offset(0, 100));
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsNothing);
    expect(find.text('Search this area'), findsOneWidget);
  });

  testWidgets('shows the same reports as a list, and goes back', (
    tester,
  ) async {
    fake.nearby = [here('1'), here('2')];
    await open(tester);
    final place = camera(tester).center;
    await tester.tap(find.byTooltip('Show as a list'));
    await tester.pumpAndSettle();
    expect(find.byType(NearbyCard), findsNWidgets(2));
    expect(find.byType(ReportPin), findsNothing);
    expect(find.text('2 open reports here'), findsOneWidget);

    await tester.tap(find.byType(NearbyCard).first);
    await tester.pumpAndSettle();
    expect(find.text('I see it too'), findsOneWidget);
    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Show the map'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportPin), findsNWidgets(2));
    expect(camera(tester).center, place);
  });

  testWidgets('without images, nothing covers the message', (tester) async {
    fake
      ..mapImages = MapImages.fail
      ..nearby = [here('1')];
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('map cannot be shown'), findsOneWidget);
    expect(find.byType(MyPositionButton), findsNothing);

    await tester.tap(find.byTooltip('Show as a list'));
    await tester.pumpAndSettle();
    expect(find.byType(NearbyCard), findsOneWidget);
  });
}
