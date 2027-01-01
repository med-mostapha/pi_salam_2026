import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The end of the flow: what happened, and what comes next.
class EndPage extends StatelessWidget {
  const EndPage({
    required this.title,
    required this.children,
    required this.onDone,
    this.other,
    this.icon,
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// Null while something is still going on.
  final VoidCallback? onDone;

  /// A second action, below the main one.
  final SalamButton? other;

  /// Instead of the sign of success.
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space16,
            children: [
              Icon(
                icon ?? Icons.check_circle_outline,
                size: AppSpacing.space64,
                color: icon == null ? AppColors.resolved : AppColors.asphalt,
              ),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.title,
                ),
              ),
              ...children,
              const SizedBox(height: AppSpacing.space8),
              SalamButton.primary(
                label: AppLocalizations.of(context).actionDone,
                onPressed: onDone,
              ),
              ?other,
            ],
          ),
        ),
      ),
    ),
  );
}
