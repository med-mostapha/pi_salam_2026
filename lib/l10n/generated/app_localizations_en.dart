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

  @override
  String get statusSubmitted => 'Received';

  @override
  String get statusVerified => 'Verified';

  @override
  String get statusAssigned => 'Team assigned';

  @override
  String get statusInProgress => 'Work in progress';

  @override
  String get statusResolved => 'Work done, being checked';

  @override
  String get statusClosed => 'Resolved';

  @override
  String get statusRejected => 'Not accepted';

  @override
  String get statusUnknown => 'Unknown status';

  @override
  String stateOffline(String date) {
    return 'You are offline. This was saved on $date.';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get tabMap => 'Map';

  @override
  String get tabReports => 'Reports';

  @override
  String get tabProfile => 'Profile';

  @override
  String get actionReport => 'Report';

  @override
  String get reportsTitle => 'My reports';

  @override
  String get newReportTitle => 'New report';

  @override
  String get comingSoon => 'Coming soon.';
}
