import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/design/tokens/app_spacing.dart';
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
      body: Column(
        children: [
          if (showDeveloperPages)
            ListTile(
              leading: const Icon(Icons.cloud_outlined),
              title: Text(l10n.serverCheckTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.serverCheck),
            ),
          Expanded(
            child: icon == null
                ? const Center(child: SalamLogo(height: AppSpacing.space64 * 2))
                : MessageView(icon: icon!, message: l10n.comingSoon),
          ),
        ],
      ),
    );
  }
}
