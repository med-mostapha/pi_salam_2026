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

  @override
  String get tagline => 'Safer roads. Together.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageEnglish => 'English';

  @override
  String get actionSendReport => 'Send report';

  @override
  String get actionSaveDraft => 'Save draft';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionDeleteDraft => 'Delete draft';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldCategoryHint => 'Choose a category';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldDescriptionHint => 'Describe the problem';

  @override
  String get errorRequired => 'This field is required.';

  @override
  String get galleryTitle => 'Components';

  @override
  String get galleryTextSize => 'Text size';

  @override
  String get galleryLogo => 'Logo';

  @override
  String get galleryText => 'Text';

  @override
  String get galleryButtons => 'Buttons';

  @override
  String get galleryFields => 'Fields';

  @override
  String get galleryStatuses => 'Statuses';

  @override
  String get galleryStates => 'Page states';

  @override
  String get welcomeText =>
      'Report a danger on the road with a photo, then follow what is done about it.';

  @override
  String get phoneTitle => 'Your phone number';

  @override
  String get phoneText => 'We will send you a code by SMS.';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get actionSendCode => 'Send the code';

  @override
  String get errorPhone => 'Enter the 8 digits of a Mauritanian number.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Try again later.';

  @override
  String waitBeforeCode(String time) {
    return 'Wait $time before you ask for a code.';
  }

  @override
  String get codeTitle => 'Enter the code';

  @override
  String codeText(String phone) {
    return 'It was sent by SMS to $phone.';
  }

  @override
  String get fieldCode => '6-digit code';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get errorCode => 'This code is wrong or no longer valid.';

  @override
  String get errorCodeLength => 'Enter the 6 digits of the code.';

  @override
  String waitBeforeTry(String time) {
    return 'Wait $time before you try again.';
  }

  @override
  String get actionNewCode => 'Send a new code';

  @override
  String newCodeIn(String time) {
    return 'New code in $time';
  }

  @override
  String get newCodeSent =>
      'We sent you a new code. The old one no longer works.';

  @override
  String get errorCodeBlocked => 'Too many wrong codes. Ask for a new one.';

  @override
  String get sessionExpired => 'Your session has expired. Sign in again.';

  @override
  String get nameTitle => 'Your name';

  @override
  String get nameText =>
      'Optional. The people who check your reports can see it.';

  @override
  String get fieldName => 'Full name';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSkip => 'Not now';

  @override
  String get unsupportedTitle => 'Account not supported';

  @override
  String unsupportedText(String phone) {
    return 'This app is only for citizens. The number $phone has a staff account.';
  }

  @override
  String get actionOtherNumber => 'Use another number';

  @override
  String get profileNoName => 'Add your name';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutText =>
      'To sign in again, you will need a new code by SMS.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String stepOf(int number, int count) {
    return 'Step $number of $count';
  }

  @override
  String get actionLeave => 'Close';

  @override
  String get captureTitle => 'Photo of the problem';

  @override
  String captureText(int max) {
    return 'Take a clear photo, from a safe place. You can add up to $max.';
  }

  @override
  String photoCount(int count, int max) {
    return 'Photos: $count of $max';
  }

  @override
  String photoNumber(int number, int count) {
    return 'Photo $number of $count';
  }

  @override
  String get actionTakePhoto => 'Take a photo';

  @override
  String get actionAddPhoto => 'Add a photo';

  @override
  String get actionRetakePhoto => 'Take it again';

  @override
  String get actionRemovePhoto => 'Remove';

  @override
  String get errorCamera => 'The camera could not be opened.';

  @override
  String get errorPhoto => 'This photo could not be used. Take it again.';

  @override
  String get errorReportChanged =>
      'This report has just changed. Here is the current list.';

  @override
  String get categoryTitle => 'What is the problem?';

  @override
  String get groupRoad => 'Road damage';

  @override
  String get groupOther => 'Other problems';

  @override
  String get mapAuthors => '© OpenStreetMap contributors';

  @override
  String get locationTitle => 'Where is the problem?';

  @override
  String get locationSearching => 'Looking for your position…';

  @override
  String locationFound(int meters) {
    return 'Your position is known within $meters m. If the problem is not under the pin, move the map.';
  }

  @override
  String locationInaccurate(int meters) {
    return 'Your position is only known within $meters m. Move the map to put the pin on the problem.';
  }

  @override
  String get locationChosen => 'The pin shows the place you chose.';

  @override
  String get locationOff =>
      'The location of your phone is turned off. Turn it on, or move the map to the problem.';

  @override
  String get locationRefused =>
      'The app may not see your position. Allow it, or move the map to the problem.';

  @override
  String get locationNotFound =>
      'Your position was not found. Try again outside, or move the map to the problem.';

  @override
  String get actionMyPosition => 'My position';

  @override
  String get actionOpenSettings => 'Open the settings';

  @override
  String get actionAllow => 'Allow';

  @override
  String get actionConfirmPlace => 'Confirm this place';

  @override
  String get existingSearching => 'Looking for the same problem nearby…';

  @override
  String get existingTitle => 'Is it already reported?';

  @override
  String get existingText =>
      'The same kind of problem was reported nearby. If it is this one, confirm it: that helps more than a second report.';

  @override
  String reportDistance(int meters, String date) {
    return '$meters m away, reported on $date';
  }

  @override
  String get reportNotVerified =>
      'Its text and photo will appear once it has been verified.';

  @override
  String reportConfirmations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirmed by $count people',
      one: 'Confirmed by 1 person',
    );
    return '$_temp0';
  }

  @override
  String get reportIsMine => 'You sent this report.';

  @override
  String get reportIsConfirmed => 'You have already confirmed it.';

  @override
  String get reportPhoto => 'Photo of the report';

  @override
  String get actionSameProblem => 'It is this one';

  @override
  String get actionDifferent => 'Mine is different';

  @override
  String get actionDone => 'Done';

  @override
  String get actionUndo => 'Undo';

  @override
  String get thanksTitle => 'Thank you for confirming';

  @override
  String get thanksText =>
      'Your confirmation helps to show how important the problem is. Your photo was not sent, and you will not receive news of this report.';

  @override
  String get thanksAgainText =>
      'You had already confirmed this report, so nothing new was sent.';

  @override
  String get thanksMineTitle => 'You already reported it';

  @override
  String get thanksMineText =>
      'Your first report is still open, so nothing new was sent.';

  @override
  String get errorUndo =>
      'This report has changed, so your confirmation can no longer be undone.';

  @override
  String get submitTitle => 'Check and send';

  @override
  String get submitMap => 'Map of the place you chose';

  @override
  String get fieldLandmark => 'Landmark (optional)';

  @override
  String get fieldLandmarkHint => 'Near the market, for example';

  @override
  String get fieldDanger => 'People are in danger';

  @override
  String get fieldDangerHint => 'The report is handled with a higher priority.';

  @override
  String get submitVisibility =>
      'After it has been verified, people nearby can see the photo and the description.';

  @override
  String get sending => 'Sending…';

  @override
  String sendingPart(int percent) {
    return 'Sending… $percent%';
  }

  @override
  String get sendingCheck => 'Checking the photos…';

  @override
  String get actionStop => 'Stop';

  @override
  String get errorPhotoRefused =>
      'The server refused a photo. Take it again, then send.';

  @override
  String get errorCategoryRefused =>
      'This category is no longer available. Choose another one.';

  @override
  String get errorPlaceRefused =>
      'The server refused this place. Move the pin, then confirm.';

  @override
  String get errorTextRefused =>
      'The server refused the description or the landmark. Change the text, then send.';

  @override
  String get sendAgainIsSafe =>
      'Your report is kept, and it is never sent twice.';

  @override
  String get receiptTitle => 'Report sent';

  @override
  String get receiptReference => 'Reference';

  @override
  String get receiptText => 'Thank you. An operator will check it.';

  @override
  String get receiptGrouped =>
      'Thank you. The same problem had already been reported here, so both reports are now handled together. Yours keeps its own reference.';

  @override
  String get receiptAlready =>
      'It had already arrived at the first try. Changes made after that were not added.';

  @override
  String get leaveTitle => 'Finish it later?';

  @override
  String get leaveText =>
      'This report was not sent. Save it as a draft to finish it later, or delete it with its photos.';

  @override
  String get mapLabel => 'Map. Move it to change the place under the pin.';

  @override
  String get mapMissing =>
      'The map cannot be shown. Check your internet connection.';

  @override
  String get mapMissingSmall =>
      'The map cannot be shown, but the place is saved.';

  @override
  String locationWithoutMap(Object meters) {
    return 'Your position will be sent as the place of the problem, within $meters m. Stand next to it, and add a landmark in the last step.';
  }

  @override
  String get locationKept => 'The place you chose before is kept.';

  @override
  String get locationMissing =>
      'Without the map, the place cannot be chosen by hand. Use your position, or show the map again.';

  @override
  String get locationOffNoMap =>
      'The location of your phone is turned off. Turn it on to give the place of the problem.';

  @override
  String get locationRefusedNoMap =>
      'The app may not see your position. Allow it to give the place of the problem.';

  @override
  String get locationNotFoundNoMap =>
      'Your position was not found. Go outside, then try again.';

  @override
  String get reportGrouped => 'Joined to another report';

  @override
  String get reportsActive => 'Active';

  @override
  String get reportsFinished => 'Finished';

  @override
  String get reportsNoneActive => 'You have no active report.';

  @override
  String get reportsNoneFinished => 'No report is finished yet.';

  @override
  String get actionNewReport => 'Report a problem';

  @override
  String get reportsMayBeOld => 'These reports may have changed since.';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportNotFound => 'This report was not found.';

  @override
  String get reportMayBeOld => 'This report may have changed since.';

  @override
  String get reportLandmark => 'Landmark';

  @override
  String get reportSentOn => 'Sent on';

  @override
  String get reportPhotosBefore => 'Photos of the problem';

  @override
  String get reportPhotosAfter => 'Photos of the work';

  @override
  String get photoMissing => 'This photo cannot be shown.';

  @override
  String get reportTimeline => 'What happened';

  @override
  String get eventCreated => 'You sent the report.';

  @override
  String get eventVerified => 'An operator verified it.';

  @override
  String get eventRejected => 'It was not accepted.';

  @override
  String get eventAssigned => 'A team was assigned.';

  @override
  String get eventStarted => 'The work started.';

  @override
  String get eventResolved => 'The team finished. Its work is being checked.';

  @override
  String get eventClosed => 'The problem is solved.';

  @override
  String get eventGrouped =>
      'It was joined to another report of the same problem.';

  @override
  String get eventUnknown => 'The report was updated.';

  @override
  String eventReason(Object reason) {
    return 'Reason: $reason';
  }

  @override
  String get reportSentBack =>
      'The work was not finished. The team is working on it again.';

  @override
  String get reportGroupedText =>
      'Someone else reported the same problem, so both reports are handled together. The status and the photos of the work are the same for both.';

  @override
  String get actionFollowReport => 'Follow this report';

  @override
  String get homeNearby => 'Reported near you';

  @override
  String get homeLocationOff =>
      'The location of your phone is turned off. Turn it on to see the reports near you.';

  @override
  String get homeLocationRefused =>
      'Allow the app to see your position to show the reports near you.';

  @override
  String get homeLocationNotFound =>
      'Your position was not found. Try again outside.';

  @override
  String get nearbyNone => 'No open report within 5 km.';

  @override
  String nearbyFull(Object count) {
    return 'Only the $count nearest reports are shown.';
  }

  @override
  String get homeLatest => 'Your latest report';

  @override
  String get mapReportsLabel => 'Map of the open reports';

  @override
  String get mapSearching => 'Looking for reports…';

  @override
  String mapCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open reports here',
      one: '1 open report here',
      zero: 'No open report here.',
    );
    return '$_temp0';
  }

  @override
  String get actionSearchArea => 'Search this area';

  @override
  String mapFull(Object count) {
    return 'Only the $count nearest to the middle are shown. Zoom in to see the others.';
  }

  @override
  String get mapTooWide =>
      'Only the reports within 5 km of the middle are shown.';

  @override
  String get filterStatus => 'Status';

  @override
  String get filterAll => 'All';

  @override
  String get actionConfirm => 'I see it too';

  @override
  String get confirmText =>
      'Do you see the same problem? Confirming shows how important it is. You will not receive news of this report.';

  @override
  String get errorConfirm =>
      'This report has changed, so it can no longer be confirmed.';

  @override
  String get mapLocationOff =>
      'The location of your phone is turned off, so the map shows Nouakchott. Turn it on, or move the map.';

  @override
  String get mapLocationRefused =>
      'The app may not see your position, so the map shows Nouakchott. Allow it, or move the map.';

  @override
  String get mapLocationNotFound =>
      'Your position was not found. Try again outside, or move the map.';

  @override
  String get actionShowList => 'Show as a list';

  @override
  String get actionShowMap => 'Show the map';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String notificationsUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notifications: $count unread',
      one: 'Notifications: 1 unread',
    );
    return '$_temp0';
  }

  @override
  String get notificationsAll => 'All';

  @override
  String get notificationsNew => 'Unread';

  @override
  String get notificationsNone =>
      'No news yet. You will find the progress of your reports here.';

  @override
  String get notificationsNoneNew => 'You have read everything.';

  @override
  String get actionReadAll => 'Mark all as read';

  @override
  String get notificationUnread => 'Unread';

  @override
  String get listMayBeOld => 'This list may have changed since.';

  @override
  String get homeNews => 'Recent updates';

  @override
  String get draftsTitle => 'Drafts';

  @override
  String get draftsNone =>
      'Nothing is waiting here. A report that you save for later stays on this phone.';

  @override
  String get draftsUnsent => 'Not sent yet';

  @override
  String get draftUntitled => 'New report';

  @override
  String get draftUnfinished => 'Not finished';

  @override
  String get draftQueued => 'Waiting to be sent';

  @override
  String get draftAttention => 'Needs a change';

  @override
  String get draftText =>
      'This report is only on this phone. Deleting it also deletes its photos.';

  @override
  String get existingOffline =>
      'Without internet, save this report and finish it later. Everything you entered is kept.';

  @override
  String get queuedTitle => 'Saved, not sent yet';

  @override
  String get queuedText =>
      'The server cannot be reached. Salam sends this report by itself when it can, while the app is open. You find it in Reports, under Drafts.';

  @override
  String queueSent(String reference) {
    return 'Report $reference was sent.';
  }

  @override
  String get draftSending => 'Being sent';

  @override
  String get actionSendNow => 'Send now';

  @override
  String get offlineStrip => 'No internet. Your reports stay on this phone.';

  @override
  String signOutDrafts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count reports that were not sent will be deleted from this phone.',
      one: '1 report that was not sent will be deleted from this phone.',
    );
    return '$_temp0';
  }
}
