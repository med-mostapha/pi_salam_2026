import 'package:material_ui/material_ui.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/status_badge.dart';

/// One report in a list: its photo, its name, its status and a few [details].
class ReportTile extends StatelessWidget {
  const ReportTile({
    required this.photo,
    required this.icon,
    required this.title,
    required this.status,
    required this.details,
    required this.onTap,
    super.key,
  });

  static const _photoSize = AppSpacing.space64 + AppSpacing.space16;
  static const _photoPixels = 320;

  final String? photo;

  /// In place of a missing photo.
  final IconData icon;
  final String title;
  final ReportStatus status;

  /// Small gray lines, each with an icon when it needs one.
  final List<({IconData? icon, String text})> details;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;
    final small = styles.caption.copyWith(color: AppColors.gray);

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
                      photo,
                      pixels: _photoPixels,
                      fallback: icon,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space8,
                      children: [
                        Text(title, style: styles.label),
                        StatusBadge(status),
                        for (final (:icon, :text) in details)
                          if (icon == null)
                            Text(text, style: small)
                          else
                            Row(
                              spacing: AppSpacing.space4,
                              children: [
                                Icon(
                                  icon,
                                  size: AppSpacing.space16,
                                  color: AppColors.gray,
                                ),
                                Expanded(child: Text(text, style: small)),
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
