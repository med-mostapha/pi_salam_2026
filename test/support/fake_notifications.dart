import 'dart:async';

import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';

/// The answer of the server about one piece of news, as in
/// `pi_srv/apps/notifications/serializers.py`.
Map<String, Object?> newsJson(
  String id, {
  String kind = 'report_verified',
  String report = 'report-1',
  bool isRead = false,
}) => {
  'id': id,
  'kind': kind,
  'message': 'Your report BLG-7K2M9QXA has been verified.',
  'report': report,
  'reference': 'BLG-7K2M9QXA',
  'read_at': isRead ? '2026-12-31T11:00:00Z' : null,
  'created_at': '2026-12-31T10:20:30.123456Z',
};

/// The news on the server. Everything answers at once, or fails as told.
class FakeNotifications implements NotificationRepository {
  final calls = <String>[];
  var news = <AppNotification>[];
  var pageSize = 20;
  Exception? failure;
  Completer<void>? pause;

  /// Set when the pages are copies.
  DateTime? savedAt;

  void add(Map<String, Object?> json) =>
      news.add(AppNotification.fromJson(json));

  Future<void> _answer(String call) async {
    calls.add(call);
    final failure = this.failure;
    await pause?.future;
    if (failure != null) throw failure;
  }

  @override
  Future<PageOf<AppNotification>> readPage({
    required bool onlyUnread,
    required int page,
  }) async {
    await _answer('${onlyUnread ? 'unread' : 'all'} $page');
    final all = [
      for (final one in news)
        if (!onlyUnread || !one.isRead) one,
    ];
    final start = (page - 1) * pageSize;
    if (page > 1 && start >= all.length) throw const NotFoundFailure();
    return (
      items: all.skip(start).take(pageSize).toList(),
      hasMore: all.length > start + pageSize,
      savedAt: savedAt,
    );
  }

  @override
  Future<int> countUnread() async {
    await _answer('count');
    return news.where((one) => !one.isRead).length;
  }

  @override
  Future<void> markRead(String id) async {
    await _answer('read $id');
    news = [for (final one in news) one.id == id ? one.asRead() : one];
  }

  @override
  Future<void> markAllRead() async {
    await _answer('read all');
    news = [for (final one in news) one.asRead()];
  }
}
