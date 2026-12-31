import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_paths.dart';

import '../../support/local_server.dart';

void main() {
  test('requests go to the configured server and ask for JSON', () async {
    final received = <String>[];
    final server = await startLocalServer((request) async {
      received.add(
        '${request.method} ${request.uri} ${request.headers.value('accept')}',
      );
      await request.answerJson(200, {'status': 'ok'});
    });
    final container = ProviderContainer.test(
      overrides: [
        appConfigProvider.overrideWithValue(localConfig(server.port)),
      ],
    );

    final response = await container
        .read(apiClientProvider)
        .get<Object?>(ApiPaths.health);

    expect(received, ['GET /health/ application/json']);
    expect(response.data, {'status': 'ok'});
  });

  test('every wait has a limit', () {
    final options = createApiClient(localConfig(8000)).options;

    expect(options.connectTimeout, const Duration(seconds: 10));
    expect(options.sendTimeout, const Duration(seconds: 30));
    expect(options.receiveTimeout, const Duration(seconds: 30));
  });
}
