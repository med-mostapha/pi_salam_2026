import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/core/storage/copies.dart';
import 'package:salam/features/auth/application/my_copies.dart';
import 'package:salam/features/notifications/data/app_notification.dart';

/// The news for the user. Every method throws an [ApiFailure] when it fails.
class NotificationRepository {
  NotificationRepository(this._client, {Copies? copies})
    : _copies = copies ?? Copies.none();

  final Dio _client;
  final Copies _copies;

  /// The newest first. The first [page] is 1. A page after the last
  /// one is a [NotFoundFailure]. Without the server, the first page can be a
  /// copy.
  Future<PageOf<AppNotification>> readPage({
    required bool onlyUnread,
    required int page,
  }) {
    Future<Object?> ask() async {
      final response = await _client.get<Object?>(
        ApiPaths.notifications,
        queryParameters: {'page': page, if (onlyUnread) 'unread': true},
      );
      return response.data;
    }

    PageOf<AppNotification> parse(
      Object? json,
      DateTime? savedAt,
    ) => switch (json) {
      {'next': final String? next, 'results': final List<Object?> results} => (
        items: results.map(AppNotification.fromJson).toList(),
        // The next page needs the server.
        hasMore: next != null && savedAt == null,
        savedAt: savedAt,
      ),
      _ => throw const FormatException('The answer is not a page.'),
    };

    return page == 1
        ? _copies.read(
            'notifications ${onlyUnread ? 'unread' : 'all'}',
            ask,
            parse,
          )
        : callApi(() async => parse(await ask(), null));
  }

  Future<int> countUnread() => callApi(() async {
    final response = await _client.get<Object?>(
      ApiPaths.unreadNotificationCount,
    );
    return switch (response.data) {
      {'unread': final int count} => count,
      _ => throw const FormatException('The count is missing.'),
    };
  });

  Future<void> markRead(String id) =>
      callApi(() => _client.post<Object?>(ApiPaths.readNotification(id)));

  Future<void> markAllRead() =>
      callApi(() => _client.post<Object?>(ApiPaths.readAllNotifications));
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(
    ref.watch(apiClientProvider),
    copies: ref.watch(myCopiesProvider),
  ),
);
