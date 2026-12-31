import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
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
    this.showDeveloperPages = false,
    super.key,
  });

  const PlaceholderPage.home({required this.title, super.key})
    : icon = null,
      showDeveloperPages = false;

  final String title;

  /// The logo is shown when there is none.
  final IconData? icon;
  final bool showDeveloperPages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Column(
          children: [
            if (showDeveloperPages)
              for (final (icon, title, route) in [
                (Icons.widgets_outlined, l10n.galleryTitle, AppRoutes.gallery),
                (
                  Icons.cloud_outlined,
                  l10n.serverCheckTitle,
                  AppRoutes.serverCheck,
                ),
              ])
                ListTile(
                  leading: Icon(icon),
                  title: Text(title),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(route),
                ),
            Expanded(
              child: icon == null
                  ? const _Brand()
                  : MessageView(icon: icon!, message: l10n.comingSoon),
            ),
          ],
        ),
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
