import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';

import '../../support/local_server.dart';

/// Sends a real request and returns the failure that a screen would receive.
Future<ApiFailure> failureOf(Dio client, {CancelToken? cancelToken}) async {
  try {
    await callApi(
      () => client.get<Object?>('/health/', cancelToken: cancelToken),
    );
  } on ApiFailure catch (failure) {
    return failure;
  }
  fail('The request did not fail.');
}

Future<ApiFailure> failureFor(
  Future<void> Function(HttpRequest request) answer,
) async {
  final server = await startLocalServer(answer);
  return failureOf(createApiClient(localConfig(server.port)));
}

void main() {
  group('400', () {
    test('keeps the refused fields', () async {
      final failure = await failureFor(
        (request) => request.answerJson(400, {
          'phone': ['Enter a valid phone number.'],
        }),
      );

      expect(
        failure,
        isA<InvalidRequestFailure>()
            .having((f) => f.concerns('phone'), 'phone', isTrue)
            .having((f) => f.concerns('code'), 'code', isFalse),
      );
    });

    test('finds the refused photo', () async {
      final failure = await failureFor(
        (request) => request.answerJson(400, {
          'photos': {
            '1': ['Use a JPEG, PNG or WebP photo.'],
          },
        }),
      );

      expect(
        failure,
        isA<InvalidRequestFailure>()
            .having((f) => f.concerns('photos'), 'photos', isTrue)
            .having((f) => f.fields, 'fields', {
              'photos.1': ['Use a JPEG, PNG or WebP photo.'],
            }),
      );
    });

    test('accepts an HTML page', () async {
      final failure = await failureFor(
        (request) => request.answerHtml(400, '<h1>Bad Request</h1>'),
      );

      expect(
        failure,
        isA<InvalidRequestFailure>().having((f) => f.fields, 'fields', isEmpty),
      );
    });
  });

  test('401 keeps the code of the refused token', () async {
    final failure = await failureFor(
      (request) => request.answerJson(401, {
        'detail': 'Given token not valid for any token type',
        'code': 'token_not_valid',
      }),
    );

    expect(
      failure,
      isA<UnauthorizedFailure>().having(
        (f) => f.code,
        'code',
        'token_not_valid',
      ),
    );
  });

  test('403, 404 and 409 have their own type', () async {
    Future<ApiFailure> failure(int status) =>
        failureFor((request) => request.answerJson(status, {'detail': 'text'}));

    expect(await failure(403), isA<ForbiddenFailure>());
    expect(await failure(404), isA<NotFoundFailure>());
    expect(await failure(409), isA<ConflictFailure>());
  });

  group('429', () {
    Future<Duration?> waitFor(Map<String, String> headers) async {
      final failure = await failureFor(
        (request) =>
            request.answerJson(429, {'detail': 'text'}, headers: headers),
      );
      return (failure as TooManyRequestsFailure).retryAfter;
    }

    test('gives the waiting time', () async {
      expect(await waitFor({'Retry-After': '42'}), const Duration(seconds: 42));
    });

    test('accepts a missing or unreadable waiting time', () async {
      expect(await waitFor({}), isNull);
      expect(await waitFor({'Retry-After': 'soon'}), isNull);
    });
  });

  group('5xx', () {
    test('accepts JSON', () async {
      final failure = await failureFor(
        (request) => request.answerJson(503, {'status': 'unavailable'}),
      );

      expect(
        failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 503),
      );
    });

    test('accepts an HTML page', () async {
      final failure = await failureFor(
        (request) => request.answerHtml(500, '<h1>Server Error (500)</h1>'),
      );

      expect(
        failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 500),
      );
    });
  });

  group('an answer the app does not understand', () {
    test('another status', () async {
      final failure = await failureFor(
        (request) => request.answerHtml(418, 'teapot'),
      );

      expect(
        failure,
        isA<UnexpectedFailure>().having((f) => f.statusCode, 'status', 418),
      );
    });

    test('broken JSON', () async {
      final failure = await failureFor((request) async {
        request.response.headers.contentType = ContentType.json;
        request.response.write('{"status": ');
        await request.response.close();
      });

      expect(failure, isA<UnexpectedFailure>());
    });

    test('a FormatException while reading the answer', () {
      expect(
        callApi<void>(() async => throw const FormatException('no status')),
        throwsA(isA<UnexpectedFailure>()),
      );
    });
  });

  group('no answer', () {
    test('nothing listens at this address', () async {
      final server = await startLocalServer((_) async {});
      final client = createApiClient(localConfig(server.port));
      await server.close(force: true);

      expect(await failureOf(client), isA<NetworkFailure>());
    });

    test('the connection is cut before the answer', () async {
      final failure = await failureFor((request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.destroy();
      });

      expect(failure, isA<NetworkFailure>());
    });

    test('the connection is cut in the middle of the answer', () async {
      final failure = await failureFor((request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\n'
          'Content-Type: application/json\r\n'
          'Content-Length: 500\r\n\r\n'
          '{"status": ',
        );
        await socket.flush();
        socket.destroy();
      });

      expect(failure, isA<NetworkFailure>());
    });

    test('the server does not speak HTTPS', () async {
      final server = await startLocalServer((_) async {});
      final client = createApiClient(
        AppConfig.parse(
          apiBaseUrl: 'https://127.0.0.1:${server.port}',
          isRelease: true,
        ),
      );

      expect(await failureOf(client), isA<NetworkFailure>());
    });
  });

  test('a slow server gives a timeout', () async {
    final server = await startLocalServer((_) async {});
    final client = createApiClient(localConfig(server.port));
    client.options.receiveTimeout = const Duration(milliseconds: 100);

    expect(await failureOf(client), isA<TimeoutFailure>());
  });

  test('a request stopped by the app is not an error of the server', () async {
    final server = await startLocalServer((_) async {});
    final client = createApiClient(localConfig(server.port));
    final cancelToken = CancelToken();
    unawaited(
      Future<void>.delayed(
        const Duration(milliseconds: 50),
        cancelToken.cancel,
      ),
    );

    expect(
      await failureOf(client, cancelToken: cancelToken),
      isA<CancelledFailure>(),
    );
  });

  test('logs show names, never values', () {
    const failure = InvalidRequestFailure({
      'phone': ['"+22222000100" is not valid.'],
    });

    expect('$failure', 'InvalidRequestFailure(phone)');
  });
}
