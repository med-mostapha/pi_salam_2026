import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

extension LanguageName on AppLocalizations {
  /// The name of [language] in that language, so that everyone finds their own.
  String languageName(AppLanguage language) => switch (language) {
    AppLanguage.ar => languageArabic,
    AppLanguage.fr => languageFrench,
    AppLanguage.en => languageEnglish,
  };
}
