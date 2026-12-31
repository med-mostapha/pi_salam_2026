import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/localizations_delegates.dart';

/// Shows [component] with the theme and the texts of the app.
///
/// The [overrides] also reach the sheets that it opens.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget component, {
  String language = 'en',
  List<Override>? overrides,
}) {
  final app = MaterialApp(
    locale: Locale(language),
    localizationsDelegates: localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: appTheme(isArabic: language == 'ar'),
    home: Scaffold(body: component),
  );
  return tester.pumpWidget(
    overrides == null
        ? app
        : ProviderScope(retry: neverRetry, overrides: overrides, child: app),
  );
}
