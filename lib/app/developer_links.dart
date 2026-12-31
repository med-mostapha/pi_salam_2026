import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Opens the two pages of debug builds.
class DeveloperLinks extends StatelessWidget {
  const DeveloperLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        for (final (icon, title, route) in [
          (Icons.widgets_outlined, l10n.galleryTitle, AppRoutes.gallery),
          (Icons.cloud_outlined, l10n.serverCheckTitle, AppRoutes.serverCheck),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(route),
          ),
      ],
    );
  }
}
