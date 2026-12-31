import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

/// Why the phone gives no position.
enum LocationProblem {
  /// The location of the phone is turned off.
  off,

  /// The user refused, and can be asked again.
  denied,

  /// The user refused for good. Only the settings can change it.
  blocked,

  /// No position in time, for example inside a building.
  notFound,
}

class LocationFailure implements Exception {
  const LocationFailure(this.problem);

  final LocationProblem problem;
}

/// The position of the phone.
class LocationService {
  static const _timeLimit = Duration(seconds: 20);

  /// Finds where the phone is. Asks for the permission when needed, unless
  /// [mayAsk] is false: then a missing permission counts as refused.
  ///
  /// Throws a [LocationFailure].
  Future<ReportPosition> locate({bool mayAsk = true}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw const LocationFailure(LocationProblem.off);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && mayAsk) {
        permission = await Geolocator.requestPermission();
      }
      switch (permission) {
        case LocationPermission.denied:
          throw const LocationFailure(LocationProblem.denied);
        case LocationPermission.deniedForever:
          throw const LocationFailure(LocationProblem.blocked);
        case LocationPermission.whileInUse ||
            LocationPermission.always ||
            LocationPermission.unableToDetermine:
          break;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return ReportPosition(
        LatLng(position.latitude, position.longitude),
        accuracy: position.accuracy,
      );
    } on LocationServiceDisabledException {
      throw const LocationFailure(LocationProblem.off);
    } on PermissionDeniedException {
      throw const LocationFailure(LocationProblem.denied);
    } on TimeoutException {
      throw const LocationFailure(LocationProblem.notFound);
    } on PositionUpdateException {
      throw const LocationFailure(LocationProblem.notFound);
    } on PermissionRequestInProgressException {
      throw const LocationFailure(LocationProblem.denied);
    } on PlatformException {
      throw const LocationFailure(LocationProblem.notFound);
    }
  }

  /// Opens the settings of the phone that solve [problem].
  Future<void> openSettings(LocationProblem problem) async {
    switch (problem) {
      case LocationProblem.off:
        await Geolocator.openLocationSettings();
      case LocationProblem.blocked:
        await Geolocator.openAppSettings();
      case LocationProblem.denied || LocationProblem.notFound:
        break;
    }
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);
