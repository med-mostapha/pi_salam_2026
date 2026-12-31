import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Stands in for a page that a later phase builds.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, required this.icon, super.key});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: MessageView(icon: icon, message: l10n.comingSoon),
      ),
    );
  }
}
