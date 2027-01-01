import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Asks before an action that cannot be undone. Gives true to go on.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String text,
  required String action,
  required IconData icon,
}) async =>
    await showChoices<bool>(
      context,
      title: title,
      text: text,
      buttons: (choose) => [
        SalamButton.destructive(
          label: action,
          icon: icon,
          onPressed: () => choose(true),
        ),
      ],
    ) ??
    false;

/// A question with its [buttons], and a last one to cancel, which gives null.
///
/// A sheet and not a dialog: with large text, a dialog is too narrow for the
/// long words of French.
Future<T?> showChoices<T extends Object>(
  BuildContext context, {
  required String title,
  required String text,
  required List<Widget> Function(ValueChanged<T> choose) buttons,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  // Covers the bottom bar too, so that no tab changes behind the sheet.
  useRootNavigator: true,
  useSafeArea: true,
  builder: (context) {
    final styles = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space16,
          0,
          AppSpacing.space16,
          AppSpacing.space24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.space12,
          children: [
            Semantics(header: true, child: Text(title, style: styles.title)),
            Text(text, style: styles.body),
            const SizedBox(height: AppSpacing.space4),
            ...buttons((choice) => Navigator.pop(context, choice)),
            SalamButton.secondary(
              label: AppLocalizations.of(context).actionCancel,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  },
);
