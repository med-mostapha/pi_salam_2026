import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/paged_list_view.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/notifications/application/notifications.dart';
import 'package:salam/features/notifications/application/read_news.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/notifications/presentation/news_item.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The news about the reports of the user.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    required this.onOpenReport,
    required this.onOpenReports,
    super.key,
  });

  /// Opens the report of the user with this id.
  final ValueChanged<String> onOpenReport;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.notificationsTitle),
          actions: const [_ReadAllButton()],
          bottom: TabBar(
            tabs: [
              for (final name in [l10n.notificationsAll, l10n.notificationsNew])
                Tab(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                ),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              for (final onlyUnread in [false, true])
                _News(
                  onlyUnread: onlyUnread,
                  onOpenReport: onOpenReport,
                  onOpenReports: onOpenReports,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadAllButton extends ConsumerStatefulWidget {
  const _ReadAllButton();

  @override
  ConsumerState<_ReadAllButton> createState() => _ReadAllButtonState();
}

class _ReadAllButtonState extends ConsumerState<_ReadAllButton> {
  var _isBusy = false;

  Future<void> _readAll() async {
    setState(() => _isBusy = true);
    try {
      await ref.read(readNewsProvider.notifier).markAllRead();
    } on ApiFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).failure(failure)),
          ),
        );
      }
    }
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) => ref.watch(unreadCountProvider) == 0
      ? const SizedBox.shrink()
      : IconButton(
          onPressed: _isBusy ? null : _readAll,
          tooltip: AppLocalizations.of(context).actionReadAll,
          icon: const Icon(Icons.done_all),
        );
}

class _News extends ConsumerWidget {
  const _News({
    required this.onlyUnread,
    required this.onOpenReport,
    required this.onOpenReports,
  });

  final bool onlyUnread;
  final ValueChanged<String> onOpenReport;
  final VoidCallback onOpenReports;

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
      itemBuilder: (news) => NewsItem(
        news,
        onOpenReport: onOpenReport,
        onOpenReports: onOpenReports,
      ),
    );
  }
}
