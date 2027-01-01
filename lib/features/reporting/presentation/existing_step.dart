import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/presentation/nearby_details.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Step 3: the same problem may already be reported.
class ExistingStep extends ConsumerWidget {
  const ExistingStep({required this.onLeave, required this.onSave, super.key});

  final VoidCallback onLeave;

  /// Leaves the flow and keeps the draft, when the server cannot be reached.
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(reportFlowProvider);
    final controller = ref.read(reportFlowProvider.notifier);
    final found = flow.found;
    final failure = flow.failure;

    return StepPage(
      step: ReportStep.existing,
      title: found == null && failure == null
          ? l10n.existingSearching
          : l10n.existingTitle,
      icon: Icons.travel_explore_outlined,
      onLeave: onLeave,
      children: [
        if (found == null && failure == null)
          const LoadingCards()
        else if (found == null) ...[
          ErrorView(error: failure!, onRetry: controller.findExisting),
          Notice.info(l10n.existingOffline),
          SalamButton.secondary(
            label: l10n.actionSaveDraft,
            icon: Icons.save_outlined,
            onPressed: onSave,
          ),
        ] else ...[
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
            NearbyDetails(report),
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
