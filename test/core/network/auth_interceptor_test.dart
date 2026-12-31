import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/core/storage/tokens.dart';

import '../../support/local_server.dart';

void main() {
  late List<(String path, String? authorization, String body)> received;

  Future<Dio> createClient({Tokens? tokens}) async {
    received = [];
    final server = await startLocalServer((request) async {
      final body = await utf8.decodeStream(request);
      received.add((
        request.uri.path,
        request.headers.value('authorization'),
        body,
      ));
      await request.answerJson(200, null);
    });
    return ProviderContainer.test(
      overrides: [
        appConfigProvider.overrideWithValue(localConfig(server.port)),
        savedTokensProvider.overrideWithValue(tokens),
      ],
    ).read(apiClientProvider);
  }

  const tokens = Tokens(access: 'a1', refresh: 'r1');

  test('a request that needs a session carries the access token', () async {
    final client = await createClient(tokens: tokens);
    await client.get<void>(ApiPaths.me);

    expect(received, [(ApiPaths.me, 'Bearer a1', '')]);
  });

  test('a public request never carries it', () async {
    final client = await createClient(tokens: tokens);
    for (final path in ApiPaths.public) {
      await client.post<void>(path);
    }

    expect(received, [for (final path in ApiPaths.public) (path, null, '')]);
  });

  test('nothing is added when nobody is signed in', () async {
    final client = await createClient();
    await client.get<void>(ApiPaths.categories);

    expect(received, [(ApiPaths.categories, null, '')]);
  });

  test('sign-out sends the refresh token of this moment', () async {
    final client = await createClient(tokens: tokens);
    await client.post<void>(ApiPaths.signOut);

    expect(received, [(ApiPaths.signOut, 'Bearer a1', '{"refresh":"r1"}')]);
  });
}
