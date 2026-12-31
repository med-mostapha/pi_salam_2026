import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/design/font_licenses.dart';

void main() {
  registerFontLicenses();
  runApp(SalamRoot(config: AppConfig.fromEnvironment()));
}
