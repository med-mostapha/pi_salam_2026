import 'package:material_ui/material_ui.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The icon of a status, on its badge and on the map.
IconData statusIcon(ReportStatus status) => switch (status) {
  ReportStatus.submitted => Icons.inbox_outlined,
  ReportStatus.verified => Icons.verified_outlined,
  ReportStatus.assigned => Icons.groups_outlined,
  ReportStatus.inProgress => Icons.construction_outlined,
  ReportStatus.resolved => Icons.fact_check_outlined,
  ReportStatus.closed => Icons.check_circle_outline,
  ReportStatus.rejected => Icons.block_outlined,
  ReportStatus.unknown => Icons.help_outline,
};

/// Shows the status of a report with a color, an icon and a word.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The server says "closed" once the work is checked. Only then is the
    // report resolved for the citizen.
    final (background, foreground, text) = switch (status) {
      ReportStatus.submitted => (
        AppColors.pending,
        AppColors.asphalt,
        l10n.statusSubmitted,
      ),
      ReportStatus.verified => (
        AppColors.pending,
        AppColors.asphalt,
        l10n.statusVerified,
      ),
      ReportStatus.assigned => (
        AppColors.pending,
        AppColors.asphalt,
        l10n.statusAssigned,
      ),
      ReportStatus.inProgress => (
        AppColors.pending,
        AppColors.asphalt,
        l10n.statusInProgress,
      ),
      ReportStatus.resolved => (
        AppColors.pending,
        AppColors.asphalt,
        l10n.statusResolved,
      ),
      ReportStatus.closed => (
        AppColors.resolved,
        AppColors.white,
        l10n.statusClosed,
      ),
      ReportStatus.rejected => (
        AppColors.gray,
        AppColors.white,
        l10n.statusRejected,
      ),
      ReportStatus.unknown => (
        AppColors.gray,
        AppColors.white,
        l10n.statusUnknown,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.button,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space8,
          children: [
            Icon(
              statusIcon(status),
              size: AppSpacing.space16,
              color: foreground,
            ),
            Flexible(
              child: Text(
                text,
                style: Theme.of(context).textTheme.caption
                    .copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
