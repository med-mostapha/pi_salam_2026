import 'package:material_ui/material_ui.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Listed by hand: the generated list still uses the built-in Material library,
/// which would leave the texts of Material in English.
const localizationsDelegates = <LocalizationsDelegate<Object?>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
