import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/section_title.dart';
import 'package:salam/features/notifications/application/notifications.dart';
import 'package:salam/features/notifications/presentation/news_item.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The last news, for the first page. Takes no place without any.
class RecentNews extends ConsumerWidget {
  const RecentNews({
    required this.onOpenReport,
    required this.onOpenReports,
    super.key,
  });

  static const _count = 2;

  final ValueChanged<String> onOpenReport;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(notificationsProvider(false)).value?.items ?? [];
    if (news.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space12,
        children: [
          SectionTitle(AppLocalizations.of(context).homeNews),
          for (final one in news.take(_count))
            NewsItem(
              one,
              key: ValueKey(one.id),
              onOpenReport: onOpenReport,
              onOpenReports: onOpenReports,
            ),
        ],
      ),
    );
  }
}
