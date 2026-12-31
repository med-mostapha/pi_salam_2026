// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Salam';

  @override
  String get actionRetry => 'Try again';

  @override
  String get serverCheckTitle => 'Server connection';

  @override
  String get serverCheckLoading => 'Checking the server…';

  @override
  String get serverCheckConnected => 'Connected';

  @override
  String get errorNetwork =>
      'The server cannot be reached. Check your internet connection, then try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to answer. Try again in a moment.';

  @override
  String get errorServer => 'The server has a problem. Try again later.';

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';

  @override
  String get stateLoading => 'Loading…';
}
