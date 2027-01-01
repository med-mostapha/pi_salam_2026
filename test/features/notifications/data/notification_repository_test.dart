import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';

import '../../../support/fake_notifications.dart';
import '../../../support/local_server.dart';

void main() {
  late List<String> received;
  late Future<void> Function(HttpRequest request) answer;
  late NotificationRepository repository;

  setUp(() async {
    received = [];
    final server = await startLocalServer((request) {
      received.add('${request.method} ${request.uri}');
      return answer(request);
    });
    repository = NotificationRepository(
      createApiClient(localConfig(server.port)),
    );
  });

  test('reads a page of all the news, or of the unread ones', () async {
    answer = (request) => request.answerJson(200, {
      'count': 2,
      'next': 'http://server/?page=2',
      'previous': null,
      'results': [newsJson('1'), newsJson('2', isRead: true)],
    });

    final page = await repository.readPage(onlyUnread: false, page: 1);
    await repository.readPage(onlyUnread: true, page: 2);

    expect(received, [
      'GET /api/v1/notifications/?page=1',
      'GET /api/v1/notifications/?page=2&unread=true',
    ]);
    expect(page.hasMore, isTrue);
    expect([for (final one in page.items) one.isRead], [false, true]);
    expect(page.items.first.kind, NotificationKind.verified);
    expect(page.items.first.reportId, 'report-1');
  });

  test('counts, and marks as read', () async {
    answer = (request) => request.uri.path.endsWith('read-all/')
        ? request.answerJson(204, null)
        : request.answerJson(
            200,
            request.method == 'GET' ? {'unread': 3} : newsJson('1'),
          );

    expect(await repository.countUnread(), 3);
    await repository.markRead('1');
    await repository.markAllRead();

    expect(received, [
      'GET /api/v1/notifications/unread-count/',
      'POST /api/v1/notifications/1/read/',
      'POST /api/v1/notifications/read-all/',
    ]);
  });

  test('an unknown kind is still shown', () {
    final one = AppNotification.fromJson(newsJson('1', kind: 'from_2030'));
    expect(one.kind, NotificationKind.other);
    expect(one.message, isNotEmpty);
  });

  test('refuses an answer without its fields', () async {
    answer = (request) => request.answerJson(200, {
      'next': null,
      'results': [newsJson('1')..remove('report')],
    });
    await expectLater(
      repository.readPage(onlyUnread: false, page: 1),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
