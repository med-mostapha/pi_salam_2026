import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/notifications/application/read_news.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';

/// All the news for the user, or only what was not opened yet.
class Notifications extends PagedNotifier<AppNotification> {
  Notifications({required this.onlyUnread});

  final bool onlyUnread;

  @override
  Future<Paged<AppNotification>> build() async {
    final user = ref.watch(citizenIdProvider);
    ref.listen(unreadCountProvider, (before, now) {
      // There is something new.
      if (now > (before ?? 0)) ref.invalidateSelf();
    });
    ref.listen(readNewsProvider, (_, read) {
      if (read != null) _markRead(read);
    });
    return user == null ? const Paged.empty() : readFirst();
  }

  /// Keeps the news in the list, also in the unread one: it must not move under
  /// the finger.
  void _markRead(NewsRead read) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData(
      list.withItems([
        for (final news in list.items)
          read.id == null || read.id == news.id ? news.asRead() : news,
      ]),
    );
  }

  @override
  Future<PageOf<AppNotification>> readPage(int page) => ref
      .read(notificationRepositoryProvider)
      .readPage(onlyUnread: onlyUnread, page: page);

  @override
  String idOf(AppNotification item) => item.id;
}

/// By whether only the unread news are wanted.
final notificationsProvider =
    AsyncNotifierProvider.family<Notifications, Paged<AppNotification>, bool>(
      (onlyUnread) => Notifications(onlyUnread: onlyUnread),
    );
