import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';

/// A report on the map: a large icon for its category, and a small one for its
/// status.
class ReportPin extends StatelessWidget {
  const ReportPin(this.report, {required this.onTap, super.key});

  /// Large enough for a finger.
  static const size = AppSpacing.space48;

  final NearbyReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.asphalt),
            ),
            child: Center(
              child: Icon(
                categoryIcon(report.category.code),
                color: AppColors.asphalt,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.pending,
              shape: BoxShape.circle,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Icon(
                statusIcon(report.status),
                size: AppSpacing.space16,
                color: AppColors.asphalt,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
