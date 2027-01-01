import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';

/// What the user has just read: one piece of news, or all of it without an [id].
class NewsRead {
  const NewsRead([this.id]);

  final String? id;
}

/// Marks the news as read. The lists listen to it.
class ReadNews extends Notifier<NewsRead?> {
  @override
  NewsRead? build() => null;

  /// The user opens [news]. It counts as read at once. If the server does not
  /// hear of it, the next refresh shows it as unread again.
  Future<void> markRead(AppNotification news) async {
    if (news.isRead) return;
    state = NewsRead(news.id);
    ref.read(unreadCountProvider.notifier).markRead(1);
    try {
      await ref.read(notificationRepositoryProvider).markRead(news.id);
    } on ApiFailure {
      // Opening the report matters more.
    }
  }

  /// Throws an [ApiFailure].
  Future<void> markAllRead() async {
    await ref.read(notificationRepositoryProvider).markAllRead();
    if (!ref.mounted) return;
    state = const NewsRead();
    ref.read(unreadCountProvider.notifier).markRead();
  }
}

final readNewsProvider = NotifierProvider<ReadNews, NewsRead?>(ReadNews.new);
