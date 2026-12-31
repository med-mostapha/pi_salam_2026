import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/core/storage/tokens.dart';

import '../../support/local_server.dart';

/// Works like the server: one access token is valid, and each refresh token
/// works once.
class _Server {
  var access = 'a2';
  var refresh = 'r1';
  var number = 1;
  final refreshes = <String>[];
  final requests = <String>[];

  /// Replaces the answer to a refresh.
  Future<void> Function(HttpRequest request)? onRefresh;

  /// Holds the refresh back until it completes.
  Completer<void>? pause;

  Future<void> answer(HttpRequest request) async {
    final body = await utf8.decodeStream(request);
    if (request.uri.path == ApiPaths.refreshSession) {
      final sent = (jsonDecode(body) as Map<String, Object?>)['refresh'];
      refreshes.add('$sent');
      await pause?.future;
      if (onRefresh != null) return onRefresh!(request);
      if (sent != refresh) {
        return request.answerJson(401, {'code': 'token_not_valid'});
      }
      number++;
      access = 'a$number';
      refresh = 'r$number';
      return request.answerJson(200, {'access': access, 'refresh': refresh});
    }

    final token = request.headers.value('authorization');
    requests.add('${request.uri.path} $token $body');
    return token == 'Bearer $access'
        ? request.answerJson(200, {'ok': true})
        : request.answerJson(401, {'code': 'token_not_valid'});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _Server server;
  late TokenStore store;
  late Dio client;
  late int expirations;

  setUp(() async {
    HttpOverrides.global = null;
    FlutterSecureStorage.setMockInitialValues({});
    server = _Server();
    final http = await startLocalServer(server.answer);
    final container = ProviderContainer.test(
      overrides: [
        appConfigProvider.overrideWithValue(localConfig(http.port)),
        savedTokensProvider.overrideWithValue(
          const Tokens(access: 'a1', refresh: 'r1'),
        ),
      ],
    );
    store = container.read(tokenStoreProvider);
    client = container.read(apiClientProvider);
    expirations = 0;
    final subscription = store.expirations.listen((_) => expirations++);
    addTearDown(subscription.cancel);
  });

  Future<Object?> get(String path) =>
      callApi(() async => (await client.get<Object?>(path)).data);

  test('an expired token is replaced and the request repeated', () async {
    expect(await get(ApiPaths.me), {'ok': true});

    expect(server.refreshes, ['r1']);
    expect(server.requests, [
      '${ApiPaths.me} Bearer a1 ',
      '${ApiPaths.me} Bearer a2 ',
    ]);
    expect((await TokenStore.readSaved())!.refresh, 'r2');
  });

  test('requests that fail together wait for one refresh', () async {
    final answers = await Future.wait([
      for (var i = 0; i < 5; i++) get(ApiPaths.me),
    ]);

    expect(answers, everyElement({'ok': true}));
    expect(server.refreshes, ['r1']);
  });

  test('a request that fails after the refresh uses the new tokens', () async {
    await get(ApiPaths.me);
    final late = RequestOptions(
      path: ApiPaths.reports,
      baseUrl: client.options.baseUrl,
      headers: {'Authorization': 'Bearer a1'},
    );
    final interceptor = client.interceptors.last;
    final handler = ErrorInterceptorHandler();
    late.extra['session'] = store.session;
    interceptor.onError(
      DioException(
        requestOptions: late,
        response: Response(requestOptions: late, statusCode: 401),
      ),
      handler,
    );

    // The result is an internal type of dio, so the server is the witness.
    // ignore: invalid_use_of_protected_member
    await handler.future;
    expect(server.requests.last, '${ApiPaths.reports} Bearer a2 ');
    expect(server.refreshes, ['r1']);
  });

  test('a network error keeps the session', () async {
    server.onRefresh = (request) async {
      final socket = await request.response.detachSocket(writeHeaders: false);
      socket.destroy();
    };

    await expectLater(get(ApiPaths.me), throwsA(isA<NetworkFailure>()));
    expect(store.current!.refresh, 'r1');
    expect(expirations, 0);

    server.onRefresh = null;
    expect(await get(ApiPaths.me), {'ok': true});
  });

  test('a server problem keeps the session', () async {
    server.onRefresh = (request) => request.answerJson(503, null);
    await expectLater(get(ApiPaths.me), throwsA(isA<ServerFailure>()));

    server.onRefresh = (request) => request.answerHtml(200, '<html>Wi-Fi');
    await expectLater(get(ApiPaths.me), throwsA(isA<UnexpectedFailure>()));

    expect(store.current!.refresh, 'r1');
    expect(expirations, 0);
  });

  test('a refused refresh ends the session, once', () async {
    server.refresh = 'other';
    final requests = [for (var i = 0; i < 3; i++) get(ApiPaths.me)];

    for (final request in requests) {
      await expectLater(request, throwsA(isA<UnauthorizedFailure>()));
    }
    expect(server.refreshes, ['r1']);
    expect(expirations, 1);
    expect(store.current, isNull);
    expect(await TokenStore.readSaved(), isNull);
  });

  test('a request is repeated only once', () async {
    server.onRefresh = (request) =>
        request.answerJson(200, {'access': 'bad', 'refresh': 'r2'});

    await expectLater(get(ApiPaths.me), throwsA(isA<UnauthorizedFailure>()));
    expect(server.refreshes, hasLength(1));
    expect(server.requests, hasLength(2));
  });

  test('sign-out with an expired token revokes the new one', () async {
    await client.post<void>(ApiPaths.signOut);

    expect(
      server.requests.last,
      '${ApiPaths.signOut} Bearer a2 {"refresh":"r2"}',
    );
  });

  test('new tokens that arrive after a sign-out are forgotten', () async {
    server.pause = Completer();
    final request = expectLater(
      get(ApiPaths.me),
      throwsA(isA<UnauthorizedFailure>()),
    );
    while (server.refreshes.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await store.clear();
    server.pause!.complete();
    await request;

    expect(store.current, isNull);
    expect(await TokenStore.readSaved(), isNull);
    expect(server.requests, hasLength(1));
  });

  test('a form is sent again with its content', () async {
    final form = FormData.fromMap({'description': 'Deep hole'});
    await client.post<void>(ApiPaths.reports, data: form);

    expect(server.requests, hasLength(2));
    expect(server.requests.last, contains('Deep hole'));
  });
}
