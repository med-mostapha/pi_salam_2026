import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator_platform_interface/geolocator_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:salam/features/reporting/data/location_service.dart';

class _FakePhone extends GeolocatorPlatform with MockPlatformInterfaceMixin {
  final calls = <String>[];
  var isOn = true;
  var permission = LocationPermission.whileInUse;
  var answer = LocationPermission.whileInUse;
  Exception? failure;
  Duration? timeLimit;

  @override
  Future<bool> isLocationServiceEnabled() async => isOn;

  @override
  Future<LocationPermission> checkPermission() async => permission;

  @override
  Future<LocationPermission> requestPermission() async {
    calls.add('ask');
    return answer;
  }

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    timeLimit = locationSettings?.timeLimit;
    if (failure != null) throw failure!;
    return Position(
      latitude: 18.0866,
      longitude: -15.975,
      timestamp: DateTime.utc(2026, 12, 31),
      accuracy: 12.5,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
    );
  }

  @override
  Future<bool> openAppSettings() async {
    calls.add('app settings');
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    calls.add('location settings');
    return true;
  }
}

void main() {
  late _FakePhone phone;
  final service = LocationService();

  setUp(() => GeolocatorPlatform.instance = phone = _FakePhone());

  Matcher failsWith(LocationProblem problem) => throwsA(
    isA<LocationFailure>().having((e) => e.problem, 'problem', problem),
  );

  test('gives the position with its accuracy', () async {
    final position = await service.locate();

    expect(position.point.latitude, 18.0866);
    expect(position.point.longitude, -15.975);
    expect(position.accuracy, 12.5);
    expect(phone.calls, isEmpty, reason: 'It is already allowed.');
    expect(phone.timeLimit, const Duration(seconds: 20));
  });

  test('asks for the permission when it is needed', () async {
    phone.permission = LocationPermission.denied;
    await service.locate();
    expect(phone.calls, ['ask']);

    phone.answer = LocationPermission.denied;
    await expectLater(service.locate(), failsWith(LocationProblem.denied));
  });

  test('does not ask again after a refusal for good', () async {
    phone.permission = LocationPermission.deniedForever;

    await expectLater(service.locate(), failsWith(LocationProblem.blocked));
    expect(phone.calls, isEmpty);
  });

  test('says when the location is turned off', () async {
    phone.isOn = false;
    await expectLater(service.locate(), failsWith(LocationProblem.off));

    phone
      ..isOn = true
      ..failure = const LocationServiceDisabledException();
    await expectLater(service.locate(), failsWith(LocationProblem.off));
  });

  for (final failure in [
    TimeoutException('No position'),
    const PositionUpdateException('No position'),
    PlatformException(code: 'ERROR'),
  ]) {
    test('no position: ${failure.runtimeType}', () async {
      phone.failure = failure;

      await expectLater(service.locate(), failsWith(LocationProblem.notFound));
    });
  }

  test('opens the settings that solve the problem', () async {
    for (final problem in LocationProblem.values) {
      await service.openSettings(problem);
    }

    expect(phone.calls, ['location settings', 'app settings']);
  });

  test('the manifest asks for the position only while the app is open', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();

    expect(manifest, contains('android.permission.ACCESS_FINE_LOCATION'));
    // Android 12 and later ignores a request for the exact position alone.
    expect(manifest, contains('android.permission.ACCESS_COARSE_LOCATION'));
    expect(manifest, isNot(contains('ACCESS_BACKGROUND_LOCATION')));
  });
}
