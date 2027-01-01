import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('ar'),
    Locale('en'),
  ];

  /// Name of the app in the list of recent apps
  ///
  /// In en, this message translates to:
  /// **'Salam'**
  String get appTitle;

  /// Button that repeats a request that failed
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// Title of the development screen that checks the server
  ///
  /// In en, this message translates to:
  /// **'Server connection'**
  String get serverCheckTitle;

  /// Shown when the server is ready
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get serverCheckConnected;

  /// No answer from the server
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached. Check your internet connection, then try again.'**
  String get errorNetwork;

  /// The server did not answer in time
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to answer. Try again in a moment.'**
  String get errorTimeout;

  /// The server answered with a 5xx error
  ///
  /// In en, this message translates to:
  /// **'The server has a problem. Try again later.'**
  String get errorServer;

  /// Any other error
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnexpected;

  /// Read aloud and shown while content is on its way
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get stateLoading;

  /// Status of a report: the server has it
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get statusSubmitted;

  /// Status of a report: an operator has checked it
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusVerified;

  /// Status of a report: a team will go there
  ///
  /// In en, this message translates to:
  /// **'Team assigned'**
  String get statusAssigned;

  /// Status of a report: the team is working
  ///
  /// In en, this message translates to:
  /// **'Work in progress'**
  String get statusInProgress;

  /// Status of a report: the team has finished, an operator still has to check
  ///
  /// In en, this message translates to:
  /// **'Work done, being checked'**
  String get statusResolved;

  /// Status of a report: the work is checked and finished
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get statusClosed;

  /// Status of a report: an operator has refused it
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get statusRejected;

  /// Status of a report that this version of the app does not know
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get statusUnknown;

  /// Above content that was saved on the phone
  ///
  /// In en, this message translates to:
  /// **'You are offline. This was saved on {date}.'**
  String stateOffline(String date);

  /// Tab in the bottom bar. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// Tab in the bottom bar and title of its page. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// Tab in the bottom bar: the reports of the user. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get tabReports;

  /// Tab in the bottom bar and title of its page. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// Button in the middle of the bottom bar: report an incident. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get actionReport;

  /// Title of the page with the reports of the user
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get reportsTitle;

  /// Title of the page where an incident is reported
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get newReportTitle;

  /// On a page that is not built yet
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get comingSoon;

  /// The sentence under the name of the app
  ///
  /// In en, this message translates to:
  /// **'Safer roads. Together.'**
  String get tagline;

  /// Label of the field that changes the language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// Name of a language, always written in that language
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Name of a language, always written in that language
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get languageFrench;

  /// Name of a language, always written in that language
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Button that sends the report
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get actionSendReport;

  /// Button that keeps an unfinished report on the phone
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get actionSaveDraft;

  /// Button that goes to the next step
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// Button that deletes an unfinished report
  ///
  /// In en, this message translates to:
  /// **'Delete draft'**
  String get actionDeleteDraft;

  /// Label: type of incident
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// Shown while no category is chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get fieldCategoryHint;

  /// Label: what the user writes about the incident
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Shown while the description is empty
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get fieldDescriptionHint;

  /// Under a field that must not stay empty
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get errorRequired;

  /// Development only: title of the page with all components
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get galleryTitle;

  /// Development only: label of the field that changes the text size
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get galleryTextSize;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get galleryLogo;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get galleryText;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get galleryFields;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Statuses'**
  String get galleryStatuses;

  /// Development only: section of the component page
  ///
  /// In en, this message translates to:
  /// **'Page states'**
  String get galleryStates;

  /// First page: what the app is for
  ///
  /// In en, this message translates to:
  /// **'Report a danger on the road with a photo, then follow what is done about it.'**
  String get welcomeText;

  /// Title of the page that asks for the phone number
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get phoneTitle;

  /// What happens with the phone number
  ///
  /// In en, this message translates to:
  /// **'We will send you a code by SMS.'**
  String get phoneText;

  /// Label of the phone number field
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get fieldPhone;

  /// Button that asks for an SMS code
  ///
  /// In en, this message translates to:
  /// **'Send the code'**
  String get actionSendCode;

  /// The phone number is not valid
  ///
  /// In en, this message translates to:
  /// **'Enter the 8 digits of a Mauritanian number.'**
  String get errorPhone;

  /// The server asks to slow down, without saying for how long
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get errorTooManyRequests;

  /// The server refuses to send a code yet. The time counts down, such as 0:42
  ///
  /// In en, this message translates to:
  /// **'Wait {time} before you ask for a code.'**
  String waitBeforeCode(String time);

  /// Title of the page that asks for the SMS code
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get codeTitle;

  /// Below the title. The phone number is already formatted
  ///
  /// In en, this message translates to:
  /// **'It was sent by SMS to {phone}.'**
  String codeText(String phone);

  /// Label of the field for the SMS code
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get fieldCode;

  /// Button that sends the code
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get actionSignIn;

  /// The server refused the SMS code, and does not say why
  ///
  /// In en, this message translates to:
  /// **'This code is wrong or no longer valid.'**
  String get errorCode;

  /// The SMS code is too short
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits of the code.'**
  String get errorCodeLength;

  /// The server refuses attempts for a while. The time counts down, such as 0:42
  ///
  /// In en, this message translates to:
  /// **'Wait {time} before you try again.'**
  String waitBeforeTry(String time);

  /// Button that asks for another SMS code
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get actionNewCode;

  /// On the disabled button that asks for another SMS code. The time counts down, such as 0:42
  ///
  /// In en, this message translates to:
  /// **'New code in {time}'**
  String newCodeIn(String time);

  /// After another SMS code was sent
  ///
  /// In en, this message translates to:
  /// **'We sent you a new code. The old one no longer works.'**
  String get newCodeSent;

  /// After 5 wrong codes, the server refuses even the right one
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Ask for a new one.'**
  String get errorCodeBlocked;

  /// Above the phone number field, when the server has ended the session
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again.'**
  String get sessionExpired;

  /// Title of the page that asks for the name
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameTitle;

  /// Why the app asks for the name
  ///
  /// In en, this message translates to:
  /// **'Optional. The people who check your reports can see it.'**
  String get nameText;

  /// Label of the name field
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldName;

  /// Button that saves the change
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// Button that goes on without giving a name
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionSkip;

  /// Title of the page for accounts of the road services
  ///
  /// In en, this message translates to:
  /// **'Account not supported'**
  String get unsupportedTitle;

  /// The number belongs to a field agent, who cannot use this app. The number is already formatted
  ///
  /// In en, this message translates to:
  /// **'This app is only for citizens. The number {phone} has a staff account.'**
  String unsupportedText(String phone);

  /// Button that signs out and asks for another phone number
  ///
  /// In en, this message translates to:
  /// **'Use another number'**
  String get actionOtherNumber;

  /// In the profile, instead of the name when there is none
  ///
  /// In en, this message translates to:
  /// **'Add your name'**
  String get profileNoName;

  /// Button that ends the session
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get actionSignOut;

  /// Title of the question before the session ends
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// What happens after the session ends
  ///
  /// In en, this message translates to:
  /// **'To sign in again, you will need a new code by SMS.'**
  String get signOutText;

  /// Button that closes a question without doing anything
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// Above the title of each step of a new report.
  ///
  /// In en, this message translates to:
  /// **'Step {number} of {count}'**
  String stepOf(int number, int count);

  /// Button that leaves the new report.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionLeave;

  /// Title of the first step of a new report.
  ///
  /// In en, this message translates to:
  /// **'Photo of the problem'**
  String get captureTitle;

  /// Below the title, before the first photo.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo, from a safe place. You can add up to {max}.'**
  String captureText(int max);

  /// Below the photos of a new report.
  ///
  /// In en, this message translates to:
  /// **'Photos: {count} of {max}'**
  String photoCount(int count, int max);

  /// Title of the choices for one photo, also read aloud.
  ///
  /// In en, this message translates to:
  /// **'Photo {number} of {count}'**
  String photoNumber(int number, int count);

  /// Button that opens the camera.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get actionTakePhoto;

  /// Button that opens the camera for one more photo.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get actionAddPhoto;

  /// Choice that replaces a photo.
  ///
  /// In en, this message translates to:
  /// **'Take it again'**
  String get actionRetakePhoto;

  /// Choice that removes a photo.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemovePhoto;

  /// The phone has no camera, or it is refused.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened.'**
  String get errorCamera;

  /// The phone could not read or save the photo.
  ///
  /// In en, this message translates to:
  /// **'This photo could not be used. Take it again.'**
  String get errorPhoto;

  /// Another person changed a report while the user was confirming it.
  ///
  /// In en, this message translates to:
  /// **'This report has just changed. Here is the current list.'**
  String get errorReportChanged;

  /// Title of the choice of a category.
  ///
  /// In en, this message translates to:
  /// **'What is the problem?'**
  String get categoryTitle;

  /// Above the categories about the road itself.
  ///
  /// In en, this message translates to:
  /// **'Road damage'**
  String get groupRoad;

  /// Above the other categories.
  ///
  /// In en, this message translates to:
  /// **'Other problems'**
  String get groupOther;

  /// On every map. The license of the map asks for it.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get mapAuthors;

  /// Title of the second step of a new report.
  ///
  /// In en, this message translates to:
  /// **'Where is the problem?'**
  String get locationTitle;

  /// Below the map while the phone looks for its position.
  ///
  /// In en, this message translates to:
  /// **'Looking for your position…'**
  String get locationSearching;

  /// Below the map when the phone knows where it is.
  ///
  /// In en, this message translates to:
  /// **'Your position is known within {meters} m. If the problem is not under the pin, move the map.'**
  String locationFound(int meters);

  /// Below the map when the position is not precise.
  ///
  /// In en, this message translates to:
  /// **'Your position is only known within {meters} m. Move the map to put the pin on the problem.'**
  String locationInaccurate(int meters);

  /// Below the map after the user moved it.
  ///
  /// In en, this message translates to:
  /// **'The pin shows the place you chose.'**
  String get locationChosen;

  /// Below the map when the phone does not look for its position.
  ///
  /// In en, this message translates to:
  /// **'The location of your phone is turned off. Turn it on, or move the map to the problem.'**
  String get locationOff;

  /// Below the map when the user refused the permission.
  ///
  /// In en, this message translates to:
  /// **'The app may not see your position. Allow it, or move the map to the problem.'**
  String get locationRefused;

  /// Below the map when the phone finds no position in time.
  ///
  /// In en, this message translates to:
  /// **'Your position was not found. Try again outside, or move the map to the problem.'**
  String get locationNotFound;

  /// Button on the map that looks for the phone again.
  ///
  /// In en, this message translates to:
  /// **'My position'**
  String get actionMyPosition;

  /// Button that opens the settings of the phone.
  ///
  /// In en, this message translates to:
  /// **'Open the settings'**
  String get actionOpenSettings;

  /// Button that asks for the permission again.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get actionAllow;

  /// Button of the second step.
  ///
  /// In en, this message translates to:
  /// **'Confirm this place'**
  String get actionConfirmPlace;

  /// Title of the third step while it searches.
  ///
  /// In en, this message translates to:
  /// **'Looking for the same problem nearby…'**
  String get existingSearching;

  /// Title of the third step of a new report.
  ///
  /// In en, this message translates to:
  /// **'Is it already reported?'**
  String get existingTitle;

  /// Below the title of the third step.
  ///
  /// In en, this message translates to:
  /// **'The same kind of problem was reported nearby. If it is this one, confirm it: that helps more than a second report.'**
  String get existingText;

  /// On the card of a report nearby.
  ///
  /// In en, this message translates to:
  /// **'{meters} m away, reported on {date}'**
  String reportDistance(int meters, String date);

  /// On the card of a report that no operator has read yet.
  ///
  /// In en, this message translates to:
  /// **'Its text and photo will appear once it has been verified.'**
  String get reportNotVerified;

  /// On the card of a report nearby.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Confirmed by 1 person} other{Confirmed by {count} people}}'**
  String reportConfirmations(int count);

  /// On the card of the user's own report.
  ///
  /// In en, this message translates to:
  /// **'You sent this report.'**
  String get reportIsMine;

  /// On the card of a report that the user confirmed.
  ///
  /// In en, this message translates to:
  /// **'You have already confirmed it.'**
  String get reportIsConfirmed;

  /// Read aloud for the photo of a report.
  ///
  /// In en, this message translates to:
  /// **'Photo of the report'**
  String get reportPhoto;

  /// Button that confirms a report nearby.
  ///
  /// In en, this message translates to:
  /// **'It is this one'**
  String get actionSameProblem;

  /// Button that goes on with a new report.
  ///
  /// In en, this message translates to:
  /// **'Mine is different'**
  String get actionDifferent;

  /// Button that leaves the last page of a new report.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// Button that takes a confirmation back.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// Title after a report nearby was confirmed.
  ///
  /// In en, this message translates to:
  /// **'Thank you for confirming'**
  String get thanksTitle;

  /// Text after a report nearby was confirmed.
  ///
  /// In en, this message translates to:
  /// **'Your confirmation helps to show how important the problem is. Your photo was not sent, and you will not receive news of this report.'**
  String get thanksText;

  /// Text when the user had confirmed the report before.
  ///
  /// In en, this message translates to:
  /// **'You had already confirmed this report, so nothing new was sent.'**
  String get thanksAgainText;

  /// Title when the report nearby is the user's own.
  ///
  /// In en, this message translates to:
  /// **'You already reported it'**
  String get thanksMineTitle;

  /// Text when the report nearby is the user's own.
  ///
  /// In en, this message translates to:
  /// **'Your first report is still open, so nothing new was sent.'**
  String get thanksMineText;

  /// The server refuses to take a confirmation back.
  ///
  /// In en, this message translates to:
  /// **'This report has changed, so your confirmation can no longer be undone.'**
  String get errorUndo;

  /// Title of the last step of a new report.
  ///
  /// In en, this message translates to:
  /// **'Check and send'**
  String get submitTitle;

  /// Read aloud for the small map of the last step.
  ///
  /// In en, this message translates to:
  /// **'Map of the place you chose'**
  String get submitMap;

  /// Label of a text that helps to find the place.
  ///
  /// In en, this message translates to:
  /// **'Landmark (optional)'**
  String get fieldLandmark;

  /// Example inside the landmark field.
  ///
  /// In en, this message translates to:
  /// **'Near the market, for example'**
  String get fieldLandmarkHint;

  /// Switch of the last step.
  ///
  /// In en, this message translates to:
  /// **'People are in danger'**
  String get fieldDanger;

  /// Below the switch about danger.
  ///
  /// In en, this message translates to:
  /// **'The report is handled with a higher priority.'**
  String get fieldDangerHint;

  /// Above the button that sends a report.
  ///
  /// In en, this message translates to:
  /// **'After it has been verified, people nearby can see the photo and the description.'**
  String get submitVisibility;

  /// Read aloud while a report is sent.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// While a report is sent.
  ///
  /// In en, this message translates to:
  /// **'Sending… {percent}%'**
  String sendingPart(int percent);

  /// After everything is sent, before the server answers.
  ///
  /// In en, this message translates to:
  /// **'Checking the photos…'**
  String get sendingCheck;

  /// Button that stops the sending of a report.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get actionStop;

  /// On the first step, after the server refused a photo.
  ///
  /// In en, this message translates to:
  /// **'The server refused a photo. Take it again, then send.'**
  String get errorPhotoRefused;

  /// On the choice of a category, after the server refused it.
  ///
  /// In en, this message translates to:
  /// **'This category is no longer available. Choose another one.'**
  String get errorCategoryRefused;

  /// On the second step, after the server refused the place.
  ///
  /// In en, this message translates to:
  /// **'The server refused this place. Move the pin, then confirm.'**
  String get errorPlaceRefused;

  /// On the last step, after the server refused a text.
  ///
  /// In en, this message translates to:
  /// **'The server refused the description or the landmark. Change the text, then send.'**
  String get errorTextRefused;

  /// After the reason why a report was not sent.
  ///
  /// In en, this message translates to:
  /// **'Your report is kept, and it is never sent twice.'**
  String get sendAgainIsSafe;

  /// Title after a report was received by the server.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get receiptTitle;

  /// Above the reference of the report, such as BLG-7K2M9QXA.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get receiptReference;

  /// Text after a new report.
  ///
  /// In en, this message translates to:
  /// **'Thank you. An operator will check it.'**
  String get receiptText;

  /// Text when the server joined the report to another one.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The same problem had already been reported here, so both reports are now handled together. Yours keeps its own reference.'**
  String get receiptGrouped;

  /// Text when an earlier try had reached the server.
  ///
  /// In en, this message translates to:
  /// **'It had already arrived at the first try. Changes made after that were not added.'**
  String get receiptAlready;

  /// Asked when the user closes a report that is not finished.
  ///
  /// In en, this message translates to:
  /// **'Finish it later?'**
  String get leaveTitle;

  /// Below the question about a report that is not finished.
  ///
  /// In en, this message translates to:
  /// **'This report was not sent. Save it as a draft to finish it later, or delete it with its photos.'**
  String get leaveText;

  /// Read aloud for the map of the second step.
  ///
  /// In en, this message translates to:
  /// **'Map. Move it to change the place under the pin.'**
  String get mapLabel;

  /// In place of the map, above the button Try again.
  ///
  /// In en, this message translates to:
  /// **'The map cannot be shown. Check your internet connection.'**
  String get mapMissing;

  /// In place of the small map of the last step.
  ///
  /// In en, this message translates to:
  /// **'The map cannot be shown, but the place is saved.'**
  String get mapMissingSmall;

  /// On the second step, when the map is missing and the phone knows its position.
  ///
  /// In en, this message translates to:
  /// **'Your position will be sent as the place of the problem, within {meters} m. Stand next to it, and add a landmark in the last step.'**
  String locationWithoutMap(Object meters);

  /// On the second step, when the map is missing and the place was confirmed before.
  ///
  /// In en, this message translates to:
  /// **'The place you chose before is kept.'**
  String get locationKept;

  /// On the second step, when the map is missing and no position is known.
  ///
  /// In en, this message translates to:
  /// **'Without the map, the place cannot be chosen by hand. Use your position, or show the map again.'**
  String get locationMissing;

  /// As locationOff, when the map is missing.
  ///
  /// In en, this message translates to:
  /// **'The location of your phone is turned off. Turn it on to give the place of the problem.'**
  String get locationOffNoMap;

  /// As locationRefused, when the map is missing.
  ///
  /// In en, this message translates to:
  /// **'The app may not see your position. Allow it to give the place of the problem.'**
  String get locationRefusedNoMap;

  /// As locationNotFound, when the map is missing.
  ///
  /// In en, this message translates to:
  /// **'Your position was not found. Go outside, then try again.'**
  String get locationNotFoundNoMap;

  /// On a report that the server joined to a report of the same problem.
  ///
  /// In en, this message translates to:
  /// **'Joined to another report'**
  String get reportGrouped;

  /// Tab with the reports that are still open.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get reportsActive;

  /// Tab with the reports that are resolved or not accepted.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get reportsFinished;

  /// On the list of active reports, when it is empty.
  ///
  /// In en, this message translates to:
  /// **'You have no active report.'**
  String get reportsNoneActive;

  /// On the list of finished reports, when it is empty.
  ///
  /// In en, this message translates to:
  /// **'No report is finished yet.'**
  String get reportsNoneFinished;

  /// Button that starts a new report.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get actionNewReport;

  /// After the reason why the list could not be read again.
  ///
  /// In en, this message translates to:
  /// **'These reports may have changed since.'**
  String get reportsMayBeOld;

  /// Title of the page of one report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get reportTitle;

  /// When the server does not know the report, or it belongs to someone else.
  ///
  /// In en, this message translates to:
  /// **'This report was not found.'**
  String get reportNotFound;

  /// After the reason why the report could not be read again.
  ///
  /// In en, this message translates to:
  /// **'This report may have changed since.'**
  String get reportMayBeOld;

  /// Name of the landmark on the page of a report.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get reportLandmark;

  /// Name of the date on the page of a report.
  ///
  /// In en, this message translates to:
  /// **'Sent on'**
  String get reportSentOn;

  /// Above the photos that the citizen sent.
  ///
  /// In en, this message translates to:
  /// **'Photos of the problem'**
  String get reportPhotosBefore;

  /// Above the photos that the team took after the work.
  ///
  /// In en, this message translates to:
  /// **'Photos of the work'**
  String get reportPhotosAfter;

  /// In place of a photo on the whole screen.
  ///
  /// In en, this message translates to:
  /// **'This photo cannot be shown.'**
  String get photoMissing;

  /// Above the steps of a report.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get reportTimeline;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'You sent the report.'**
  String get eventCreated;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'An operator verified it.'**
  String get eventVerified;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'It was not accepted.'**
  String get eventRejected;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'A team was assigned.'**
  String get eventAssigned;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'The work started.'**
  String get eventStarted;

  /// A step of a report: the work is done, and an operator checks it.
  ///
  /// In en, this message translates to:
  /// **'The team finished. Its work is being checked.'**
  String get eventResolved;

  /// The last step of a report.
  ///
  /// In en, this message translates to:
  /// **'The problem is solved.'**
  String get eventClosed;

  /// A step of a report.
  ///
  /// In en, this message translates to:
  /// **'It was joined to another report of the same problem.'**
  String get eventGrouped;

  /// A step that this version of the app does not know.
  ///
  /// In en, this message translates to:
  /// **'The report was updated.'**
  String get eventUnknown;

  /// Why a report was not accepted. The staff writes the reason, in any language.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String eventReason(Object reason);

  /// When the operator sent the team back after the work.
  ///
  /// In en, this message translates to:
  /// **'The work was not finished. The team is working on it again.'**
  String get reportSentBack;

  /// On the page of a report that the server joined to another one.
  ///
  /// In en, this message translates to:
  /// **'Someone else reported the same problem, so both reports are handled together. The status and the photos of the work are the same for both.'**
  String get reportGroupedText;

  /// Button on the receipt that opens the page of the report.
  ///
  /// In en, this message translates to:
  /// **'Follow this report'**
  String get actionFollowReport;

  /// Above the reports nearby on the first page.
  ///
  /// In en, this message translates to:
  /// **'Reported near you'**
  String get homeNearby;

  /// On the first page, in place of the reports nearby.
  ///
  /// In en, this message translates to:
  /// **'The location of your phone is turned off. Turn it on to see the reports near you.'**
  String get homeLocationOff;

  /// On the first page, when the permission is missing.
  ///
  /// In en, this message translates to:
  /// **'Allow the app to see your position to show the reports near you.'**
  String get homeLocationRefused;

  /// On the first page, when the phone gives no position.
  ///
  /// In en, this message translates to:
  /// **'Your position was not found. Try again outside.'**
  String get homeLocationNotFound;

  /// When there is no report around the user.
  ///
  /// In en, this message translates to:
  /// **'No open report within 5 km.'**
  String get nearbyNone;

  /// When the server has more reports than it gives at once.
  ///
  /// In en, this message translates to:
  /// **'Only the {count} nearest reports are shown.'**
  String nearbyFull(Object count);

  /// Above the newest report of the user on the first page.
  ///
  /// In en, this message translates to:
  /// **'Your latest report'**
  String get homeLatest;

  /// Read aloud for the map of the Map tab.
  ///
  /// In en, this message translates to:
  /// **'Map of the open reports'**
  String get mapReportsLabel;

  /// Below the map, during a search.
  ///
  /// In en, this message translates to:
  /// **'Looking for reports…'**
  String get mapSearching;

  /// Below the map: how many reports it shows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open report here.} one{1 open report here} other{{count} open reports here}}'**
  String mapCount(num count);

  /// Button on the map, after the user moved it.
  ///
  /// In en, this message translates to:
  /// **'Search this area'**
  String get actionSearchArea;

  /// Below the map, when the server has more reports than it gives at once.
  ///
  /// In en, this message translates to:
  /// **'Only the {count} nearest to the middle are shown. Zoom in to see the others.'**
  String mapFull(Object count);

  /// Below the map, when it shows more than the server can search.
  ///
  /// In en, this message translates to:
  /// **'Only the reports within 5 km of the middle are shown.'**
  String get mapTooWide;

  /// Name of a filter on the map.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// First choice of a filter: no filter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// Button that confirms a report of someone else.
  ///
  /// In en, this message translates to:
  /// **'I see it too'**
  String get actionConfirm;

  /// Above the button that confirms a report of someone else.
  ///
  /// In en, this message translates to:
  /// **'Do you see the same problem? Confirming shows how important it is. You will not receive news of this report.'**
  String get confirmText;

  /// When the report was closed or joined to another one meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This report has changed, so it can no longer be confirmed.'**
  String get errorConfirm;

  /// Below the map of the Map tab.
  ///
  /// In en, this message translates to:
  /// **'The location of your phone is turned off, so the map shows Nouakchott. Turn it on, or move the map.'**
  String get mapLocationOff;

  /// Below the map of the Map tab, when the permission is missing.
  ///
  /// In en, this message translates to:
  /// **'The app may not see your position, so the map shows Nouakchott. Allow it, or move the map.'**
  String get mapLocationRefused;

  /// Below the map of the Map tab, when the phone gives no position.
  ///
  /// In en, this message translates to:
  /// **'Your position was not found. Try again outside, or move the map.'**
  String get mapLocationNotFound;

  /// Button of the Map tab.
  ///
  /// In en, this message translates to:
  /// **'Show as a list'**
  String get actionShowList;

  /// Button of the Map tab, above the list.
  ///
  /// In en, this message translates to:
  /// **'Show the map'**
  String get actionShowMap;

  /// Title of the page with the news about the reports.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// Read aloud for the bell with a number.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Notifications: 1 unread} other{Notifications: {count} unread}}'**
  String notificationsUnread(int count);

  /// First tab of the notifications.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notificationsAll;

  /// Second tab of the notifications.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationsNew;

  /// The list of notifications is empty.
  ///
  /// In en, this message translates to:
  /// **'No news yet. You will find the progress of your reports here.'**
  String get notificationsNone;

  /// No unread notification.
  ///
  /// In en, this message translates to:
  /// **'You have read everything.'**
  String get notificationsNoneNew;

  /// Button above the notifications.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get actionReadAll;

  /// Read aloud before a notification that was not opened yet.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnread;

  /// Follows an error above a list that is shown anyway.
  ///
  /// In en, this message translates to:
  /// **'This list may have changed since.'**
  String get listMayBeOld;

  /// Title above the last notifications on the first page.
  ///
  /// In en, this message translates to:
  /// **'Recent updates'**
  String get homeNews;

  /// Tab with the reports that are still on the phone.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get draftsTitle;

  /// Shown without any draft.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting here. A report that you save for later stays on this phone.'**
  String get draftsNone;

  /// Title above the drafts on the first page.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet'**
  String get draftsUnsent;

  /// Name of a draft without a category.
  ///
  /// In en, this message translates to:
  /// **'New report'**
  String get draftUntitled;

  /// State of a draft.
  ///
  /// In en, this message translates to:
  /// **'Not finished'**
  String get draftUnfinished;

  /// State of a finished report that waits for the network.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get draftQueued;

  /// State of a report that the server refused.
  ///
  /// In en, this message translates to:
  /// **'Needs a change'**
  String get draftAttention;

  /// Shown before continuing or deleting a draft.
  ///
  /// In en, this message translates to:
  /// **'This report is only on this phone. Deleting it also deletes its photos.'**
  String get draftText;

  /// Shown when the reports nearby cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Without internet, save this report and finish it later. Everything you entered is kept.'**
  String get existingOffline;

  /// Title when the server could not be reached at the end of a report.
  ///
  /// In en, this message translates to:
  /// **'Saved, not sent yet'**
  String get queuedTitle;

  /// Explains what happens to a report that could not be sent.
  ///
  /// In en, this message translates to:
  /// **'The server cannot be reached. Salam sends this report by itself when it can, while the app is open. You find it in Reports, under Drafts.'**
  String get queuedText;

  /// Shown when a waiting report has arrived.
  ///
  /// In en, this message translates to:
  /// **'Report {reference} was sent.'**
  String queueSent(String reference);

  /// State of a draft that is on its way.
  ///
  /// In en, this message translates to:
  /// **'Being sent'**
  String get draftSending;

  /// Tries to send a waiting report without delay.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get actionSendNow;

  /// Above the bottom bar while the phone has no network.
  ///
  /// In en, this message translates to:
  /// **'No internet. Your reports stay on this phone.'**
  String get offlineStrip;

  /// Warns before a sign-out that drafts will be lost.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 report that was not sent will be deleted from this phone.} other{{count} reports that were not sent will be deleted from this phone.}}'**
  String signOutDrafts(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
