import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/config/app_config.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/features/connection/presentation/server_check_screen.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The application with everything it needs around it.
class SalamRoot extends StatelessWidget {
  const SalamRoot({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) => ProviderScope(
    retry: neverRetry,
    overrides: [appConfigProvider.overrideWithValue(config)],
    child: const SalamApp(),
  );
}

final _latinTheme = appTheme(isArabic: false);
final _arabicTheme = appTheme(isArabic: true);

class SalamApp extends StatelessWidget {
  const SalamApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    // Listed by hand: the generated list still uses the built-in library.
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    theme: _latinTheme,
    // The language is known only here, below the localizations.
    builder: (context, child) => Theme(
      data: Localizations.localeOf(context).languageCode == 'ar'
          ? _arabicTheme
          : _latinTheme,
      child: child!,
    ),
    home: const ServerCheckScreen(),
  );
}
