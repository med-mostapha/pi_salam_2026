import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/notifications/data/app_notification.dart';

/// The news for the user. Every method throws an [ApiFailure] when it fails.
class NotificationRepository {
  const NotificationRepository(this._client);

  final Dio _client;

  /// The newest first. The first [page] is 1. A page after the last one is a [NotFoundFailure].
  Future<PageOf<AppNotification>> readPage({
    required bool onlyUnread,
    required int page,
  }) => callApi(() async {
    final response = await _client.get<Object?>(
      ApiPaths.notifications,
      queryParameters: {'page': page, if (onlyUnread) 'unread': true},
    );
    return switch (response.data) {
      {'next': final String? next, 'results': final List<Object?> results} => (
        items: results.map(AppNotification.fromJson).toList(),
        hasMore: next != null,
      ),
      _ => throw const FormatException('The answer is not a page.'),
    };
  });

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
  (ref) => NotificationRepository(ref.watch(apiClientProvider)),
);
