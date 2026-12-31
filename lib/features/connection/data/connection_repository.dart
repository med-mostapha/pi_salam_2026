import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';

/// Asks the server whether it is ready.
class ConnectionRepository {
  const ConnectionRepository(this._client);

  final Dio _client;

  /// Completes when the server and its database answer.
  ///
  /// Throws an [ApiFailure] otherwise.
  Future<void> check() => callApi(() async {
    final response = await _client.get<Object?>(ApiPaths.health);
    if (response.data case {'status': 'ok'}) return;
    throw const FormatException('Another program answers at this address.');
  });
}

final connectionRepositoryProvider = Provider<ConnectionRepository>(
  (ref) => ConnectionRepository(ref.watch(apiClientProvider)),
);
