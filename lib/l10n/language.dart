import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The languages of the app. The server uses the same names.
enum AppLanguage {
  ar,
  fr,
  en;

  /// The language on the screen, chosen in the app or taken from the phone.
  static AppLanguage of(BuildContext context) =>
      values.byName(Localizations.localeOf(context).languageCode);

  Locale get locale => Locale(name);
}

/// Keeps the chosen language on the phone.
class LanguageStore {
  static const _key = 'language';

  final _preferences = SharedPreferencesAsync();

  /// The saved choice, or null when there is none.
  Future<AppLanguage?> read() async {
    try {
      return AppLanguage.values.asNameMap()[await _preferences.getString(_key)];
    } on Exception {
      // The app must still open when the phone cannot read its settings.
      return null;
    }
  }

  Future<void> write(AppLanguage language) =>
      _preferences.setString(_key, language.name);
}

final languageStoreProvider = Provider<LanguageStore>((ref) => LanguageStore());

/// The choice of the last start. Read before the first frame, so that the app
/// never opens in the wrong language.
final savedLanguageProvider = Provider<AppLanguage?>((ref) => null);

/// The language chosen in the app, or null to follow the phone.
final languageProvider = NotifierProvider<LanguageController, AppLanguage?>(
  LanguageController.new,
);

class LanguageController extends Notifier<AppLanguage?> {
  @override
  AppLanguage? build() => ref.watch(savedLanguageProvider);

  Future<void> choose(AppLanguage language) {
    state = language;
    return ref.read(languageStoreProvider).write(language);
  }
}
