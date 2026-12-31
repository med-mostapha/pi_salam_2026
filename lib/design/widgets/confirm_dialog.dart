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
}) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final styles = Theme.of(context).textTheme;

      return Dialog(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space12,
            children: [
              Semantics(header: true, child: Text(title, style: styles.title)),
              Text(text, style: styles.body),
              const SizedBox(height: AppSpacing.space4),
              SalamButton.destructive(
                label: action,
                icon: icon,
                onPressed: () => Navigator.pop(context, true),
              ),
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
  return isConfirmed ?? false;
}
