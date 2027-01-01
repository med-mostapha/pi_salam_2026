import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/features/notifications/application/find_report.dart';
import 'package:salam/features/notifications/application/read_news.dart';
import 'package:salam/features/notifications/data/app_notification.dart';
import 'package:salam/features/notifications/presentation/notification_tile.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// One piece of news that opens its report.
class NewsItem extends ConsumerStatefulWidget {
  const NewsItem(
    this.news, {
    required this.onOpenReport,
    required this.onOpenReports,
    super.key,
  });

  final AppNotification news;

  /// Opens the report of the user with this id.
  final ValueChanged<String> onOpenReport;

  /// Opens all the reports, when this one was not found.
  final VoidCallback onOpenReports;

  @override
  ConsumerState<NewsItem> createState() => _NewsItemState();
}

class _NewsItemState extends ConsumerState<NewsItem> {
  var _isBusy = false;

  Future<void> _open() async {
    setState(() => _isBusy = true);
    final reading = ref.read(readNewsProvider.notifier).markRead(widget.news);
    try {
      final id = await findMyReport(ref, widget.news);
      if (!mounted) return;
      id == null ? widget.onOpenReports() : widget.onOpenReport(id);
    } on ApiFailure catch (failure) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).failure(failure))),
      );
    }
    setState(() => _isBusy = false);
    await reading;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      NotificationTile(widget.news, onTap: _isBusy ? null : _open),
      if (_isBusy)
        const PositionedDirectional(
          start: AppSpacing.space16,
          end: AppSpacing.space16,
          bottom: 0,
          child: LinearProgressIndicator(
            color: AppColors.asphalt,
            backgroundColor: AppColors.divider,
          ),
        ),
    ],
  );
}
