import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// One report in the list.
class ReportCard extends StatelessWidget {
  const ReportCard(this.report, {required this.onTap, super.key});

  static const _photoSize = AppSpacing.space64 + AppSpacing.space16;
  static const _photoPixels = 320;

  final MyReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final language = AppLanguage.of(context);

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
              padding: const EdgeInsets.all(AppSpacing.space12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.space12,
                children: [
                  SizedBox.square(
                    dimension: _photoSize,
                    child: ServerPhoto(
                      report.cover,
                      pixels: _photoPixels,
                      fallback: categoryIcon(report.category.code),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space8,
                      children: [
                        Text(
                          report.category.name(language),
                          style: styles.label,
                        ),
                        StatusBadge(report.status),
                        Text(
                          formatDateTime(
                            report.createdAt.toLocal(),
                            language.name,
                          ),
                          style: styles.caption.copyWith(color: AppColors.gray),
                        ),
                        if (report.isGrouped)
                          Row(
                            spacing: AppSpacing.space4,
                            children: [
                              const Icon(
                                Icons.link,
                                size: AppSpacing.space16,
                                color: AppColors.gray,
                              ),
                              Expanded(
                                child: Text(
                                  l10n.reportGrouped,
                                  style: styles.caption.copyWith(
                                    color: AppColors.gray,
                                  ),
                                ),
                              ),
                            ],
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
