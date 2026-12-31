import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/reporting/data/report_repository.dart';
import 'package:salam/features/reporting/presentation/end_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// After the report was received by the server.
class ReceiptPage extends StatelessWidget {
  const ReceiptPage(
    this.report, {
    required this.onDone,
    required this.onOpen,
    super.key,
  });

  final SentReport report;
  final VoidCallback onDone;

  /// Shows the report as the server has it.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;

    return EndPage(
      title: l10n.receiptTitle,
      onDone: onDone,
      other: SalamButton.secondary(
        label: l10n.actionFollowReport,
        onPressed: onOpen,
      ),
      children: [
        DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.cream,
            borderRadius: AppRadius.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space16),
            child: Column(
              spacing: AppSpacing.space8,
              children: [
                Text(
                  l10n.receiptReference,
                  style: styles.body.copyWith(color: AppColors.gray),
                ),
                SelectableText(
                  report.reference,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: styles.title,
                ),
                StatusBadge(report.status),
              ],
            ),
          ),
        ),
        Text(
          report.isGrouped ? l10n.receiptGrouped : l10n.receiptText,
          textAlign: TextAlign.center,
        ),
        if (!report.isNew)
          Text(l10n.receiptAlready, textAlign: TextAlign.center),
      ],
    );
  }
}
