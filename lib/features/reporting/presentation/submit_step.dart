import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/countdown.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/design/widgets/salam_map.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Step 4: a last look, the description, and the sending.
class SubmitStep extends ConsumerStatefulWidget {
  const SubmitStep({required this.onLeave, super.key});

  final VoidCallback onLeave;

  @override
  ConsumerState<SubmitStep> createState() => _SubmitStepState();
}

class _SubmitStepState extends ConsumerState<SubmitStep> {
  static const _descriptionLines = 4;

  late final ReportDraft _saved = ref.read(reportFlowProvider).draft;
  late final _description = TextEditingController(text: _saved.description);
  late final _landmark = TextEditingController(text: _saved.landmark);

  /// Set by the first try to send without a description.
  var _asksDescription = false;

  @override
  void dispose() {
    _description.dispose();
    _landmark.dispose();
    super.dispose();
  }

  void _send() {
    if (_description.text.trim().isEmpty) {
      setState(() => _asksDescription = true);
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(reportFlowProvider.notifier).send();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(reportFlowProvider);
    final controller = ref.read(reportFlowProvider.notifier);
    final draft = flow.draft;
    final failure = flow.failure;

    return StepPage(
      step: ReportStep.submit,
      title: l10n.submitTitle,
      icon: Icons.send_outlined,
      onLeave: widget.onLeave,
      children: [
        _Summary(draft),
        SalamTextField(
          label: l10n.fieldDescription,
          hint: l10n.fieldDescriptionHint,
          controller: _description,
          maxLines: _descriptionLines,
          keyboardType: TextInputType.multiline,
          formatters: [
            LengthLimitingTextInputFormatter(ReportDraft.maxDescription),
          ],
          readOnly: flow.isSending,
          error: _asksDescription && draft.description.trim().isEmpty
              ? l10n.errorRequired
              : null,
          onChanged: (text) => controller.changeDetails(description: text),
        ),
        SalamTextField(
          label: l10n.fieldLandmark,
          hint: l10n.fieldLandmarkHint,
          controller: _landmark,
          formatters: [
            LengthLimitingTextInputFormatter(ReportDraft.maxLandmark),
          ],
          readOnly: flow.isSending,
          onChanged: (text) => controller.changeDetails(landmark: text),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.fieldDanger),
          subtitle: Text(l10n.fieldDangerHint),
          value: draft.peopleInDanger,
          onChanged: flow.isSending
              ? null
              : (isOn) => controller.changeDetails(peopleInDanger: isOn),
        ),
        Notice.info(l10n.submitVisibility),
        if (failure != null)
          Notice.error(switch (failure) {
            NetworkFailure() || TimeoutFailure() || ServerFailure() =>
              '${l10n.flowFailure(failure)} ${l10n.sendAgainIsSafe}',
            _ => l10n.flowFailure(failure),
          }),
        if (flow.progress case final progress?) ...[
          _Progress(progress),
          SalamButton.secondary(
            label: l10n.actionStop,
            onPressed: controller.stopSending,
          ),
        ] else
          Countdown(
            until: flow.waitUntil,
            builder: (context, left) => Column(
              spacing: AppSpacing.space24,
              children: [
                if (left != null)
                  Notice.error(
                    l10n.waitBeforeTry(left),
                    spokenMessage: l10n.errorTooManyRequests,
                  ),
                SalamButton.primary(
                  label: l10n.actionSendReport,
                  icon: Icons.send_outlined,
                  onPressed: left == null ? _send : null,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Summary extends StatefulWidget {
  const _Summary(this.draft);

  final ReportDraft draft;

  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> {
  static const _mapShape = 2.0;

  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ReportDraft(:photos, :category, :position) = widget.draft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space16,
      children: [
        if (category != null)
          Row(
            spacing: AppSpacing.space12,
            children: [
              Icon(categoryIcon(category.code)),
              Expanded(
                child: Text(
                  category.name(AppLanguage.of(context)),
                  style: Theme.of(context).textTheme.label,
                ),
              ),
            ],
          ),
        Wrap(
          spacing: AppSpacing.space8,
          runSpacing: AppSpacing.space8,
          children: [
            for (final (index, photo) in photos.indexed)
              Semantics(
                image: true,
                label: l10n.photoNumber(index + 1, photos.length),
                child: SizedBox.square(
                  dimension: AppSpacing.space64,
                  child: ReportPhoto(photo),
                ),
              ),
          ],
        ),
        if (position != null)
          Semantics(
            image: true,
            label: l10n.submitMap,
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: AppRadius.card,
              child: AspectRatio(
                aspectRatio: _mapShape,
                child: Stack(
                  children: [
                    SalamMap(
                      controller: _map,
                      center: position.point,
                      zoom: SalamMap.closeZoom,
                      canMove: false,
                    ),
                    const CenterPin(),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress(this.part);

  final double part;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Once everything is sent, the server still checks the photos.
    final isSent = part >= 1;

    return Semantics(
      container: true,
      liveRegion: true,
      // Not each percent, or a screen reader never stops talking.
      label: isSent ? l10n.sendingCheck : l10n.sending,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space12,
        children: [
          LinearProgressIndicator(
            value: isSent ? null : part,
            minHeight: AppSpacing.space8,
            backgroundColor: AppColors.divider,
            color: AppColors.asphalt,
            borderRadius: AppRadius.button,
            trackGap: 0,
            stopIndicatorRadius: 0,
          ),
          Text(
            isSent ? l10n.sendingCheck : l10n.sendingPart((part * 100).floor()),
          ),
        ],
      ),
    );
  }
}
