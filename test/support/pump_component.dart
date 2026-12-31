import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/localizations_delegates.dart';

/// Shows [component] with the theme and the texts of the app.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget component, {
  String language = 'en',
}) => tester.pumpWidget(
  MaterialApp(
    locale: Locale(language),
    localizationsDelegates: localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: appTheme(isArabic: language == 'ar'),
    home: Scaffold(body: component),
  ),
);
