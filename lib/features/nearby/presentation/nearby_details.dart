import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/core/utils/written_text.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Everything that the server says of a report nearby.
class NearbyDetails extends StatelessWidget {
  const NearbyDetails(this.report, {super.key});

  static const _coverShape = 16 / 9;

  final NearbyReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final language = AppLanguage.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space12,
      children: [
        if (report.cover case final cover?)
          AspectRatio(
            aspectRatio: _coverShape,
            child: ServerPhoto(cover, label: l10n.reportPhoto),
          ),
        Row(
          spacing: AppSpacing.space12,
          children: [
            Icon(categoryIcon(report.category.code)),
            Expanded(
              child: Text(report.category.name(language), style: styles.label),
            ),
          ],
        ),
        StatusBadge(report.status),
        Text(
          l10n.reportDistance(
            report.distance,
            formatDateTime(report.createdAt.toLocal(), language.name),
          ),
        ),
        Text(
          // The server hides the text until an operator has read it.
          report.description.isEmpty
              ? l10n.reportNotVerified
              : writtenText(report.description),
        ),
        if (report.isMine)
          Text(l10n.reportIsMine, style: styles.label)
        else if (report.isConfirmedByMe)
          Text(l10n.reportIsConfirmed, style: styles.label)
        else if (report.confirmationCount > 0)
          Text(l10n.reportConfirmations(report.confirmationCount)),
      ],
    );
  }
}
