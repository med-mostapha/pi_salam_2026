import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The ribbon mark of Salam.
///
/// Asphalt on white, cream and lime. [AppColors.lime] on asphalt.
class SalamLogo extends StatelessWidget {
  const SalamLogo({
    required this.height,
    this.color = AppColors.asphalt,
    super.key,
  });

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/logo_mark.png',
    height: height,
    color: color,
    semanticLabel: AppLocalizations.of(context).appTitle,
  );
}
