import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/confirm_sheet.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

enum LeaveChoice { keep, delete }

/// Asks what to do with a report that is not finished. Null to stay.
Future<LeaveChoice?> askBeforeLeaving(BuildContext context) {
  final l10n = AppLocalizations.of(context);

  return showChoices(
    context,
    title: l10n.leaveTitle,
    text: l10n.leaveText,
    buttons: (choose) => [
      SalamButton.primary(
        label: l10n.actionSaveDraft,
        icon: Icons.save_outlined,
        onPressed: () => choose(LeaveChoice.keep),
      ),
      SalamButton.destructive(
        label: l10n.actionDeleteDraft,
        icon: Icons.delete_outline,
        onPressed: () => choose(LeaveChoice.delete),
      ),
    ],
  );
}
