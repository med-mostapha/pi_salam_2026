import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/design/font_licenses.dart';
import 'package:salam/features/auth/data/session_store.dart';
import 'package:salam/l10n/language.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  runApp(
    SalamRoot(
      config: AppConfig.fromEnvironment(),
      savedLanguage: await LanguageStore().read(),
      savedSession: await readSavedSession(),
    ),
  );
}
