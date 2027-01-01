import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/widgets/confirm_sheet.dart';
import 'package:salam/design/widgets/report_photo.dart';
import 'package:salam/design/widgets/report_tile.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/drafts/application/sending_queue.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

enum _Choice { send, open, delete }

/// One report that is still on the phone. A tap asks what to do with it.
class DraftCard extends ConsumerWidget {
  const DraftCard(this.draft, {required this.onContinue, super.key});

  final SavedDraft draft;
  final ValueChanged<SavedDraft> onContinue;

  Future<void> _ask(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final flow = ref.read(reportFlowProvider.notifier);
    final queue = ref.read(sendingQueueProvider.notifier);
    final isQueued = draft.state == DraftState.queued;
    final choice = await showChoices<_Choice>(
      context,
      title: _title(context),
      text: l10n.draftText,
      buttons: (choose) => [
        if (isQueued)
          SalamButton.primary(
            label: l10n.actionSendNow,
            icon: Icons.send_outlined,
            onPressed: () => choose(_Choice.send),
          )
        else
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
    // The queue may have sent it meanwhile, or be sending it.
    if (!context.mounted ||
        ref.read(sendingQueueProvider).current == draft.id) {
      return;
    }
    switch (choice) {
      case _Choice.send:
        await queue.run();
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
    final isSending = ref.watch(
      sendingQueueProvider.select((queue) => queue.current == draft.id),
    );
    final description = draft.content.description.trim();

    return ReportTile(
      photo: ReportPhoto(draft.content.photos.firstOrNull ?? ''),
      title: _title(context),
      badge: switch (draft.state) {
        _ when isSending => LabelBadge(
          icon: Icons.upload_outlined,
          text: l10n.draftSending,
          background: AppColors.pending,
          foreground: AppColors.asphalt,
        ),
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
      onTap: isSending ? null : () => _ask(context, ref),
    );
  }
}
