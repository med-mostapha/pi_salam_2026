import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart' show CancelToken, Dio;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/core/storage/tokens.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/data/report_repository.dart';

import '../../../support/local_server.dart';
import '../../../support/report_data.dart';

void main() {
  late HttpServer server;
  late List<String> bodies;
  late Future<void> Function(HttpRequest request) answer;
  late ReportDraft draft;

  setUp(() async {
    bodies = [];
    server = await startLocalServer((request) async {
      final bytes = await request.expand((part) => part).toList();
      final body = utf8.decode(bytes, allowMalformed: true);
      if (request.uri.path == '/api/v1/reports/') bodies.add(body);
      await answer(request);
    });

    final folder = Directory.systemTemp.createTempSync('salam_send');
    addTearDown(() => folder.deleteSync(recursive: true));
    final photos = [
      for (final name in ['first', 'second'])
        (File(
          '${folder.path}/$name.jpg',
        )..writeAsStringSync('photo $name')).path,
    ];
    draft = ReportDraft.empty().copyWith(
      photos: photos,
      category: Category.fromJson(categoryJson()),
      position: const ReportPosition(LatLng(18.0866, -0.0000001)),
      landmark: ' قرب السوق ',
      description: ' حفرة كبيرة\n',
      peopleInDanger: true,
    );
  });

  Future<SentReport> send({
    Dio? client,
    CancelToken? cancel,
    void Function(double)? onProgress,
  }) =>
      ReportRepository(client ?? createApiClient(localConfig(server.port)))
          .send(draft, cancel: cancel ?? CancelToken(), onProgress: onProgress);

  /// The value of a simple field in the body.
  String? field(String body, String name) => RegExp(
    'name="$name"\r\n(?:[^\r\n]+\r\n)*\r\n(.*?)\r\n--',
    dotAll: true,
  ).firstMatch(body)?[1];

  test('sends every field, and the photos under the same name', () async {
    answer = (request) => request.answerJson(201, sentJson());
    final progress = <double>[];

    final sent = await send(onProgress: progress.add);

    final body = bodies.single;
    expect(field(body, 'client_ref'), draft.clientRef);
    expect(field(body, 'category'), 'pothole');
    expect(field(body, 'description'), 'حفرة كبيرة');
    expect(field(body, 'latitude'), '18.086600');
    expect(field(body, 'longitude'), '-0.000000');
    expect(field(body, 'address'), 'قرب السوق');
    expect(field(body, 'people_in_danger'), 'true');
    expect(
      'name="photos"; filename="photo.jpg"'.allMatches(body),
      hasLength(2),
    );
    expect('image/jpeg'.allMatches(body), hasLength(2));
    expect(body.indexOf('photo first'), lessThan(body.indexOf('photo second')));

    expect(sent.reference, 'BLG-7K2M9QXA');
    expect(sent.status, ReportStatus.submitted);
    expect(sent.isNew, isTrue);
    expect(sent.isGrouped, isFalse);
    expect(progress.last, 1);
  });

  test('knows a report that was joined, or that had already arrived', () async {
    answer = (request) =>
        request.answerJson(200, sentJson(duplicateOf: 'report-1'));

    final sent = await send();

    expect(sent.isNew, isFalse);
    expect(sent.isGrouped, isTrue);
  });

  test('keeps the photos when the session is renewed on the way', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(localConfig(server.port)),
        savedTokensProvider.overrideWithValue(
          const Tokens(access: 'old', refresh: 'refresh-1'),
        ),
      ],
    );
    addTearDown(container.dispose);
    answer = (request) {
      if (request.uri.path.contains('refresh')) {
        return request.answerJson(200, {
          'access': 'new',
          'refresh': 'refresh-2',
        });
      }
      return request.headers.value('authorization') == 'Bearer new'
          ? request.answerJson(201, sentJson())
          : request.answerJson(401, {'code': 'token_not_valid'});
    };

    await send(client: container.read(apiClientProvider));

    expect(bodies, hasLength(2));
    expect(field(bodies.last, 'client_ref'), draft.clientRef);
    expect(bodies.last, contains('photo first'));
    expect(bodies.last, contains('photo second'));
  });

  test('says which photo was refused', () async {
    answer = (request) => request.answerJson(400, {
      'photos': {
        '1': ['This photo could not be read.'],
      },
    });

    await expectLater(
      send(),
      throwsA(
        isA<InvalidRequestFailure>().having(
          (failure) => failure.concerns('photos'),
          'concerns photos',
          isTrue,
        ),
      ),
    );
  });

  test('asks for the photo again when its file is gone', () async {
    File(draft.photos.last).deleteSync();
    await expectLater(
      send(),
      throwsA(
        isA<InvalidRequestFailure>().having(
          (failure) => failure.concerns('photos'),
          'photos',
          isTrue,
        ),
      ),
    );
    expect(bodies, isEmpty);
  });

  test('can be stopped', () async {
    final cancel = CancelToken();
    answer = (request) async => cancel.cancel();

    await expectLater(send(cancel: cancel), throwsA(isA<CancelledFailure>()));
  });
}
