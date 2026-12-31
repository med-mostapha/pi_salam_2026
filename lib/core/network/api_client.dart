import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/config/app_config.dart';

/// How long the app waits for the server.
abstract final class ApiTimeouts {
  static const connect = Duration(seconds: 10);
  static const send = Duration(seconds: 30);
  static const receive = Duration(seconds: 30);
}

/// The settings of this build.
final appConfigProvider = Provider<AppConfig>(
  (ref) => AppConfig.fromEnvironment(),
);

/// The only HTTP client of the app. Use it with the paths of `ApiPaths`.
final apiClientProvider = Provider<Dio>((ref) {
  final client = createApiClient(ref.watch(appConfigProvider));
  ref.onDispose(client.close);
  return client;
});

Dio createApiClient(AppConfig config) => Dio(
  BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: ApiTimeouts.connect,
    sendTimeout: ApiTimeouts.send,
    receiveTimeout: ApiTimeouts.receive,
    headers: {'Accept': 'application/json'},
  ),
);
