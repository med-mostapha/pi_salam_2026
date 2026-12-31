import 'package:material_ui/material_ui.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/config/app_config.dart';

void main() {
  runApp(SalamRoot(config: AppConfig.fromEnvironment()));
}
