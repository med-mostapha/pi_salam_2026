import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';

/// One report in a list: its photo, its name, its state and a few [details].
class ReportTile extends StatelessWidget {
  const ReportTile({
    required this.photo,
    required this.title,
    required this.badge,
    required this.details,
    required this.onTap,
    super.key,
  });

  static const _photoSize = AppSpacing.space64 + AppSpacing.space16;

  /// Fills a small square.
  final Widget photo;
  final String title;
  final Widget badge;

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
                  SizedBox.square(dimension: _photoSize, child: photo),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.space8,
                      children: [
                        Text(title, style: styles.label),
                        badge,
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
