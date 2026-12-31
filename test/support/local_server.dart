import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/config/app_config.dart';

/// Starts a real HTTP server on a free local port, closed after the test.
Future<HttpServer> startLocalServer(
  Future<void> Function(HttpRequest request) answer,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen(answer);
  return server;
}

/// Settings that point to a server on this computer.
AppConfig localConfig(int port) => AppConfig.parse(
  apiBaseUrl: 'http://127.0.0.1:$port',
  mapTileUrl: 'https://tiles.invalid/{z}/{x}/{y}.png',
  isRelease: false,
);

extension AnswerRequest on HttpRequest {
  Future<void> answerJson(
    int status,
    Object? body, {
    Map<String, String> headers = const {},
  }) => _answer(status, jsonEncode(body), ContentType.json, headers);

  Future<void> answerHtml(int status, String body) =>
      _answer(status, body, ContentType.html, const {});

  Future<void> _answer(
    int status,
    String body,
    ContentType type,
    Map<String, String> headers,
  ) async {
    response
      ..statusCode = status
      ..headers.contentType = type;
    headers.forEach(response.headers.set);
    response.write(body);
    await response.close();
  }
}
