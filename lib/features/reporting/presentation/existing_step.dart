import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Step 3: the same problem may already be reported.
class ExistingStep extends ConsumerWidget {
  const ExistingStep({required this.onLeave, super.key});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(reportFlowProvider);
    final controller = ref.read(reportFlowProvider.notifier);
    final found = flow.found;
    final failure = flow.failure;

    return StepPage(
      step: ReportStep.existing,
      title: found == null ? l10n.existingSearching : l10n.existingTitle,
      icon: Icons.travel_explore_outlined,
      onLeave: onLeave,
      children: [
        if (found == null)
          failure == null
              ? const LoadingCards()
              : ErrorView(error: failure, onRetry: controller.findExisting)
        else ...[
          Text(l10n.existingText),
          if (failure != null) Notice.error(l10n.flowFailure(failure)),
          for (final report in found)
            _ReportCard(
              report,
              isBusy: flow.busyReport == report.id,
              onConfirm: () => controller.confirm(report),
            ),
          SalamButton.secondary(
            label: l10n.actionDifferent,
            onPressed: flow.busyReport == null ? controller.skipExisting : null,
          ),
        ],
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard(
    this.report, {
    required this.isBusy,
    required this.onConfirm,
  });

  final NearbyReport report;
  final bool isBusy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final language = AppLanguage.of(context);

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: AppRadius.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.space12,
          children: [
            if (report.cover case final cover?) _Cover(cover),
            Row(
              spacing: AppSpacing.space12,
              children: [
                Icon(categoryIcon(report.category.code)),
                Expanded(
                  child: Text(
                    report.category.name(language),
                    style: styles.label,
                  ),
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
                  : report.description,
            ),
            if (report.isMine)
              Text(l10n.reportIsMine, style: styles.label)
            else if (report.isConfirmedByMe)
              Text(l10n.reportIsConfirmed, style: styles.label)
            else if (report.confirmationCount > 0)
              Text(l10n.reportConfirmations(report.confirmationCount)),
            SalamButton.primary(
              label: l10n.actionSameProblem,
              isLoading: isBusy,
              onPressed: onConfirm,
            ),
          ],
        ),
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover(this.address);

  static const _shape = 16 / 9;

  /// Enough pixels for the width of a phone.
  static const _pixels = 1080;

  final String address;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.field,
    child: AspectRatio(
      aspectRatio: _shape,
      child: ColoredBox(
        color: AppColors.disabledFill,
        child: Image.network(
          address,
          fit: BoxFit.cover,
          cacheWidth: _pixels,
          semanticLabel: AppLocalizations.of(context).reportPhoto,
          errorBuilder: (_, _, _) =>
              const Icon(Icons.broken_image_outlined, color: AppColors.gray),
        ),
      ),
    ),
  );
}
