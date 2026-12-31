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

/// Turns off the automatic retry of Riverpod, which repeats a failed provider up
/// to 10 times. The server counts every request, so the app offers a Retry
/// button instead. Pass this to every `ProviderScope`.
Duration? neverRetry(int retryCount, Object error) => null;

Dio createApiClient(AppConfig config) => Dio(
  BaseOptions(
    baseUrl: config.apiBaseUrl,
    connectTimeout: ApiTimeouts.connect,
    sendTimeout: ApiTimeouts.send,
    receiveTimeout: ApiTimeouts.receive,
    headers: {'Accept': 'application/json'},
  ),
);
