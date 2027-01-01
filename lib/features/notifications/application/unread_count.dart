import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/notifications/data/notification_repository.dart';

/// How many pieces of news the user has not opened yet.
class UnreadCount extends Notifier<int> {
  @override
  int build() {
    if (ref.watch(citizenIdProvider) != null) {
      Future.microtask(() => ref.mounted ? refresh() : null);
    }
    return 0;
  }

  /// Asks the server again. Without an answer, the old number stays.
  Future<void> refresh() async {
    final user = ref.read(citizenIdProvider);
    if (user == null) return;
    try {
      final count = await ref
          .read(notificationRepositoryProvider)
          .countUnread();
      if (ref.mounted && ref.read(citizenIdProvider) == user) state = count;
    } on ApiFailure {
      // A badge is not worth a message.
    }
  }

  /// The user has read [count] more, or all of it.
  void markRead([int? count]) =>
      state = count == null || count > state ? 0 : state - count;
}

final unreadCountProvider = NotifierProvider<UnreadCount, int>(UnreadCount.new);
