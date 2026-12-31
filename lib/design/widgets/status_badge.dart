import 'package:material_ui/material_ui.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Shows the status of a report with a color, an icon and a word.
class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The server says "closed" once the work is checked. Only then is the
    // report resolved for the citizen.
    final (background, foreground, icon, text) = switch (status) {
      ReportStatus.submitted => (
        AppColors.pending,
        AppColors.asphalt,
        Icons.inbox_outlined,
        l10n.statusSubmitted,
      ),
      ReportStatus.verified => (
        AppColors.pending,
        AppColors.asphalt,
        Icons.verified_outlined,
        l10n.statusVerified,
      ),
      ReportStatus.assigned => (
        AppColors.pending,
        AppColors.asphalt,
        Icons.groups_outlined,
        l10n.statusAssigned,
      ),
      ReportStatus.inProgress => (
        AppColors.pending,
        AppColors.asphalt,
        Icons.construction_outlined,
        l10n.statusInProgress,
      ),
      ReportStatus.resolved => (
        AppColors.pending,
        AppColors.asphalt,
        Icons.fact_check_outlined,
        l10n.statusResolved,
      ),
      ReportStatus.closed => (
        AppColors.resolved,
        AppColors.white,
        Icons.check_circle_outline,
        l10n.statusClosed,
      ),
      ReportStatus.rejected => (
        AppColors.gray,
        AppColors.white,
        Icons.block_outlined,
        l10n.statusRejected,
      ),
      ReportStatus.unknown => (
        AppColors.gray,
        AppColors.white,
        Icons.help_outline,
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
            Icon(icon, size: AppSpacing.space16, color: foreground),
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
