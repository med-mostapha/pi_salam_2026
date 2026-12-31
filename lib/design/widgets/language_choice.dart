import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';
import 'package:salam/l10n/language_name.dart';

/// The three languages, one per line, with their own names, so that people who
/// cannot read the current one find theirs.
class LanguageChoice extends ConsumerWidget {
  const LanguageChoice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = AppLanguage.of(context);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.languageLabel,
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: AppColors.divider),
        ),
        child: Column(
          children: [
            for (final language in AppLanguage.values)
              ListTile(
                title: Text(l10n.languageName(language)),
                selected: language == current,
                trailing: language == current ? const Icon(Icons.check) : null,
                onTap: () =>
                    ref.read(languageProvider.notifier).choose(language),
              ),
          ],
        ),
      ),
    );
  }
}

/// Opens the same choice in a sheet.
Future<void> chooseLanguage(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final language = await showOptions(
    context,
    title: l10n.languageLabel,
    options: {
      for (final language in AppLanguage.values)
        language: l10n.languageName(language),
    },
    selected: AppLanguage.of(context),
  );
  if (language != null && context.mounted) {
    await ref.read(languageProvider.notifier).choose(language);
  }
}
