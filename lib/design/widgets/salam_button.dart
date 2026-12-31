import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_sizes.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The button of the design system. It takes the whole width.
///
/// It is disabled while [onPressed] is null. While [isLoading], it keeps its
/// color and ignores presses.
class SalamButton extends StatelessWidget {
  /// The main action. One per screen.
  const SalamButton.primary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  }) : _background = AppColors.lime,
       _border = null;

  const SalamButton.secondary({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  }) : _background = AppColors.cream,
       // Cream alone cannot be seen on a white page.
       _border = const BorderSide(color: AppColors.gray);

  /// An action that deletes something. Ask for a confirmation before doing it.
  const SalamButton.destructive({
    required this.label,
    required this.onPressed,
    required IconData this.icon,
    this.isLoading = false,
    super.key,
  }) : _background = AppColors.destructiveFill,
       _border = null;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final Color _background;
  final BorderSide? _border;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null && !isLoading;

    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: isLoading ? null : onPressed,
        // The theme gives the shape, and the colors of a disabled button.
        style: ButtonStyle(
          backgroundColor: isDisabled
              ? null
              : WidgetStatePropertyAll(_background),
          side: isDisabled || _border == null
              ? null
              : WidgetStateProperty.resolveWith(
                  (states) =>
                      states.contains(WidgetState.focused) ? null : _border,
                ),
        ),
        icon: isLoading
            ? SizedBox.square(
                dimension: AppSpacing.space24,
                child: CircularProgressIndicator(
                  strokeWidth: AppSizes.focusBorder,
                  semanticsLabel: AppLocalizations.of(context).stateLoading,
                ),
              )
            : icon == null
            ? null
            : Icon(icon),
        label: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
