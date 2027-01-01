import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/report_tile.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// One report of the user in a list.
class ReportCard extends StatelessWidget {
  const ReportCard(this.report, {required this.onTap, super.key});

  final MyReport report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
          text: formatDateTime(report.createdAt.toLocal(), language.name),
        ),
        if (report.isGrouped)
          (icon: Icons.link, text: AppLocalizations.of(context).reportGrouped),
      ],
      onTap: onTap,
    );
  }
}
