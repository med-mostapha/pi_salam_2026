import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/report_tile.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// One report nearby in a list.
class NearbyCard extends StatelessWidget {
  const NearbyCard(this.report, {required this.onTap, super.key});

  final NearbyReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = AppLanguage.of(context);

    return ReportTile(
      photo: ServerPhoto.small(
        report.cover,
        fallback: categoryIcon(report.category.code),
      ),
      title: report.category.name(language),
      badge: StatusBadge(report.status),
      details: [
        (
          icon: null,
          text: l10n.reportDistance(
            report.distance,
            formatDateTime(report.createdAt.toLocal(), language.name),
          ),
        ),
        if (report.isMine)
          (icon: Icons.person_outline, text: l10n.reportIsMine)
        else if (report.isConfirmedByMe)
          (icon: Icons.check, text: l10n.reportIsConfirmed)
        else if (report.confirmationCount > 0)
          (
            icon: Icons.group_outlined,
            text: l10n.reportConfirmations(report.confirmationCount),
          ),
      ],
      onTap: onTap,
    );
  }
}
