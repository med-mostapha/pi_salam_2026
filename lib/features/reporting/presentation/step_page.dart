import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// A page of the flow, below the bar that leaves it.
class StepScaffold extends StatelessWidget {
  const StepScaffold({
    required this.step,
    required this.onLeave,
    required this.body,
    super.key,
  });

  final ReportStep step;
  final VoidCallback onLeave;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isFirst = step == ReportStep.capture;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: isFirst
            ? null
            // The report screen decides where Back goes.
            : BackButton(onPressed: () => Navigator.maybePop(context)),
        // Between two buttons, the French title is a little too long.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(l10n.newReportTitle),
        ),
        actions: [
          IconButton(
            onPressed: onLeave,
            icon: const Icon(Icons.close),
            tooltip: l10n.actionLeave,
          ),
        ],
      ),
      body: SafeArea(child: body),
    );
  }
}

/// How far the user is, and what this step is about.
class StepHeader extends StatelessWidget {
  const StepHeader({
    required this.step,
    required this.title,
    required this.icon,
    super.key,
  });

  final ReportStep step;
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space12,
      children: [
        Row(
          spacing: AppSpacing.space4,
          children: [
            for (var number = 1; number <= ReportStep.count; number++)
              Expanded(
                child: SizedBox(
                  height: AppSpacing.space4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: number <= step.number
                          ? AppColors.asphalt
                          : AppColors.divider,
                      borderRadius: AppRadius.button,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Row(
          spacing: AppSpacing.space12,
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.lime,
                borderRadius: AppRadius.field,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space12),
                child: Icon(icon, color: AppColors.asphalt),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .stepOf(step.number, ReportStep.count),
                    style: styles.caption.copyWith(color: AppColors.gray),
                  ),
                  Semantics(
                    header: true,
                    child: Text(title, style: styles.title),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A step whose content scrolls. Its buttons follow the content, so that the
/// keyboard does not hide them.
class StepPage extends StatelessWidget {
  const StepPage({
    required this.step,
    required this.title,
    required this.icon,
    required this.onLeave,
    required this.children,
    super.key,
  });

  final ReportStep step;
  final String title;
  final IconData icon;
  final VoidCallback onLeave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => StepScaffold(
    step: step,
    onLeave: onLeave,
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space24,
        AppSpacing.space8,
        AppSpacing.space24,
        AppSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space24,
        children: [
          StepHeader(step: step, title: title, icon: icon),
          ...children,
        ],
      ),
    ),
  );
}
