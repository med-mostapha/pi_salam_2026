import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/language_choice.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_logo.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The first page of someone who is signed out: the language, and what the app
/// is for.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space24,
                  vertical: AppSpacing.space48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SalamLogo(height: AppSpacing.space48 * 2),
                    const SizedBox(height: AppSpacing.space24),
                    Semantics(
                      header: true,
                      child: Text(l10n.tagline, style: text.title),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Text(l10n.welcomeText, style: text.body),
                    const SizedBox(height: AppSpacing.space32),
                    const LanguageChoice(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space24),
              child: SalamButton.primary(
                label: l10n.actionContinue,
                onPressed: onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
