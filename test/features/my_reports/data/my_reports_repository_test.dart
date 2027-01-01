import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';

import '../../../support/fixtures.dart';
import '../../../support/local_server.dart';

void main() {
  late List<String> received;
  late Future<void> Function(HttpRequest request) answer;
  late MyReportsRepository repository;

  setUp(() async {
    received = [];
    final server = await startLocalServer((request) {
      received.add('${request.method} ${request.uri}');
      return answer(request);
    });
    repository = MyReportsRepository(createApiClient(localConfig(server.port)));
  });

  test('reads the pages', () async {
    answer = (request) => request.answerJson(
      200,
      reportFixture('page_${request.uri.queryParameters['page']}'),
    );

    final first = await repository.readPage(isOpen: true, page: 1);
    final second = await repository.readPage(isOpen: true, page: 2);

    expect(received, [
      'GET /api/v1/reports/?is_open=true&page=1',
      'GET /api/v1/reports/?is_open=true&page=2',
    ]);
    expect(first.items, hasLength(3));
    expect(first.hasMore, isTrue);
    expect(second.items.first.id, isNot(first.items.first.id));
  });

  test('knows the last page', () async {
    answer = (request) =>
        request.answerJson(200, reportFixture('page_1')..['next'] = null);

    final page = await repository.readPage(isOpen: false, page: 1);

    expect(page.hasMore, isFalse);
    expect(received.single, contains('is_open=false'));
  });

  test('reads one report', () async {
    answer = (request) => request.answerJson(200, reportFixture('closed'));

    final detail = await repository.read('report-1');

    expect(received, ['GET /api/v1/reports/report-1/']);
    expect(detail.report.status, ReportStatus.closed);
  });

  test('a report of someone else is not found', () async {
    answer = (request) => request.answerJson(404, {'detail': 'Not found.'});

    await expectLater(
      repository.read('report-1'),
      throwsA(isA<NotFoundFailure>()),
    );
  });

  test('refuses an answer that is not a page', () async {
    answer = (request) => request.answerJson(200, <Object?>[]);

    await expectLater(
      repository.readPage(isOpen: true, page: 1),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test('finds my report that was joined to another one', () async {
    answer = (request) {
      final isLast = request.uri.queryParameters['page'] == '2';
      return request.answerJson(200, {
        'next': isLast ? null : 'http://server/?page=2',
        'results': [
          {'id': isLast ? 'mine' : 'x', 'duplicate_of': isLast ? 'main' : 'y'},
        ],
      });
    };

    expect(await repository.findJoinedTo('main'), 'mine');
    expect(received, [
      'GET /api/v1/reports/?is_duplicate=true&page_size=100&page=1',
      'GET /api/v1/reports/?is_duplicate=true&page_size=100&page=2',
    ]);
    expect(await repository.findJoinedTo('other'), isNull);
  });
}
