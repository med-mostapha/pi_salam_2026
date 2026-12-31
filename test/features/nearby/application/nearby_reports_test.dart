import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/reporting/data/location_service.dart';

import '../../../support/auth_data.dart';
import '../../../support/fake_reporting.dart';
import '../../../support/report_data.dart';

void main() {
  const area = (center: LatLng(18.1, -15.9), radius: 900);
  final provider = nearbyReportsProvider(NearbyPage.map);
  late FakeReporting fake;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
    container = ProviderContainer(
      retry: neverRetry,
      overrides: [
        ...fake.overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});
  });

  NearbyReports controller() => container.read(provider.notifier);
  NearbyView view() => container.read(provider);
  List<String> ids() => [for (final report in view().reports) report.id];

  test('the radius goes from the middle of the map to its corner', () {
    const center = LatLng(18, -16);
    final street = areaOfMap(center, const LatLng(18.001, -16));
    expect(street.area.radius, inInclusiveRange(110, 112));
    expect(street.isWhole, isTrue);

    expect(areaOfMap(center, center).area.radius, 10);
    final country = areaOfMap(center, const LatLng(20, -14));
    expect(country.area.radius, 5000);
    expect(country.isWhole, isFalse);
  });

  test('searches the place, and leaves the emergencies out', () async {
    fake.nearby = [
      nearbyJson(),
      nearbyJson(id: 'fire')
        ..['category'] = categoryJson(code: 'fire', group: 'emergency'),
    ];
    await controller().search(area);

    expect(fake.calls, ['nearby null 900']);
    expect(ids(), ['report-1']);
    expect(view().isFull, isFalse);
  });

  test('knows when the server has more', () async {
    fake.nearby = [for (var i = 0; i < 50; i++) nearbyJson(id: '$i')];
    await controller().search(area);

    expect(view().isFull, isTrue);
  });

  test('does not search while the map moves', () async {
    await controller().search(area);
    controller()
      ..moved()
      ..moved();
    expect(view().hasMoved, isTrue);
    expect(fake.calls, hasLength(1));

    await controller().search(area);
    expect(view().hasMoved, isFalse);
    expect(fake.calls, hasLength(2));
  });

  test('only the last search counts', () async {
    fake
      ..nearby = [nearbyJson(id: 'old')]
      ..pause = Completer();
    final first = controller().search(area);
    final pause = fake.pause!;
    fake
      ..pause = null
      ..nearby = [nearbyJson(id: 'new')];
    await controller().search(area);
    pause.complete();
    await first;

    expect(ids(), ['new']);
  });

  test('a failure keeps the reports', () async {
    fake.nearby = [nearbyJson()];
    await controller().search(area);
    fake.nearbyFailure = const NetworkFailure();
    await controller().refresh();
    expect(ids(), ['report-1']);
    expect(view().failure, isA<NetworkFailure>());
    expect(view().isSearching, isFalse);

    fake.nearbyFailure = null;
    await controller().refresh();
    expect(view().failure, isNull);
  });

  test('the server filters the category, and the app the status', () async {
    fake.nearby = [
      nearbyJson(),
      nearbyJson(id: 'report-2', status: 'submitted'),
    ];
    await controller().search(area);
    await controller().filter(status: ReportStatus.submitted);
    expect(ids(), ['report-2']);
    expect(fake.calls, hasLength(1));

    final pothole = Category.fromJson(categoryJson());
    await controller().filter(category: pothole);
    expect(fake.calls.last, 'nearby pothole 900');
    expect(ids(), hasLength(2));
    expect(view().hasFilter, isTrue);

    await controller().filter();
    expect(fake.calls.last, 'nearby null 900');
    expect(view().hasFilter, isFalse);
  });

  group('the position of the phone', () {
    test('is found, or the reason is kept', () async {
      expect(await controller().locate(mayAsk: false), fake.position.point);
      expect(fake.calls, ['locate quietly']);

      fake.locationFailure = const LocationFailure(LocationProblem.off);
      expect(await controller().locate(mayAsk: true), isNull);
      expect(view().problem, LocationProblem.off);
      expect(view().isLocating, isFalse);
    });

    test('is ignored once the user has moved the map', () async {
      fake.pause = Completer();
      final position = controller().locate(mayAsk: true);
      expect(view().isLocating, isTrue);
      controller().moved();
      expect(view().isLocating, isFalse);
      fake.pause!.complete();

      expect(await position, isNull);
    });
  });

  test('a confirmation changes the report on every page', () async {
    fake.nearby = [nearbyJson(), nearbyJson(id: 'report-2')];
    final home = nearbyReportsProvider(NearbyPage.home);
    container.listen(home, (_, _) {});
    await controller().search(area);
    await container.read(home.notifier).search(area);
    container
        .read(lastNearbyChangeProvider.notifier)
        .announce(
          const NearbyChange(
            'report-1',
            confirmations: 3,
            isConfirmedByMe: true,
          ),
        );
    container.read(home);

    for (final view in [view(), container.read(home)]) {
      expect(view.reports.first.confirmationCount, 3);
      expect(view.reports.first.isConfirmedByMe, isTrue);
      expect(view.reports.last.confirmationCount, 2);
    }
    expect(fake.calls, hasLength(2));
  });

  test('an unknown change reads the reports again', () async {
    fake.nearby = [nearbyJson()];
    await controller().search(area);
    fake.nearby = [];
    container
        .read(lastNearbyChangeProvider.notifier)
        .announce(const NearbyChange('report-1'));
    await pumpEventQueue();

    expect(ids(), isEmpty);
  });

  test('forgets everything for another person', () async {
    fake.nearby = [nearbyJson()];
    await controller().search(area);
    container.invalidate(provider);

    expect(view().found, isNull);
    expect(view().area, isNull);
  });

  test('may close while it waits', () async {
    fake.pause = Completer();
    final search = controller().search(area);
    final position = controller().locate(mayAsk: false);
    container.dispose();
    fake.pause!.complete();

    await search;
    expect(await position, isNull);
  });
}
