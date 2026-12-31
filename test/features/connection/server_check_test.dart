import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/connection/application/server_check.dart';

import '../../support/local_server.dart';

void main() {
  late int requests;

  setUp(() => requests = 0);

  Future<ProviderContainer> containerFor(
    Future<void> Function(HttpRequest request) answer,
  ) async {
    final server = await startLocalServer((request) {
      requests++;
      return answer(request);
    });
    final container = ProviderContainer.test(
      retry: neverRetry,
      overrides: [
        appConfigProvider.overrideWithValue(localConfig(server.port)),
      ],
    );
    // Keeps the provider alive, as a screen does.
    container.listen(serverCheckProvider, (_, _) {});
    return container;
  }

  test('the server is ready', () async {
    final container = await containerFor(
      (request) => request.answerJson(200, {'status': 'ok'}),
    );

    await expectLater(container.read(serverCheckProvider.future), completes);
  });

  test('the server answers, but its database does not', () async {
    final container = await containerFor(
      (request) => request.answerJson(503, {'status': 'unavailable'}),
    );

    await expectLater(
      container.read(serverCheckProvider.future),
      throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'status', 503)),
    );
  });

  test('another program answers at this address', () async {
    final container = await containerFor(
      (request) => request.answerHtml(200, '<h1>It works!</h1>'),
    );

    await expectLater(
      container.read(serverCheckProvider.future),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test('a failed check is repeated only when asked', () async {
    final container = await containerFor(
      (request) => requests == 1
          ? request.answerJson(503, {'status': 'unavailable'})
          : request.answerJson(200, {'status': 'ok'}),
    );
    await expectLater(
      container.read(serverCheckProvider.future),
      throwsA(isA<ServerFailure>()),
    );

    // Riverpod would repeat it after 200 ms.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(requests, 1);

    container.invalidate(serverCheckProvider);
    await expectLater(container.read(serverCheckProvider.future), completes);
    expect(requests, 2);
  });
}
