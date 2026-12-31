// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Salam';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get serverCheckTitle => 'Connexion au serveur';

  @override
  String get serverCheckLoading => 'Vérification du serveur…';

  @override
  String get serverCheckConnected => 'Connecté';

  @override
  String get errorNetwork =>
      'Impossible de joindre le serveur. Vérifiez votre connexion internet, puis réessayez.';

  @override
  String get errorTimeout =>
      'Le serveur met trop de temps à répondre. Réessayez dans un instant.';

  @override
  String get errorServer =>
      'Le serveur rencontre un problème. Réessayez plus tard.';

  @override
  String get errorUnexpected => 'Une erreur s\'est produite. Réessayez.';

  @override
  String get stateLoading => 'Chargement…';
}
