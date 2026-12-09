import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
    Locale('en'),
    Locale('ms'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Babushka!'**
  String get appTitle;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Babushka!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn to use your phone, stay safe from scams, and stay close to your family.'**
  String get welcomeSubtitle;

  /// No description provided for @continueAsSenior.
  ///
  /// In en, this message translates to:
  /// **'I am a senior'**
  String get continueAsSenior;

  /// No description provided for @continueAsCaregiver.
  ///
  /// In en, this message translates to:
  /// **'I look after someone'**
  String get continueAsCaregiver;

  /// No description provided for @continueAsAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get continueAsAdmin;

  /// No description provided for @previewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview mode: choose a role to look around. Signing in arrives in Sprint 1.'**
  String get previewNotice;

  /// No description provided for @offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'Not connected to the Babushka server. Nothing you do here is saved.'**
  String get offlineNotice;

  /// No description provided for @settingsDisplay.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get settingsDisplay;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the size that is easiest for you to read'**
  String get textSizeHint;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrast;

  /// No description provided for @highContrastHint.
  ///
  /// In en, this message translates to:
  /// **'Stronger colours and borders that are easier to see'**
  String get highContrastHint;

  /// No description provided for @seniorGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get seniorGreeting;

  /// No description provided for @tileImOk.
  ///
  /// In en, this message translates to:
  /// **'I\'m OK today'**
  String get tileImOk;

  /// No description provided for @tileImOkHint.
  ///
  /// In en, this message translates to:
  /// **'Let your family know you are fine'**
  String get tileImOkHint;

  /// No description provided for @tileMedicine.
  ///
  /// In en, this message translates to:
  /// **'My medicine'**
  String get tileMedicine;

  /// No description provided for @tileLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tileLearn;

  /// No description provided for @tileChat.
  ///
  /// In en, this message translates to:
  /// **'Family chat'**
  String get tileChat;

  /// No description provided for @tileCompanion.
  ///
  /// In en, this message translates to:
  /// **'Talk to a friend'**
  String get tileCompanion;

  /// No description provided for @tileScamCheck.
  ///
  /// In en, this message translates to:
  /// **'Is this a scam?'**
  String get tileScamCheck;

  /// No description provided for @tileScamCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Got a strange message or call? Check it here'**
  String get tileScamCheckHint;

  /// No description provided for @sosButton.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sosButton;

  /// No description provided for @sosHint.
  ///
  /// In en, this message translates to:
  /// **'Press and hold for help'**
  String get sosHint;

  /// No description provided for @sosKeepHolding.
  ///
  /// In en, this message translates to:
  /// **'Keep holding…'**
  String get sosKeepHolding;

  /// No description provided for @sosTapHint.
  ///
  /// In en, this message translates to:
  /// **'Hold your finger on the button for 2 seconds to call for help.'**
  String get sosTapHint;

  /// No description provided for @caregiverGreeting.
  ///
  /// In en, this message translates to:
  /// **'People you look after'**
  String get caregiverGreeting;

  /// No description provided for @caregiverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No one linked yet'**
  String get caregiverEmptyTitle;

  /// No description provided for @caregiverEmpty.
  ///
  /// In en, this message translates to:
  /// **'Ask your family member to open Babushka and show you their 6-digit code. They decide what you can see.'**
  String get caregiverEmpty;

  /// No description provided for @addSenior.
  ///
  /// In en, this message translates to:
  /// **'Link a family member'**
  String get addSenior;

  /// No description provided for @adminConsoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Babushka! Admin'**
  String get adminConsoleTitle;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsers;

  /// No description provided for @adminCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get adminCourses;

  /// No description provided for @adminModeration.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get adminModeration;

  /// No description provided for @notReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Not ready yet'**
  String get notReadyTitle;

  /// No description provided for @notReadyBody.
  ///
  /// In en, this message translates to:
  /// **'This part of Babushka is still being built. It is planned for Sprint {sprint}.'**
  String notReadyBody(int sprint);

  /// No description provided for @whatItWillDo.
  ///
  /// In en, this message translates to:
  /// **'What it will do'**
  String get whatItWillDo;

  /// No description provided for @plannedLinkSenior.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your family member to link your accounts. They choose whether you see their health, location and alerts.'**
  String get plannedLinkSenior;

  /// No description provided for @plannedCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Tap once a day to tell your family you are OK. If you forget, they get a gentle reminder to check on you.'**
  String get plannedCheckIn;

  /// No description provided for @plannedMedicine.
  ///
  /// In en, this message translates to:
  /// **'See today\'s medicines, get a reminder at the right time, and tick each dose. Your caregiver can see if a dose was missed.'**
  String get plannedMedicine;

  /// No description provided for @plannedSos.
  ///
  /// In en, this message translates to:
  /// **'Alerts your caregivers straight away with your location, and gives you big buttons to call them or 999.'**
  String get plannedSos;

  /// No description provided for @plannedLearn.
  ///
  /// In en, this message translates to:
  /// **'Short, simple lessons on using your phone, WhatsApp and online banking, and on spotting scams.'**
  String get plannedLearn;

  /// No description provided for @plannedScamCheck.
  ///
  /// In en, this message translates to:
  /// **'Paste a message you are unsure about. Babushka explains whether it looks like a scam and what to do next.'**
  String get plannedScamCheck;

  /// No description provided for @plannedCompanion.
  ///
  /// In en, this message translates to:
  /// **'A friendly AI to chat with when you feel lonely. It does not give medical advice.'**
  String get plannedCompanion;

  /// No description provided for @plannedFamilyChat.
  ///
  /// In en, this message translates to:
  /// **'Send messages to your family, and join friendly groups with other Babushka members.'**
  String get plannedFamilyChat;

  /// No description provided for @plannedAdminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Platform statistics calculated from real usage: active users, lessons completed, alerts raised.'**
  String get plannedAdminDashboard;

  /// No description provided for @plannedAdminUsers.
  ///
  /// In en, this message translates to:
  /// **'Find, edit and suspend senior, caregiver and admin accounts, and see who is linked to whom.'**
  String get plannedAdminUsers;

  /// No description provided for @plannedAdminCourses.
  ///
  /// In en, this message translates to:
  /// **'Write, translate and publish courses, lessons and quizzes.'**
  String get plannedAdminCourses;

  /// No description provided for @plannedAdminModeration.
  ///
  /// In en, this message translates to:
  /// **'Review reported messages and AI conversations flagged by the safety checks.'**
  String get plannedAdminModeration;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @seniorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to do?'**
  String get seniorSubtitle;

  /// No description provided for @tileMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'Today\'s medicines and reminders'**
  String get tileMedicineHint;

  /// No description provided for @tileLearnHint.
  ///
  /// In en, this message translates to:
  /// **'Short lessons on using your phone'**
  String get tileLearnHint;

  /// No description provided for @tileChatHint.
  ///
  /// In en, this message translates to:
  /// **'Send messages to your family'**
  String get tileChatHint;

  /// No description provided for @tileCompanionHint.
  ///
  /// In en, this message translates to:
  /// **'A friendly chat when you feel lonely'**
  String get tileCompanionHint;

  /// No description provided for @welcomeSeniorHint.
  ///
  /// In en, this message translates to:
  /// **'Use Babushka for yourself'**
  String get welcomeSeniorHint;

  /// No description provided for @welcomeCaregiverHint.
  ///
  /// In en, this message translates to:
  /// **'Help a parent or relative stay safe'**
  String get welcomeCaregiverHint;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewTitle;

  /// No description provided for @caregiverStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'How linking works'**
  String get caregiverStepsTitle;

  /// No description provided for @caregiverSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Your family member opens Babushka.\n2. They show you their 6-digit code.\n3. You enter the code here.'**
  String get caregiverSteps;

  /// No description provided for @colours.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get colours;

  /// No description provided for @standardColours.
  ///
  /// In en, this message translates to:
  /// **'Standard colours'**
  String get standardColours;

  /// No description provided for @standardColoursHint.
  ///
  /// In en, this message translates to:
  /// **'Softer colours and lighter borders'**
  String get standardColoursHint;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @plannedReminders.
  ///
  /// In en, this message translates to:
  /// **'See today\'s reminders in one place: medicine times and your daily \"I\'m OK\" check-in.'**
  String get plannedReminders;

  /// No description provided for @welcomeLead.
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get welcomeLead;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get navMedicine;

  /// No description provided for @navAiFriend.
  ///
  /// In en, this message translates to:
  /// **'AI friend'**
  String get navAiFriend;

  /// No description provided for @seniorNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get seniorNavLabel;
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
      <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ms':
      return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
