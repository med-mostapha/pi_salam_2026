import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Opens the news, and says how many are not read yet.
class NotificationsButton extends ConsumerWidget {
  const NotificationsButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final count = ref.watch(unreadCountProvider);

    return IconButton(
      onPressed: onPressed,
      tooltip: count == 0
          ? l10n.notificationsTitle
          : l10n.notificationsUnread(count),
      icon: ExcludeSemantics(
        child: Badge.count(
          count: count,
          isLabelVisible: count > 0,
          backgroundColor: AppColors.critical,
          textColor: AppColors.white,
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}
