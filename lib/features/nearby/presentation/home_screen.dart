import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The first page: report a problem, and see what is already reported.
class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onReport, super.key});

  /// Starts a new report.
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          children: [
            Text(l10n.tagline, style: Theme.of(context).textTheme.title),
            const SizedBox(height: AppSpacing.space16),
            SalamButton.primary(
              label: l10n.actionNewReport,
              icon: Icons.photo_camera_outlined,
              onPressed: onReport,
            ),
          ],
        ),
      ),
    );
  }
}
