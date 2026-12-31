import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_logo.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Stands in for a page that a later phase builds.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required this.title,
    required IconData this.icon,
    super.key,
  });

  const PlaceholderPage.home({required this.title, super.key}) : icon = null;

  final String title;

  /// The logo is shown when there is none.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: icon == null
            ? const _Brand()
            : MessageView(icon: icon!, message: l10n.comingSoon),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.space24),
      child: Column(
        spacing: AppSpacing.space32,
        children: [
          const SalamLogo(height: AppSpacing.space64 * 2),
          Text(
            AppLocalizations.of(context).tagline,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.title,
          ),
        ],
      ),
    ),
  );
}
