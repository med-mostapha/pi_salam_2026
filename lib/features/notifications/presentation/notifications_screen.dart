import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/paged_list_view.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/notifications/application/notifications.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/notifications/presentation/notification_tile.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The news about the reports of the user.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.notificationsTitle),
          bottom: TabBar(
            tabs: [
              for (final name in [l10n.notificationsAll, l10n.notificationsNew])
                Tab(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                ),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [_News(onlyUnread: false), _News(onlyUnread: true)],
          ),
        ),
      ),
    );
  }
}

class _News extends ConsumerWidget {
  const _News({required this.onlyUnread});

  final bool onlyUnread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = notificationsProvider(onlyUnread);

    return PagedListView(
      ref.watch(provider),
      name: 'news $onlyUnread',
      onRefresh: () async {
        final list = await ref.refresh(provider.future);
        await ref.read(unreadCountProvider.notifier).refresh();
        return list;
      },
      onMore: ref.read(provider.notifier).readMore,
      oldText: l10n.listMayBeOld,
      empty: MessageView(
        icon: onlyUnread
            ? Icons.mark_email_read_outlined
            : Icons.notifications_none_outlined,
        message: onlyUnread
            ? l10n.notificationsNoneNew
            : l10n.notificationsNone,
      ),
      itemBuilder: (news) => NotificationTile(news, onTap: null),
    );
  }
}
