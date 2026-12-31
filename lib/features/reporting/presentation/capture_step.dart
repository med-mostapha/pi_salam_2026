import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Step 1: one to five photos.
class CaptureStep extends ConsumerWidget {
  const CaptureStep({required this.onLeave, super.key});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final flow = ref.watch(reportFlowProvider);
    final controller = ref.read(reportFlowProvider.notifier);
    final photos = flow.draft.photos;
    final failure = flow.failure;

    return StepPage(
      step: ReportStep.capture,
      title: l10n.captureTitle,
      icon: Icons.photo_camera_outlined,
      onLeave: onLeave,
      children: [
        if (photos.isEmpty)
          Text(l10n.captureText(ReportDraft.maxPhotos))
        else ...[
          _PhotoGrid(photos: photos, isEnabled: !flow.isPreparing),
          Text(l10n.photoCount(photos.length, ReportDraft.maxPhotos)),
        ],
        if (failure != null) Notice.error(l10n.flowFailure(failure)),
        if (photos.isEmpty)
          SalamButton.primary(
            label: l10n.actionTakePhoto,
            icon: Icons.photo_camera_outlined,
            isLoading: flow.isPreparing,
            onPressed: controller.takePhoto,
          )
        else ...[
          SalamButton.primary(
            label: l10n.actionContinue,
            onPressed: flow.isPreparing ? null : controller.acceptPhotos,
          ),
          if (photos.length < ReportDraft.maxPhotos)
            SalamButton.secondary(
              label: l10n.actionAddPhoto,
              icon: Icons.add_a_photo_outlined,
              isLoading: flow.isPreparing,
              onPressed: controller.takePhoto,
            ),
        ],
      ],
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos, required this.isEnabled});

  final List<String> photos;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: AppSpacing.space12,
    crossAxisSpacing: AppSpacing.space12,
    children: [
      for (final (index, photo) in photos.indexed)
        _PhotoTile(
          key: ValueKey(photo),
          photo: photo,
          number: index + 1,
          count: photos.length,
          isEnabled: isEnabled,
        ),
    ],
  );
}

enum _PhotoAction { retake, remove }

class _PhotoTile extends ConsumerWidget {
  const _PhotoTile({
    required this.photo,
    required this.number,
    required this.count,
    required this.isEnabled,
    super.key,
  });

  final String photo;
  final int number;
  final int count;
  final bool isEnabled;

  Future<void> _change(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(reportFlowProvider.notifier);
    final action = await showOptions(
      context,
      title: l10n.photoNumber(number, count),
      options: {
        _PhotoAction.retake: l10n.actionRetakePhoto,
        _PhotoAction.remove: l10n.actionRemovePhoto,
      },
    );
    switch (action) {
      case _PhotoAction.retake:
        await controller.takePhoto(replaced: photo);
      case _PhotoAction.remove:
        await controller.removePhoto(photo);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    enabled: isEnabled,
    label: AppLocalizations.of(context).photoNumber(number, count),
    child: InkWell(
      borderRadius: AppRadius.card,
      onTap: isEnabled ? () => _change(context, ref) : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ReportPhoto(photo),
          const Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.space8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.space4),
                  child: Icon(Icons.more_horiz, color: AppColors.asphalt),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A photo of the draft, cut to fill its place.
class ReportPhoto extends StatelessWidget {
  const ReportPhoto(this.photo, {super.key});

  /// Enough pixels for half of the width of a phone.
  static const _pixels = 640;

  final String photo;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.card,
    child: ColoredBox(
      color: AppColors.disabledFill,
      child: Image.file(
        File(photo),
        fit: BoxFit.cover,
        cacheWidth: _pixels,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image_outlined, color: AppColors.gray),
      ),
    ),
  );
}
