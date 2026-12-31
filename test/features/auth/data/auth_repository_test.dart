import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/l10n/language.dart';

import '../../../support/auth_data.dart';
import '../../../support/local_server.dart';

void main() {
  late List<Object?> received;
  late Future<void> Function(HttpRequest request) answer;
  late AuthRepository repository;

  setUp(() async {
    received = [];
    final server = await startLocalServer((request) async {
      final body = await utf8.decodeStream(request);
      received.add([
        '${request.method} ${request.uri}',
        body.isEmpty ? null : jsonDecode(body),
      ]);
      await answer(request);
    });
    repository = AuthRepository(createApiClient(localConfig(server.port)));
  });

  test('asks for a code in the language of the app', () async {
    answer = (request) => request.answerJson(202, {'detail': 'Sent.'});

    await repository.requestCode(
      phone: '+22222111222',
      language: AppLanguage.ar,
    );

    expect(received, [
      [
        'POST /api/v1/auth/code/request/',
        {'phone': '+22222111222', 'language': 'ar'},
      ],
    ]);
  });

  test('says how long to wait before the next code', () async {
    answer = (request) => request.answerJson(
      429,
      {'detail': 'Request was throttled.'},
      headers: {'retry-after': '42'},
    );

    await expectLater(
      repository.requestCode(phone: '+22222111222', language: AppLanguage.fr),
      throwsA(
        isA<TooManyRequestsFailure>().having(
          (failure) => failure.retryAfter,
          'retryAfter',
          const Duration(seconds: 42),
        ),
      ),
    );
    expect(received, hasLength(1), reason: 'Never repeated by itself.');
  });

  test('sends ١٢٣٤٥٦ as 123456 and gives the session', () async {
    answer = (request) => request.answerJson(200, sessionJson(isNewUser: true));

    final session = await repository.verifyCode(
      phone: '+22222111222',
      code: '١٢٣٤٥٦',
      language: AppLanguage.ar,
    );

    expect(received, [
      [
        'POST /api/v1/auth/code/verify/',
        {'phone': '+22222111222', 'code': '123456', 'language': 'ar'},
      ],
    ]);
    expect(session.isNewUser, isTrue);
    expect(session.tokens.refresh, 'refresh-1');
  });

  test('a wrong code is a refusal of the code', () async {
    answer = (request) => request.answerJson(400, {
      'code': ['This code is invalid or has expired.'],
    });

    await expectLater(
      repository.verifyCode(
        phone: '+22222111222',
        code: '000000',
        language: AppLanguage.fr,
      ),
      throwsA(
        isA<InvalidRequestFailure>().having(
          (failure) => failure.concerns('code'),
          'concerns code',
          isTrue,
        ),
      ),
    );
  });

  test('an answer without tokens is an error', () async {
    answer = (request) => request.answerJson(200, {'user': userJson()});

    await expectLater(
      repository.verifyCode(
        phone: '+22222111222',
        code: '123456',
        language: AppLanguage.fr,
      ),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test('reads the profile', () async {
    answer = (request) => request.answerJson(200, userJson(fullName: 'Mariem'));

    expect((await repository.readUser()).fullName, 'Mariem');
    expect(received, [
      ['GET /api/v1/me/', null],
    ]);
  });

  test('changes only the values that are given', () async {
    answer = (request) => request.answerJson(200, userJson());

    await repository.updateUser(language: AppLanguage.ar);
    await repository.updateUser(fullName: '');

    expect(received, [
      [
        'PATCH /api/v1/me/',
        {'language': 'ar'},
      ],
      [
        'PATCH /api/v1/me/',
        {'full_name': ''},
      ],
    ]);
  });
}
