import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/core/utils/written_text.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// One piece of news. What was not opened yet is bold and has a dot.
class NotificationTile extends StatelessWidget {
  const NotificationTile(this.news, {required this.onTap, super.key});

  final AppNotification news;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.cream,
          borderRadius: AppRadius.card,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.space12,
                children: [
                  Badge(
                    isLabelVisible: !news.isRead,
                    backgroundColor: AppColors.critical,
                    child: Icon(switch (news.kind) {
                      NotificationKind.verified => Icons.verified_outlined,
                      NotificationKind.rejected => Icons.block,
                      NotificationKind.assigned => Icons.groups,
                      NotificationKind.started => Icons.construction,
                      NotificationKind.resolved => Icons.check_circle_outline,
                      NotificationKind.other => Icons.info_outline,
                    }),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space4,
                      children: [
                        Text(
                          writtenText(news.message),
                          semanticsLabel: news.isRead
                              ? null
                              : '${l10n.notificationUnread}. ${news.message}',
                          style: news.isRead ? styles.body : styles.label,
                        ),
                        Text(
                          formatDateTime(
                            news.createdAt.toLocal(),
                            AppLanguage.of(context).name,
                          ),
                          style: styles.caption.copyWith(color: AppColors.gray),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
