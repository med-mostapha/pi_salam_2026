import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';

/// How far to look for the same problem, in metres.
///
/// The server joins reports that are closer than [duplicateRadius]. The phone
/// can be wrong by [accuracy], so the search goes that much further. The server
/// accepts 10 to 5000 m only.
int searchRadius({required int duplicateRadius, required double accuracy}) =>
    (duplicateRadius + accuracy).ceil().clamp(10, 5000);

/// The open reports around a place. Every method throws an [ApiFailure] when it
/// fails.
class NearbyRepository {
  const NearbyRepository(this._client);

  final Dio _client;

  /// The nearest reports first, 50 at most.
  Future<List<NearbyReport>> find({
    required LatLng around,
    required int radius,
    String? category,
  }) => callApi(() async {
    final response = await _client.get<Object?>(
      ApiPaths.nearbyReports,
      queryParameters: {
        'latitude': around.latitude,
        'longitude': around.longitude,
        'radius': radius,
        'category': ?category,
      },
    );
    return switch (response.data) {
      final List<Object?> items => items.map(NearbyReport.fromJson).toList(),
      _ => throw const FormatException('The reports are not a list.'),
    };
  });

  /// Says that the user has the same problem. Twice counts as once. Gives the
  /// new number of confirmations.
  ///
  /// A [ConflictFailure] means that the report changed: it is closed, joined to
  /// another one, or it belongs to the user.
  Future<int> confirm(String id) => callApi(
    () async => _count(await _client.post<Object?>(ApiPaths.confirmReport(id))),
  );

  /// Takes the confirmation back. Gives the new number of confirmations.
  Future<int> withdraw(String id) => callApi(
    () async =>
        _count(await _client.delete<Object?>(ApiPaths.confirmReport(id))),
  );

  static int _count(Response<Object?> response) => switch (response.data) {
    {'confirmation_count': final int count} => count,
    _ => throw const FormatException('The confirmations are missing.'),
  };
}

final nearbyRepositoryProvider = Provider<NearbyRepository>(
  (ref) => NearbyRepository(ref.watch(apiClientProvider)),
);
