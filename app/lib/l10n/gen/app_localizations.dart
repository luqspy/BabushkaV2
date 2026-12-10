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
  /// **'Preview mode: this build has no server, so you can look around each role without an account. Signing in needs the server (see docs/SETUP.md).'**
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
  /// **'1. Your family member opens Babushka and taps \"My family\".\n2. They show you their 6-digit code or QR code.\n3. You type the code here, or scan the QR code.'**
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

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @whoIsAccountFor.
  ///
  /// In en, this message translates to:
  /// **'Who is this account for?'**
  String get whoIsAccountFor;

  /// No description provided for @accountForMe.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get accountForMe;

  /// No description provided for @accountForMeHint.
  ///
  /// In en, this message translates to:
  /// **'I want help with my phone, medicine and family'**
  String get accountForMeHint;

  /// No description provided for @accountForCaregiver.
  ///
  /// In en, this message translates to:
  /// **'I look after someone'**
  String get accountForCaregiver;

  /// No description provided for @accountForCaregiverHint.
  ///
  /// In en, this message translates to:
  /// **'I want to help a parent or relative'**
  String get accountForCaregiverHint;

  /// No description provided for @askName.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get askName;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Siti'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please type your name'**
  String get nameRequired;

  /// No description provided for @askPhone.
  ///
  /// In en, this message translates to:
  /// **'What is your mobile number?'**
  String get askPhone;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 012-345 6789'**
  String get phoneHint;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'That is not a Malaysian mobile number. It should start with 01 and have 10 or 11 digits.'**
  String get phoneInvalid;

  /// No description provided for @useEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get useEmailInstead;

  /// No description provided for @usePhoneInstead.
  ///
  /// In en, this message translates to:
  /// **'Use mobile number instead'**
  String get usePhoneInstead;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send me a code'**
  String get sendCode;

  /// No description provided for @sending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sending;

  /// No description provided for @askCode.
  ///
  /// In en, this message translates to:
  /// **'Type the 6-digit code'**
  String get askCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code by SMS to {phone}.'**
  String codeSentTo(String phone);

  /// No description provided for @codeNeverShare.
  ///
  /// In en, this message translates to:
  /// **'Never share this code with anyone. Babushka will never ask for it by phone.'**
  String get codeNeverShare;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// No description provided for @codeResent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way.'**
  String get codeResent;

  /// No description provided for @smsDemoTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo: SMS is not connected'**
  String get smsDemoTitle;

  /// No description provided for @smsDemoBody.
  ///
  /// In en, this message translates to:
  /// **'No text message is sent. Sign in with 012-000 0001 (senior) or 012-000 0002 (caregiver), or try signing up with 012-000 0003. The code is always 123456.'**
  String get smsDemoBody;

  /// No description provided for @askEmail.
  ///
  /// In en, this message translates to:
  /// **'What is your email?'**
  String get askEmail;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please check the email address'**
  String get emailInvalid;

  /// No description provided for @askNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get askNewPassword;

  /// No description provided for @askPassword.
  ///
  /// In en, this message translates to:
  /// **'Type your password'**
  String get askPassword;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordRule;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Please use at least 8 characters'**
  String get passwordTooShort;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @errWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The email or password is not right. Please try again.'**
  String get errWrongPassword;

  /// No description provided for @errNoAccount.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find an account. Check the details, or create an account.'**
  String get errNoAccount;

  /// No description provided for @errAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'An account already uses this. Try signing in instead.'**
  String get errAlreadyRegistered;

  /// No description provided for @errWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code is not right or has expired. Check the SMS, or send a new code.'**
  String get errWrongCode;

  /// No description provided for @errSmsNotSent.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the SMS. Please try again later.'**
  String get errSmsNotSent;

  /// No description provided for @errSmsNotSentDemo.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send the SMS: this demo has no SMS service, so only the demo numbers work.'**
  String get errSmsNotSentDemo;

  /// No description provided for @errPairingInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. It may have expired or been used. Ask your family member for a new one.'**
  String get errPairingInvalid;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait an hour, then try again.'**
  String get errTooManyAttempts;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please choose a stronger password: at least 8 characters and not a common word.'**
  String get errWeakPassword;

  /// No description provided for @errOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your Wi-Fi or mobile data, then try again.'**
  String get errOffline;

  /// No description provided for @errUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errUnknown;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Opening Babushka…'**
  String get starting;

  /// No description provided for @startingError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t open your account.'**
  String get startingError;

  /// No description provided for @consentLead.
  ///
  /// In en, this message translates to:
  /// **'Before you start'**
  String get consentLead;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Your privacy'**
  String get consentTitle;

  /// No description provided for @consentPoint1.
  ///
  /// In en, this message translates to:
  /// **'Your information is kept safe and used only to run Babushka.'**
  String get consentPoint1;

  /// No description provided for @consentPoint2.
  ///
  /// In en, this message translates to:
  /// **'Family members see only what you allow. You can change this any time.'**
  String get consentPoint2;

  /// No description provided for @consentPoint3.
  ///
  /// In en, this message translates to:
  /// **'We never sell your information or use it to train AI.'**
  String get consentPoint3;

  /// No description provided for @consentReadMore.
  ///
  /// In en, this message translates to:
  /// **'Read the full notice'**
  String get consentReadMore;

  /// No description provided for @consentHideFull.
  ///
  /// In en, this message translates to:
  /// **'Hide the full notice'**
  String get consentHideFull;

  /// No description provided for @consentFull.
  ///
  /// In en, this message translates to:
  /// **'This notice follows Malaysia\'s Personal Data Protection Act 2010.\n\nWhat we keep: your name, phone number or email, your settings, and what you choose to add later, such as medicines, check-ins and messages.\n\nWhy: to run Babushka for you and the family members you link.\n\nWho sees it: you, the family members you link (only what you allow), and Babushka administrators when they need to keep the service safe.\n\nYour rights: you can see and correct your information, change what family can see, or stop using Babushka at any time.'**
  String get consentFull;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get agree;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @consentDeclined.
  ///
  /// In en, this message translates to:
  /// **'You have not agreed, so you are signed out. You can come back any time.'**
  String get consentDeclined;

  /// No description provided for @myFamily.
  ///
  /// In en, this message translates to:
  /// **'My family'**
  String get myFamily;

  /// No description provided for @myFamilyHint.
  ///
  /// In en, this message translates to:
  /// **'Show your code so family can link'**
  String get myFamilyHint;

  /// No description provided for @yourCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get yourCode;

  /// No description provided for @codeHowTo.
  ///
  /// In en, this message translates to:
  /// **'Ask your family member to open Babushka, tap \"Link a family member\" and type this code.'**
  String get codeHowTo;

  /// No description provided for @codeValidFor.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Valid for 1 more minute} other{Valid for {minutes} more minutes}}'**
  String codeValidFor(int minutes);

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get codeExpired;

  /// No description provided for @newCode.
  ///
  /// In en, this message translates to:
  /// **'Get a new code'**
  String get newCode;

  /// No description provided for @shareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share by WhatsApp'**
  String get shareWhatsApp;

  /// No description provided for @whatsAppMessage.
  ///
  /// In en, this message translates to:
  /// **'My Babushka code is {code}. Open Babushka, tap \"Link a family member\" and type it in. It works for 15 minutes.'**
  String whatsAppMessage(String code);

  /// No description provided for @qrLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code for {code}'**
  String qrLabel(String code);

  /// No description provided for @linkedFamily.
  ///
  /// In en, this message translates to:
  /// **'Linked family'**
  String get linkedFamily;

  /// No description provided for @noFamilyYet.
  ///
  /// In en, this message translates to:
  /// **'No one is linked yet.'**
  String get noFamilyYet;

  /// No description provided for @whatTheySee.
  ///
  /// In en, this message translates to:
  /// **'What {name} can see'**
  String whatTheySee(String name);

  /// No description provided for @tapToChange.
  ///
  /// In en, this message translates to:
  /// **'Tap to change what they can see'**
  String get tapToChange;

  /// No description provided for @permHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get permHealth;

  /// No description provided for @permHealthDesc.
  ///
  /// In en, this message translates to:
  /// **'Your medicines, whether you took them, and your daily \"I\'m OK\".'**
  String get permHealthDesc;

  /// No description provided for @permLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get permLocation;

  /// No description provided for @permLocationDesc.
  ///
  /// In en, this message translates to:
  /// **'Where you are, and a message when you leave a safe place. Off until you turn it on.'**
  String get permLocationDesc;

  /// No description provided for @permAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get permAlerts;

  /// No description provided for @permAlertsDesc.
  ///
  /// In en, this message translates to:
  /// **'A message when you press SOS or miss your daily check-in.'**
  String get permAlertsDesc;

  /// No description provided for @permOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get permOn;

  /// No description provided for @permOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get permOff;

  /// No description provided for @permSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get permSaved;

  /// No description provided for @removePerson.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removePerson(String name);

  /// No description provided for @removePersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String removePersonTitle(String name);

  /// No description provided for @removePersonBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer see anything about you. You can link again later with a new code.'**
  String removePersonBody(String name);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @linkAnother.
  ///
  /// In en, this message translates to:
  /// **'Link another family member'**
  String get linkAnother;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Type their code'**
  String get enterCodeTitle;

  /// No description provided for @enterCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask your family member to open Babushka and tap \"My family\". Their 6-digit code is on that screen.'**
  String get enterCodeHelp;

  /// No description provided for @relationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'How are you related? (optional)'**
  String get relationshipLabel;

  /// No description provided for @relationshipHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Daughter'**
  String get relationshipHint;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @linking.
  ///
  /// In en, this message translates to:
  /// **'Linking…'**
  String get linking;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan their QR code'**
  String get scanQr;

  /// No description provided for @scanQrHelp.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR code on their screen.'**
  String get scanQrHelp;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available. Please type the code instead.'**
  String get cameraUnavailable;

  /// No description provided for @linkedTo.
  ///
  /// In en, this message translates to:
  /// **'You are now linked to {name}'**
  String linkedTo(String name);

  /// No description provided for @linkedToBody.
  ///
  /// In en, this message translates to:
  /// **'{name} decides what you can see. You will find them on your home screen.'**
  String linkedToBody(String name);

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @sharesWithYou.
  ///
  /// In en, this message translates to:
  /// **'What {name} shares with you'**
  String sharesWithYou(String name);

  /// No description provided for @callPerson.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callPerson(String name);

  /// No description provided for @seniorDetailPlanned.
  ///
  /// In en, this message translates to:
  /// **'Their medicines, daily check-ins and SOS alerts will appear here in Sprint 2.'**
  String get seniorDetailPlanned;

  /// No description provided for @removeLinkWith.
  ///
  /// In en, this message translates to:
  /// **'Remove link with {name}'**
  String removeLinkWith(String name);

  /// No description provided for @removeLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the link with {name}?'**
  String removeLinkTitle(String name);

  /// No description provided for @removeLinkBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer see anything about {name}. They can link you again with a new code.'**
  String removeLinkBody(String name);

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @needsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs an account'**
  String get needsAccountTitle;

  /// No description provided for @needsAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Linking family members needs a signed-in account. This preview is not connected to the server.'**
  String get needsAccountBody;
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
