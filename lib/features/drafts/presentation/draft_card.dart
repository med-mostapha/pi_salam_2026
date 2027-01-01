import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/widgets/confirm_sheet.dart';
import 'package:salam/design/widgets/report_photo.dart';
import 'package:salam/design/widgets/report_tile.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

enum _Choice { open, delete }

/// One report that is still on the phone. A tap asks what to do with it.
class DraftCard extends ConsumerWidget {
  const DraftCard(this.draft, {required this.onContinue, super.key});

  final SavedDraft draft;
  final ValueChanged<SavedDraft> onContinue;

  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final flow = ref.read(reportFlowProvider.notifier);
    final choice = await showChoices<_Choice>(
      context,
      title: _title(context),
      text: l10n.draftText,
      buttons: (choose) => [
        SalamButton.primary(
          label: l10n.actionContinue,
          icon: Icons.edit_outlined,
          onPressed: () => choose(_Choice.open),
        ),
        SalamButton.destructive(
          label: l10n.actionDeleteDraft,
          icon: Icons.delete_outline,
          onPressed: () => choose(_Choice.delete),
        ),
      ],
    );
    switch (choice) {
      case _Choice.open:
        onContinue(draft);
      case _Choice.delete:
        await flow.delete(draft);
      case null:
        break;
    }
  }

  String _title(BuildContext context) =>
      draft.content.category?.name(AppLanguage.of(context)) ??
      AppLocalizations.of(context).draftUntitled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final description = draft.content.description.trim();

    return ReportTile(
      photo: ReportPhoto(draft.content.photos.firstOrNull ?? ''),
      title: _title(context),
      badge: switch (draft.state) {
        DraftState.draft => LabelBadge(
          icon: Icons.edit_outlined,
          text: l10n.draftUnfinished,
          background: AppColors.pending,
          foreground: AppColors.asphalt,
        ),
        DraftState.queued => LabelBadge(
          icon: Icons.schedule_send_outlined,
          text: l10n.draftQueued,
          background: AppColors.pending,
          foreground: AppColors.asphalt,
        ),
        DraftState.attention => LabelBadge(
          icon: Icons.error_outline,
          text: l10n.draftAttention,
          background: AppColors.critical,
          foreground: AppColors.white,
        ),
      },
      details: [
        (
          icon: null,
          text: formatDateTime(draft.createdAt, AppLanguage.of(context).name),
        ),
        if (description.isNotEmpty)
          (icon: Icons.notes, text: description.split('\n').first),
      ],
      onTap: () => _ask(context, ref),
    );
  }
}
