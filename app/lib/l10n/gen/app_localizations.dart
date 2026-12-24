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
  /// **'Messages'**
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
  /// **'Chat with family and friends'**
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
  /// **'This needs a signed-in account. This preview is not connected to the server, so it cannot save anything.'**
  String get needsAccountBody;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @savedFamilySees.
  ///
  /// In en, this message translates to:
  /// **'Saved. {names} can see it.'**
  String savedFamilySees(String names);

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'You can skip this.'**
  String get optional;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @statusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load today\'s news. Open to try again.'**
  String get statusUnavailable;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @onlySomeDays.
  ///
  /// In en, this message translates to:
  /// **'Only on some days'**
  String get onlySomeDays;

  /// No description provided for @checkInAsk.
  ///
  /// In en, this message translates to:
  /// **'Tap the button to let {names} know you are fine today.'**
  String checkInAsk(String names);

  /// No description provided for @checkInAskNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Tap the button once a day to say you are fine. Link a family member in My family so someone can see it.'**
  String get checkInAskNoFamily;

  /// No description provided for @checkInThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you, {name}'**
  String checkInThanks(String name);

  /// No description provided for @checkInThanksPlain.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get checkInThanksPlain;

  /// No description provided for @checkInDoneFamily.
  ///
  /// In en, this message translates to:
  /// **'{names} can see that you are OK today.'**
  String checkInDoneFamily(String names);

  /// No description provided for @checkInDoneNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Your check-in is saved. No family member is linked to see it yet.'**
  String get checkInDoneNoFamily;

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in at {time}'**
  String checkedInAt(String time);

  /// No description provided for @checkInDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Done at {time}. Thank you.'**
  String checkInDoneHint(String time);

  /// No description provided for @moodQuestion.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get moodQuestion;

  /// No description provided for @moodVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get moodVeryGood;

  /// No description provided for @moodGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get moodGood;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodNotGood.
  ///
  /// In en, this message translates to:
  /// **'Not so good'**
  String get moodNotGood;

  /// No description provided for @moodBad.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get moodBad;

  /// No description provided for @checkInNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Anything to tell your family?'**
  String get checkInNoteLabel;

  /// No description provided for @checkInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'For example: My knee hurts a little today'**
  String get checkInNoteHint;

  /// No description provided for @checkInSection.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get checkInSection;

  /// No description provided for @checkInWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not checked in yet. Expected by {time}.'**
  String checkInWaiting(String time);

  /// No description provided for @checkInMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed today\'s check-in (due by {time})'**
  String checkInMissed(String time);

  /// No description provided for @checkInMissedHelp.
  ///
  /// In en, this message translates to:
  /// **'It may be nothing, but it is worth giving {name} a call.'**
  String checkInMissedHelp(String name);

  /// No description provided for @checkInNotShared.
  ///
  /// In en, this message translates to:
  /// **'Check-ins are not shared with you'**
  String get checkInNotShared;

  /// No description provided for @checkInDueBy.
  ///
  /// In en, this message translates to:
  /// **'Expected each day by {time}'**
  String checkInDueBy(String time);

  /// No description provided for @changeCheckInTime.
  ///
  /// In en, this message translates to:
  /// **'Change check-in time'**
  String get changeCheckInTime;

  /// No description provided for @checkInTimePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Expect the check-in by'**
  String get checkInTimePickerTitle;

  /// No description provided for @moodToday.
  ///
  /// In en, this message translates to:
  /// **'Feeling: {mood}'**
  String moodToday(String mood);

  /// No description provided for @noteToday.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String noteToday(String note);

  /// No description provided for @notSharedAlerts.
  ///
  /// In en, this message translates to:
  /// **'{name} has not turned on alerts for you, so check-ins and SOS alerts are not shown.'**
  String notSharedAlerts(String name);

  /// No description provided for @notSharedHealth.
  ///
  /// In en, this message translates to:
  /// **'{name} has not shared health with you, so medicines are not shown.'**
  String notSharedHealth(String name);

  /// No description provided for @myMedicines.
  ///
  /// In en, this message translates to:
  /// **'My medicines'**
  String get myMedicines;

  /// No description provided for @theirMedicines.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s medicines'**
  String theirMedicines(String name);

  /// No description provided for @medicineSection.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicineSection;

  /// No description provided for @noMedicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet'**
  String get noMedicinesTitle;

  /// No description provided for @noMedicinesBody.
  ///
  /// In en, this message translates to:
  /// **'Add your medicines so Babushka can remind you at the right time. A family member can also add them for you.'**
  String get noMedicinesBody;

  /// No description provided for @noMedicinesTheirs.
  ///
  /// In en, this message translates to:
  /// **'No medicines added for {name} yet. You can add them here.'**
  String noMedicinesTheirs(String name);

  /// No description provided for @noDosesToday.
  ///
  /// In en, this message translates to:
  /// **'No medicine to take today.'**
  String get noDosesToday;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get addMedicine;

  /// No description provided for @changeMedicine.
  ///
  /// In en, this message translates to:
  /// **'Change medicine'**
  String get changeMedicine;

  /// No description provided for @changeMyMedicines.
  ///
  /// In en, this message translates to:
  /// **'Add or change my medicines'**
  String get changeMyMedicines;

  /// No description provided for @manageMedicines.
  ///
  /// In en, this message translates to:
  /// **'Add or change medicines'**
  String get manageMedicines;

  /// No description provided for @iTookIt.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get iTookIt;

  /// No description provided for @doseTakenAt.
  ///
  /// In en, this message translates to:
  /// **'Taken at {time}'**
  String doseTakenAt(String time);

  /// No description provided for @doseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Not yet time'**
  String get doseUpcoming;

  /// No description provided for @doseLate.
  ///
  /// In en, this message translates to:
  /// **'Not taken yet'**
  String get doseLate;

  /// No description provided for @doseMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseMissed;

  /// No description provided for @doseOpensAt.
  ///
  /// In en, this message translates to:
  /// **'You can mark it from {time}'**
  String doseOpensAt(String time);

  /// No description provided for @doseOpenUntil.
  ///
  /// In en, this message translates to:
  /// **'You can mark it until {time}'**
  String doseOpenUntil(String time);

  /// No description provided for @doseClosedAt.
  ///
  /// In en, this message translates to:
  /// **'Too late to mark it. The time ended at {time}'**
  String doseClosedAt(String time);

  /// No description provided for @pillOfColour.
  ///
  /// In en, this message translates to:
  /// **'{colour} pill'**
  String pillOfColour(String colour);

  /// No description provided for @pillWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get pillWhite;

  /// No description provided for @pillYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get pillYellow;

  /// No description provided for @pillOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get pillOrange;

  /// No description provided for @pillPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get pillPink;

  /// No description provided for @pillRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get pillRed;

  /// No description provided for @pillBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get pillBlue;

  /// No description provided for @pillGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get pillGreen;

  /// No description provided for @pillBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get pillBrown;

  /// No description provided for @pillPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get pillPurple;

  /// No description provided for @pillLookLabel.
  ///
  /// In en, this message translates to:
  /// **'Which looks most like your pill?'**
  String get pillLookLabel;

  /// No description provided for @pillLookHint.
  ///
  /// In en, this message translates to:
  /// **'The pictures show the shape and colour only, not your exact medicine.'**
  String get pillLookHint;

  /// No description provided for @pillLookNone.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get pillLookNone;

  /// No description provided for @chosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get chosen;

  /// No description provided for @pillLookWhiteLong.
  ///
  /// In en, this message translates to:
  /// **'White long pill'**
  String get pillLookWhiteLong;

  /// No description provided for @pillLookWhiteRound.
  ///
  /// In en, this message translates to:
  /// **'White round pill'**
  String get pillLookWhiteRound;

  /// No description provided for @pillLookWhiteOval.
  ///
  /// In en, this message translates to:
  /// **'White oval pill'**
  String get pillLookWhiteOval;

  /// No description provided for @pillLookWhiteHexagon.
  ///
  /// In en, this message translates to:
  /// **'White six-sided pill'**
  String get pillLookWhiteHexagon;

  /// No description provided for @pillLookYellowRound.
  ///
  /// In en, this message translates to:
  /// **'Yellow round pill'**
  String get pillLookYellowRound;

  /// No description provided for @pillLookYellowOval.
  ///
  /// In en, this message translates to:
  /// **'Yellow oval pill'**
  String get pillLookYellowOval;

  /// No description provided for @pillLookPinkRound.
  ///
  /// In en, this message translates to:
  /// **'Pink round pill'**
  String get pillLookPinkRound;

  /// No description provided for @pillLookRedRound.
  ///
  /// In en, this message translates to:
  /// **'Red round pill'**
  String get pillLookRedRound;

  /// No description provided for @pillLookOrangeRound.
  ///
  /// In en, this message translates to:
  /// **'Orange round pill'**
  String get pillLookOrangeRound;

  /// No description provided for @pillLookBlueLong.
  ///
  /// In en, this message translates to:
  /// **'Blue long pill'**
  String get pillLookBlueLong;

  /// No description provided for @pillLookGreenLong.
  ///
  /// In en, this message translates to:
  /// **'Green long pill'**
  String get pillLookGreenLong;

  /// No description provided for @pillLookPurpleOval.
  ///
  /// In en, this message translates to:
  /// **'Purple oval pill'**
  String get pillLookPurpleOval;

  /// No description provided for @pillLookBrownRound.
  ///
  /// In en, this message translates to:
  /// **'Brown round pill'**
  String get pillLookBrownRound;

  /// No description provided for @pillLookRedYellowCapsule.
  ///
  /// In en, this message translates to:
  /// **'Red and yellow capsule'**
  String get pillLookRedYellowCapsule;

  /// No description provided for @medicineNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineNameLabel;

  /// No description provided for @medicineNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Metformin'**
  String get medicineNameHint;

  /// No description provided for @medicineNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write the medicine\'s name.'**
  String get medicineNameRequired;

  /// No description provided for @medicineDoseLabel.
  ///
  /// In en, this message translates to:
  /// **'How much (you can skip this)'**
  String get medicineDoseLabel;

  /// No description provided for @medicineDoseHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 500 mg, or 1 tablet'**
  String get medicineDoseHint;

  /// No description provided for @medicineTimesLabel.
  ///
  /// In en, this message translates to:
  /// **'What time?'**
  String get medicineTimesLabel;

  /// No description provided for @medicineTimesHint.
  ///
  /// In en, this message translates to:
  /// **'The phone reminds you at each time.'**
  String get medicineTimesHint;

  /// No description provided for @medicineTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one time.'**
  String get medicineTimeRequired;

  /// No description provided for @medicineDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'Which days?'**
  String get medicineDaysLabel;

  /// No description provided for @medicineDaysRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose at least one day.'**
  String get medicineDaysRequired;

  /// No description provided for @medicineNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'How to take it (you can skip this)'**
  String get medicineNotesLabel;

  /// No description provided for @medicineNotesHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Take with food'**
  String get medicineNotesHint;

  /// No description provided for @medicineNotFound.
  ///
  /// In en, this message translates to:
  /// **'This medicine has been stopped or removed.'**
  String get medicineNotFound;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get addTime;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String timeLabel(String time);

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change {time}'**
  String changeTime(String time);

  /// No description provided for @removeTime.
  ///
  /// In en, this message translates to:
  /// **'Remove {time}'**
  String removeTime(String time);

  /// No description provided for @stopMedicine.
  ///
  /// In en, this message translates to:
  /// **'Stop this medicine'**
  String get stopMedicine;

  /// No description provided for @stopMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'Stopped taking it? Stop it here. Past doses stay in the history.'**
  String get stopMedicineHint;

  /// No description provided for @stopMedicineTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}?'**
  String stopMedicineTitle(String name);

  /// No description provided for @stopMedicineBody.
  ///
  /// In en, this message translates to:
  /// **'There will be no more reminders for it. Past doses stay in the history.'**
  String get stopMedicineBody;

  /// No description provided for @keepMedicine.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepMedicine;

  /// No description provided for @adherenceWeek.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{taken} of 1 dose taken in the last 7 days} other{{taken} of {total} doses taken in the last 7 days}}'**
  String adherenceWeek(int taken, int total);

  /// No description provided for @adherenceNone.
  ///
  /// In en, this message translates to:
  /// **'No doses to count yet this week.'**
  String get adherenceNone;

  /// No description provided for @reminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders'**
  String get reminderChannel;

  /// No description provided for @alertChannel.
  ///
  /// In en, this message translates to:
  /// **'SOS alerts'**
  String get alertChannel;

  /// No description provided for @reminderTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get reminderTaken;

  /// No description provided for @reminderSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 10 min'**
  String get reminderSnooze;

  /// No description provided for @reminderBodyDefault.
  ///
  /// In en, this message translates to:
  /// **'Time for your medicine'**
  String get reminderBodyDefault;

  /// No description provided for @reminderTimes.
  ///
  /// In en, this message translates to:
  /// **'When your phone will remind you'**
  String get reminderTimes;

  /// No description provided for @remindersOnTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are on'**
  String get remindersOnTitle;

  /// No description provided for @remindersOnBody.
  ///
  /// In en, this message translates to:
  /// **'Your phone will ring at each medicine time, even when Babushka is closed.'**
  String get remindersOnBody;

  /// No description provided for @remindersOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off'**
  String get remindersOffTitle;

  /// No description provided for @remindersOffBody.
  ///
  /// In en, this message translates to:
  /// **'Turn them on so your phone rings when it is time for your medicine.'**
  String get remindersOffBody;

  /// No description provided for @remindersWhy.
  ///
  /// In en, this message translates to:
  /// **'Babushka needs your permission to ring at medicine times. Your phone will ask you next. Tap Allow.'**
  String get remindersWhy;

  /// No description provided for @remindersDenied.
  ///
  /// In en, this message translates to:
  /// **'Your phone did not allow reminders. You can turn them on in your phone\'s Settings, under Notifications, then Babushka.'**
  String get remindersDenied;

  /// No description provided for @remindersWebTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders ring on the phone app'**
  String get remindersWebTitle;

  /// No description provided for @remindersWebBody.
  ///
  /// In en, this message translates to:
  /// **'This web version of Babushka cannot ring. Install Babushka on your phone to get medicine reminders.'**
  String get remindersWebBody;

  /// No description provided for @turnOnReminders.
  ///
  /// In en, this message translates to:
  /// **'Turn on reminders'**
  String get turnOnReminders;

  /// No description provided for @sendTestReminder.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get sendTestReminder;

  /// No description provided for @testReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'This is a test reminder'**
  String get testReminderTitle;

  /// No description provided for @testReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Your medicine reminders will look like this.'**
  String get testReminderBody;

  /// No description provided for @testReminderSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Look at the top of your screen.'**
  String get testReminderSent;

  /// No description provided for @sosCountdown.
  ///
  /// In en, this message translates to:
  /// **'Alerting {names} in {seconds}…'**
  String sosCountdown(String names, int seconds);

  /// No description provided for @sosCountdownNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Sending your SOS in {seconds}…'**
  String sosCountdownNoFamily(int seconds);

  /// No description provided for @sosCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel, I\'m OK'**
  String get sosCancel;

  /// No description provided for @sosSending.
  ///
  /// In en, this message translates to:
  /// **'Sending your alert…'**
  String get sosSending;

  /// No description provided for @sosFailed.
  ///
  /// In en, this message translates to:
  /// **'Your alert could not be sent. Try again, or call 999 now.'**
  String get sosFailed;

  /// No description provided for @sosActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is on'**
  String get sosActiveTitle;

  /// No description provided for @sosSentTo.
  ///
  /// In en, this message translates to:
  /// **'{names} has been alerted'**
  String sosSentTo(String names);

  /// No description provided for @sosSentNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is saved'**
  String get sosSentNoFamily;

  /// No description provided for @sosSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent at {time}.'**
  String sosSentAt(String time);

  /// No description provided for @sosSeenInApp.
  ///
  /// In en, this message translates to:
  /// **'They see it in their Babushka app. Call them or 999 below.'**
  String get sosSeenInApp;

  /// No description provided for @sosNoFamilyBody.
  ///
  /// In en, this message translates to:
  /// **'No family member gets your alerts yet. If you need help now, call 999.'**
  String get sosNoFamilyBody;

  /// No description provided for @callEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call 999 (emergency)'**
  String get callEmergency;

  /// No description provided for @sosImSafe.
  ///
  /// In en, this message translates to:
  /// **'I\'m safe now'**
  String get sosImSafe;

  /// No description provided for @sosKeepOn.
  ///
  /// In en, this message translates to:
  /// **'Keep SOS on'**
  String get sosKeepOn;

  /// No description provided for @sosEndTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you safe now?'**
  String get sosEndTitle;

  /// No description provided for @sosEndBody.
  ///
  /// In en, this message translates to:
  /// **'This ends the SOS and tells your family you are safe.'**
  String get sosEndBody;

  /// No description provided for @sosEndedTitle.
  ///
  /// In en, this message translates to:
  /// **'Glad you are safe'**
  String get sosEndedTitle;

  /// No description provided for @sosEndedBody.
  ///
  /// In en, this message translates to:
  /// **'Your SOS has ended. {names} can see that you are safe.'**
  String sosEndedBody(String names);

  /// No description provided for @sosEndedBodyNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Your SOS has ended.'**
  String get sosEndedBodyNoFamily;

  /// No description provided for @sosOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is on'**
  String get sosOpenTitle;

  /// No description provided for @sosOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Open to call for help or to say you are safe'**
  String get sosOpenHint;

  /// No description provided for @sosAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} pressed SOS'**
  String sosAlertTitle(String name);

  /// No description provided for @sosAlertBody.
  ///
  /// In en, this message translates to:
  /// **'At {time}. Call now to check on them.'**
  String sosAlertBody(String time);

  /// No description provided for @sosPressedAt.
  ///
  /// In en, this message translates to:
  /// **'Pressed SOS at {time}'**
  String sosPressedAt(String time);

  /// No description provided for @sosResolve.
  ///
  /// In en, this message translates to:
  /// **'Mark as dealt with'**
  String get sosResolve;

  /// No description provided for @sosResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Has {name} been helped?'**
  String sosResolveTitle(String name);

  /// No description provided for @sosResolveBody.
  ///
  /// In en, this message translates to:
  /// **'This ends the SOS for everyone. Only do this once you know {name} is safe.'**
  String sosResolveBody(String name);

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @onlyYouSeeLocation.
  ///
  /// In en, this message translates to:
  /// **'Only you can see where you are'**
  String get onlyYouSeeLocation;

  /// No description provided for @onlyYouSeeLocationBody.
  ///
  /// In en, this message translates to:
  /// **'Your family cannot see your location. If you like, you can share it with them below.'**
  String get onlyYouSeeLocationBody;

  /// No description provided for @familySeesLocation.
  ///
  /// In en, this message translates to:
  /// **'{names} can see where you are'**
  String familySeesLocation(String names);

  /// No description provided for @familySeesLocationBody.
  ///
  /// In en, this message translates to:
  /// **'They are told when you arrive at or leave a safe place, and they can see you on a map. You can stop this at any time.'**
  String get familySeesLocationBody;

  /// No description provided for @chooseWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Choose who can see it'**
  String get chooseWhoSees;

  /// No description provided for @changeWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Change who can see it'**
  String get changeWhoSees;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing with everyone'**
  String get stopSharing;

  /// No description provided for @stopSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing your location?'**
  String get stopSharingTitle;

  /// No description provided for @stopSharingBody.
  ///
  /// In en, this message translates to:
  /// **'{names} will no longer see where you are, and will not be told when you arrive at or leave a safe place.'**
  String stopSharingBody(String names);

  /// No description provided for @sharingOnWaiting.
  ///
  /// In en, this message translates to:
  /// **'Sharing is on. Finding your location…'**
  String get sharingOnWaiting;

  /// No description provided for @sharingOnSent.
  ///
  /// In en, this message translates to:
  /// **'Sharing is on. Last sent {ago}.'**
  String sharingOnSent(String ago);

  /// No description provided for @sharingBackgroundNote.
  ///
  /// In en, this message translates to:
  /// **'While sharing, your phone shows a small notice at the top saying so.'**
  String get sharingBackgroundNote;

  /// No description provided for @sharingBrowserNote.
  ///
  /// In en, this message translates to:
  /// **'In a web browser, your location is only sent while this page is open.'**
  String get sharingBrowserNote;

  /// No description provided for @phoneNotSharingTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone is not sharing yet'**
  String get phoneNotSharingTitle;

  /// No description provided for @phoneNotSharingBody.
  ///
  /// In en, this message translates to:
  /// **'You turned on Location for {name}, but this phone has not let Babushka use your location yet.'**
  String phoneNotSharingBody(String name);

  /// No description provided for @allowLocationWhy.
  ///
  /// In en, this message translates to:
  /// **'Your phone will ask if Babushka may use your location. Babushka uses it only to show your family where you are, and to add it to an SOS.'**
  String get allowLocationWhy;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow location'**
  String get allowLocation;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off for Babushka in your phone\'s settings. Open the settings, choose Location, then Allow.'**
  String get locationBlocked;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s location (GPS) is switched off. Turn it on in your phone\'s settings.'**
  String get locationServiceOff;

  /// No description provided for @openPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get openPhoneSettings;

  /// No description provided for @safePlaces.
  ///
  /// In en, this message translates to:
  /// **'Safe places'**
  String get safePlaces;

  /// No description provided for @safePlacesSeniorHint.
  ///
  /// In en, this message translates to:
  /// **'Your family is told when you arrive at or leave these places.'**
  String get safePlacesSeniorHint;

  /// No description provided for @noSafePlacesSenior.
  ///
  /// In en, this message translates to:
  /// **'No safe places yet. Your family can add them, such as your home or clinic.'**
  String get noSafePlacesSenior;

  /// No description provided for @sosSendsLocation.
  ///
  /// In en, this message translates to:
  /// **'When you press SOS, your location is sent with the alert, if your phone allows it.'**
  String get sosSendsLocation;

  /// No description provided for @sharingNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Babushka is sharing your location'**
  String get sharingNoticeTitle;

  /// No description provided for @sharingNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'{names} can see where you are. To stop, open My location.'**
  String sharingNoticeBody(String names);

  /// No description provided for @locationNotShared.
  ///
  /// In en, this message translates to:
  /// **'{name} does not share their location with you.'**
  String locationNotShared(String name);

  /// No description provided for @noLocationYet.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get noLocationYet;

  /// No description provided for @noLocationYetBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s phone has not sent a location yet. It sends one while Babushka is open and the phone allows location.'**
  String noLocationYetBody(String name);

  /// No description provided for @atZone.
  ///
  /// In en, this message translates to:
  /// **'At {zone}'**
  String atZone(String zone);

  /// No description provided for @distanceFromZone.
  ///
  /// In en, this message translates to:
  /// **'{distance} from {zone}'**
  String distanceFromZone(String distance, String zone);

  /// No description provided for @locationReceived.
  ///
  /// In en, this message translates to:
  /// **'Location received'**
  String get locationReceived;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {ago}.'**
  String lastSeen(String ago);

  /// No description provided for @batteryLevel.
  ///
  /// In en, this message translates to:
  /// **'Battery {pct}%.'**
  String batteryLevel(int pct);

  /// No description provided for @accurateTo.
  ///
  /// In en, this message translates to:
  /// **'Accurate to about {distance}.'**
  String accurateTo(String distance);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute ago} other{{minutes} minutes ago}}'**
  String minutesAgo(int minutes);

  /// No description provided for @todayAt.
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String todayAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'yesterday at {time}'**
  String yesterdayAt(String time);

  /// No description provided for @dayAt.
  ///
  /// In en, this message translates to:
  /// **'{day} at {time}'**
  String dayAt(String day, String time);

  /// No description provided for @metres.
  ///
  /// In en, this message translates to:
  /// **'{metres} m'**
  String metres(int metres);

  /// No description provided for @kilometres.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kilometres(String km);

  /// No description provided for @zoneSmall.
  ///
  /// In en, this message translates to:
  /// **'Small ({size})'**
  String zoneSmall(String size);

  /// No description provided for @zoneMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium ({size})'**
  String zoneMedium(String size);

  /// No description provided for @zoneLarge.
  ///
  /// In en, this message translates to:
  /// **'Large ({size})'**
  String zoneLarge(String size);

  /// No description provided for @zoneOwnShape.
  ///
  /// In en, this message translates to:
  /// **'Own shape'**
  String get zoneOwnShape;

  /// No description provided for @zoneShapeCircle.
  ///
  /// In en, this message translates to:
  /// **'A circle around one spot'**
  String get zoneShapeCircle;

  /// No description provided for @zoneShapeDrawn.
  ///
  /// In en, this message translates to:
  /// **'Draw my own shape'**
  String get zoneShapeDrawn;

  /// No description provided for @zoneShapeDrawnHint.
  ///
  /// In en, this message translates to:
  /// **'For a place that isn\'t round, like a housing area or a park.'**
  String get zoneShapeDrawnHint;

  /// No description provided for @drawShapeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map at each corner of the place, going around it in order. Use {min} to {max} corners.'**
  String drawShapeHint(int min, int max);

  /// No description provided for @noCornersYet.
  ///
  /// In en, this message translates to:
  /// **'No corners yet.'**
  String get noCornersYet;

  /// No description provided for @cornersSoFar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 corner so far} other{{count} corners so far}}'**
  String cornersSoFar(int count);

  /// No description provided for @undoLastCorner.
  ///
  /// In en, this message translates to:
  /// **'Undo last corner'**
  String get undoLastCorner;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @moveMapHint.
  ///
  /// In en, this message translates to:
  /// **'To draw somewhere else, move the map or use the buttons below.'**
  String get moveMapHint;

  /// No description provided for @tooManyCorners.
  ///
  /// In en, this message translates to:
  /// **'That\'s the most corners a place can have ({max}). Undo one to move it.'**
  String tooManyCorners(int max);

  /// No description provided for @cornersNeeded.
  ///
  /// In en, this message translates to:
  /// **'Tap at least {min} corners on the map.'**
  String cornersNeeded(int min);

  /// No description provided for @cornersCrossing.
  ///
  /// In en, this message translates to:
  /// **'Two sides cross. Undo the last corner, or start again and tap the corners in order around the place.'**
  String get cornersCrossing;

  /// No description provided for @shapeTooThin.
  ///
  /// In en, this message translates to:
  /// **'This shape is too thin. Make it at least about 50 m wide, so the phone\'s location can tell inside from outside.'**
  String get shapeTooThin;

  /// No description provided for @shapeTooBig.
  ///
  /// In en, this message translates to:
  /// **'This shape is too big. Keep every corner within 5 km of its middle.'**
  String get shapeTooBig;

  /// No description provided for @drawnShapeNeedsMap.
  ///
  /// In en, this message translates to:
  /// **'This place has its own shape, drawn on a map. The map isn\'t available here, so the shape stays as it is. You can still change the name or remove it.'**
  String get drawnShapeNeedsMap;

  /// No description provided for @zoneArrived.
  ///
  /// In en, this message translates to:
  /// **'{name} arrived at {zone} {when}'**
  String zoneArrived(String name, String zone, String when);

  /// No description provided for @zoneLeft.
  ///
  /// In en, this message translates to:
  /// **'{name} left {zone} {when}'**
  String zoneLeft(String name, String zone, String when);

  /// No description provided for @zoneArrivedHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to see them on the map.'**
  String get zoneArrivedHint;

  /// No description provided for @zoneLeftHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to see where they are now, or call them.'**
  String get zoneLeftHint;

  /// No description provided for @seeOnMap.
  ///
  /// In en, this message translates to:
  /// **'See on map'**
  String get seeOnMap;

  /// No description provided for @safePlacesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add safe places} =1{Safe places (1)} other{Safe places ({count})}}'**
  String safePlacesCount(int count);

  /// No description provided for @whereIs.
  ///
  /// In en, this message translates to:
  /// **'Where is {name}?'**
  String whereIs(String name);

  /// No description provided for @mapNotSetUpTitle.
  ///
  /// In en, this message translates to:
  /// **'No map in this version'**
  String get mapNotSetUpTitle;

  /// No description provided for @mapNotSetUpBody.
  ///
  /// In en, this message translates to:
  /// **'This copy of Babushka was built without a Google Maps key, so no map is drawn. Where they are is written below.'**
  String get mapNotSetUpBody;

  /// No description provided for @sosSentFromHere.
  ///
  /// In en, this message translates to:
  /// **'SOS sent at {time} from the red pin'**
  String sosSentFromHere(String time);

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get getDirections;

  /// No description provided for @noSafePlaces.
  ///
  /// In en, this message translates to:
  /// **'No safe places for {name} yet. Add their home, clinic or mosque, and you will be told when they arrive or leave.'**
  String noSafePlaces(String name);

  /// No description provided for @noSafePlacesTitle.
  ///
  /// In en, this message translates to:
  /// **'No safe places yet'**
  String get noSafePlacesTitle;

  /// No description provided for @changeSafePlaces.
  ///
  /// In en, this message translates to:
  /// **'Change safe places'**
  String get changeSafePlaces;

  /// No description provided for @recentMovements.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get recentMovements;

  /// No description provided for @noRecentMovements.
  ///
  /// In en, this message translates to:
  /// **'No arrivals or departures in the last 7 days.'**
  String get noRecentMovements;

  /// No description provided for @locationKeptFor.
  ///
  /// In en, this message translates to:
  /// **'Locations are deleted after 30 days.'**
  String get locationKeptFor;

  /// No description provided for @hereNow.
  ///
  /// In en, this message translates to:
  /// **'Here now'**
  String get hereNow;

  /// No description provided for @notHere.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get notHere;

  /// No description provided for @notKnownYet.
  ///
  /// In en, this message translates to:
  /// **'Not known yet'**
  String get notKnownYet;

  /// No description provided for @safePlacesFor.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s safe places'**
  String safePlacesFor(String name);

  /// No description provided for @safePlacesCaregiverHint.
  ///
  /// In en, this message translates to:
  /// **'You are told when {name} arrives at or leaves one of these places.'**
  String safePlacesCaregiverHint(String name);

  /// No description provided for @addSafePlace.
  ///
  /// In en, this message translates to:
  /// **'Add a safe place'**
  String get addSafePlace;

  /// No description provided for @changeSafePlace.
  ///
  /// In en, this message translates to:
  /// **'Change safe place'**
  String get changeSafePlace;

  /// No description provided for @zoneNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name of the place'**
  String get zoneNameLabel;

  /// No description provided for @zoneNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Home'**
  String get zoneNameHint;

  /// No description provided for @zoneNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please give the place a name.'**
  String get zoneNameRequired;

  /// No description provided for @zonePlaceRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose where the place is, using one of the buttons above.'**
  String get zonePlaceRequired;

  /// No description provided for @whereIsIt.
  ///
  /// In en, this message translates to:
  /// **'Where is it?'**
  String get whereIsIt;

  /// No description provided for @noPlaceChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen yet.'**
  String get noPlaceChosen;

  /// No description provided for @placeSavedBefore.
  ///
  /// In en, this message translates to:
  /// **'Where it was saved'**
  String get placeSavedBefore;

  /// No description provided for @placeFromMap.
  ///
  /// In en, this message translates to:
  /// **'Where you tapped on the map'**
  String get placeFromMap;

  /// No description provided for @placeFromMyPosition.
  ///
  /// In en, this message translates to:
  /// **'Where you are now'**
  String get placeFromMyPosition;

  /// No description provided for @placeFromSenior.
  ///
  /// In en, this message translates to:
  /// **'Where {name} was last seen'**
  String placeFromSenior(String name);

  /// No description provided for @useSeniorPosition.
  ///
  /// In en, this message translates to:
  /// **'Use where {name} is'**
  String useSeniorPosition(String name);

  /// No description provided for @useMyPosition.
  ///
  /// In en, this message translates to:
  /// **'Use where I am now'**
  String get useMyPosition;

  /// No description provided for @cannotUseMyPosition.
  ///
  /// In en, this message translates to:
  /// **'Your phone has not allowed Babushka to use your location. Use another way below.'**
  String get cannotUseMyPosition;

  /// No description provided for @cannotFindMyPosition.
  ///
  /// In en, this message translates to:
  /// **'Could not find where you are. Try again outside, or use another way.'**
  String get cannotFindMyPosition;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Or type an address'**
  String get addressLabel;

  /// No description provided for @addressHint.
  ///
  /// In en, this message translates to:
  /// **'For example: 12 Jalan Masjid, Gelugor'**
  String get addressHint;

  /// No description provided for @findAddress.
  ///
  /// In en, this message translates to:
  /// **'Find this address'**
  String get findAddress;

  /// No description provided for @addressNotFound.
  ///
  /// In en, this message translates to:
  /// **'No place found for that address. Check the spelling, or add the town.'**
  String get addressNotFound;

  /// No description provided for @useThisAddress.
  ///
  /// In en, this message translates to:
  /// **'Use: {label}'**
  String useThisAddress(String label);

  /// No description provided for @addressSearchPhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Typing an address works in the phone app. Here, use a position or tap the map.'**
  String get addressSearchPhoneOnly;

  /// No description provided for @addressSearchPhoneOnlyNoMap.
  ///
  /// In en, this message translates to:
  /// **'Typing an address works in the phone app. Here, use where they are or where you are.'**
  String get addressSearchPhoneOnlyNoMap;

  /// No description provided for @zoneOnMap.
  ///
  /// In en, this message translates to:
  /// **'{zone}, {size}, shown on the map'**
  String zoneOnMap(String zone, String size);

  /// No description provided for @howBig.
  ///
  /// In en, this message translates to:
  /// **'How big is it?'**
  String get howBig;

  /// No description provided for @howBigHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a size that covers the whole place, so {name} moving around inside it is not reported.'**
  String howBigHint(String name);

  /// No description provided for @removeZone.
  ///
  /// In en, this message translates to:
  /// **'Remove this place'**
  String get removeZone;

  /// No description provided for @removeZoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {zone} from {name}\'s safe places?'**
  String removeZoneTitle(String zone, String name);

  /// No description provided for @removeZoneBody.
  ///
  /// In en, this message translates to:
  /// **'You will no longer be told when {name} arrives at or leaves it.'**
  String removeZoneBody(String name);

  /// No description provided for @zoneGone.
  ///
  /// In en, this message translates to:
  /// **'This safe place has been removed.'**
  String get zoneGone;

  /// No description provided for @sosLocationSent.
  ///
  /// In en, this message translates to:
  /// **'Your location was sent with the alert.'**
  String get sosLocationSent;

  /// No description provided for @sosLocationNotSent.
  ///
  /// In en, this message translates to:
  /// **'Your location was not sent: this phone does not allow it.'**
  String get sosLocationNotSent;

  /// No description provided for @sosHasLocation.
  ///
  /// In en, this message translates to:
  /// **'Their location was sent with the alert.'**
  String get sosHasLocation;

  /// No description provided for @sosNoLocationForCaregiver.
  ///
  /// In en, this message translates to:
  /// **'No location came with this alert.'**
  String get sosNoLocationForCaregiver;

  /// No description provided for @notSharedWithYou.
  ///
  /// In en, this message translates to:
  /// **'Not shared with you'**
  String get notSharedWithYou;

  /// No description provided for @dosesMissedToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 dose missed today} other{{count} doses missed today}}'**
  String dosesMissedToday(int count);

  /// No description provided for @sharesNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared yet'**
  String get sharesNothing;

  /// No description provided for @sharesList.
  ///
  /// In en, this message translates to:
  /// **'Shares: {list}'**
  String sharesList(String list);

  /// No description provided for @learnIntro.
  ///
  /// In en, this message translates to:
  /// **'Short lessons you can read or listen to. Take your time: you can stop and carry on whenever you like.'**
  String get learnIntro;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Carry on learning'**
  String get continueLearning;

  /// No description provided for @continueNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {lesson}'**
  String continueNext(String lesson);

  /// No description provided for @myBadges.
  ///
  /// In en, this message translates to:
  /// **'My badges'**
  String get myBadges;

  /// No description provided for @badgesCount.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} earned'**
  String badgesCount(int earned, int total);

  /// No description provided for @coursesHeading.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesHeading;

  /// No description provided for @courseNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started · about {minutes} minutes'**
  String courseNotStarted(int minutes);

  /// No description provided for @lessonsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons done'**
  String lessonsDone(int done, int total);

  /// No description provided for @courseFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get courseFinished;

  /// No description provided for @noCourses.
  ///
  /// In en, this message translates to:
  /// **'There are no courses yet. New ones will appear here.'**
  String get noCourses;

  /// No description provided for @courseLead.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseLead;

  /// No description provided for @startCourse.
  ///
  /// In en, this message translates to:
  /// **'Start the first lesson'**
  String get startCourse;

  /// No description provided for @continueWith.
  ///
  /// In en, this message translates to:
  /// **'Continue: {lesson}'**
  String continueWith(String lesson);

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again from the start'**
  String get readAgain;

  /// No description provided for @lessonsHeading.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get lessonsHeading;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get lessonDone;

  /// No description provided for @lessonDoneScore.
  ///
  /// In en, this message translates to:
  /// **'Done · {right} of {total} right first time'**
  String lessonDoneScore(int right, int total);

  /// No description provided for @lessonUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get lessonUpNext;

  /// No description provided for @lessonNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not read yet'**
  String get lessonNotYet;

  /// No description provided for @lessonGone.
  ///
  /// In en, this message translates to:
  /// **'This lesson is no longer available.'**
  String get lessonGone;

  /// No description provided for @lessonOf.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number} of {total}'**
  String lessonOf(int number, int total);

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read it to me'**
  String get readAloud;

  /// No description provided for @stopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get stopReading;

  /// No description provided for @noVoice.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot read aloud in English. You can add a voice in the phone\'s Settings, under Text-to-speech.'**
  String get noVoice;

  /// No description provided for @answerQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Answer 1 question} other{Answer {count} questions}}'**
  String answerQuestions(int count);

  /// No description provided for @finishLesson.
  ///
  /// In en, this message translates to:
  /// **'I have finished this lesson'**
  String get finishLesson;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String questionOf(int number, int total);

  /// No description provided for @quizRight.
  ///
  /// In en, this message translates to:
  /// **'That\'s right'**
  String get quizRight;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Read this, then try another answer.'**
  String get quizWrong;

  /// No description provided for @quizNotThis.
  ///
  /// In en, this message translates to:
  /// **'Not this one'**
  String get quizNotThis;

  /// No description provided for @quizRightAnswer.
  ///
  /// In en, this message translates to:
  /// **'Right answer'**
  String get quizRightAnswer;

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get nextQuestion;

  /// No description provided for @finishQuiz.
  ///
  /// In en, this message translates to:
  /// **'Finish the lesson'**
  String get finishQuiz;

  /// No description provided for @lessonFinished.
  ///
  /// In en, this message translates to:
  /// **'Lesson done'**
  String get lessonFinished;

  /// No description provided for @resultRight.
  ///
  /// In en, this message translates to:
  /// **'You got {right} of {total} right on the first try.'**
  String resultRight(int right, int total);

  /// No description provided for @resultAllRight.
  ///
  /// In en, this message translates to:
  /// **'Every answer right on the first try. Well done.'**
  String get resultAllRight;

  /// No description provided for @resultNoQuiz.
  ///
  /// In en, this message translates to:
  /// **'Well done. Your progress is saved.'**
  String get resultNoQuiz;

  /// No description provided for @courseFinishedNote.
  ///
  /// In en, this message translates to:
  /// **'You have finished {course}.'**
  String courseFinishedNote(String course);

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New badge: {badge}'**
  String newBadge(String badge);

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get nextLesson;

  /// No description provided for @backToCourse.
  ///
  /// In en, this message translates to:
  /// **'Back to the course'**
  String get backToCourse;

  /// No description provided for @backToCourses.
  ///
  /// In en, this message translates to:
  /// **'Back to all courses'**
  String get backToCourses;

  /// No description provided for @badgesIntro.
  ///
  /// In en, this message translates to:
  /// **'You earn a badge for your first lesson, for each course you finish, and for full marks.'**
  String get badgesIntro;

  /// No description provided for @badgesEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get badgesEarned;

  /// No description provided for @badgesToEarn.
  ///
  /// In en, this message translates to:
  /// **'Still to earn'**
  String get badgesToEarn;

  /// No description provided for @badgeEarnedOn.
  ///
  /// In en, this message translates to:
  /// **'Earned on {date}'**
  String badgeEarnedOn(String date);

  /// No description provided for @noBadgesYet.
  ///
  /// In en, this message translates to:
  /// **'None yet. Finish your first lesson to earn one.'**
  String get noBadgesYet;

  /// No description provided for @aiNotice.
  ///
  /// In en, this message translates to:
  /// **'I\'m Kuro, your AI friend. I am a computer program, not a person. I cannot give medical advice. In an emergency, press SOS.'**
  String get aiNotice;

  /// No description provided for @companionStarters.
  ///
  /// In en, this message translates to:
  /// **'Not sure what to say? Tap one:'**
  String get companionStarters;

  /// No description provided for @starterLonely.
  ///
  /// In en, this message translates to:
  /// **'I feel lonely today'**
  String get starterLonely;

  /// No description provided for @starterCheerful.
  ///
  /// In en, this message translates to:
  /// **'Tell me something cheerful'**
  String get starterCheerful;

  /// No description provided for @starterPlan.
  ///
  /// In en, this message translates to:
  /// **'Help me plan my day'**
  String get starterPlan;

  /// No description provided for @starterMemories.
  ///
  /// In en, this message translates to:
  /// **'Let\'s talk about the old days'**
  String get starterMemories;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @messageLabel.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get messageLabel;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @aiWriting.
  ///
  /// In en, this message translates to:
  /// **'Your AI friend is writing…'**
  String get aiWriting;

  /// No description provided for @messageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please write a message first.'**
  String get messageEmpty;

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete this chat'**
  String get deleteChat;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your chat with your AI friend?'**
  String get deleteChatTitle;

  /// No description provided for @deleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'All the messages will be removed. This cannot be undone.'**
  String get deleteChatBody;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @maskedNote.
  ///
  /// In en, this message translates to:
  /// **'We hid a number that looked like an IC or card number. Please never share these.'**
  String get maskedNote;

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'You are not alone'**
  String get supportTitle;

  /// No description provided for @supportBody.
  ///
  /// In en, this message translates to:
  /// **'Befrienders is free, private and open 24 hours. You can talk to them about anything.'**
  String get supportBody;

  /// No description provided for @callBefrienders.
  ///
  /// In en, this message translates to:
  /// **'Call Befrienders 03-7627 2929'**
  String get callBefrienders;

  /// No description provided for @call999.
  ///
  /// In en, this message translates to:
  /// **'Call 999 (emergency)'**
  String get call999;

  /// No description provided for @supportAlerted.
  ///
  /// In en, this message translates to:
  /// **'We let {names} know you may need support. They were not shown what you wrote.'**
  String supportAlerted(String names);

  /// No description provided for @aiNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'The AI helper is not switched on yet. Please try again later.'**
  String get aiNotConfigured;

  /// No description provided for @aiWaitMinutes.
  ///
  /// In en, this message translates to:
  /// **'You have asked a lot just now. Please wait {minutes, plural, =1{1 minute} other{{minutes} minutes}} and try again.'**
  String aiWaitMinutes(int minutes);

  /// No description provided for @aiWaitTomorrow.
  ///
  /// In en, this message translates to:
  /// **'You have used the AI a lot today. Please try again tomorrow.'**
  String get aiWaitTomorrow;

  /// No description provided for @aiTooLong.
  ///
  /// In en, this message translates to:
  /// **'This is too long. Please make it shorter than {max} letters.'**
  String aiTooLong(int max);

  /// No description provided for @aiBlocked.
  ///
  /// In en, this message translates to:
  /// **'The AI could not answer that. Please try asking in another way.'**
  String get aiBlocked;

  /// No description provided for @aiFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI is not answering right now. Please try again in a few minutes.'**
  String get aiFailed;

  /// No description provided for @aiNeedsConsent.
  ///
  /// In en, this message translates to:
  /// **'Please read and agree to the AI notice first, then try again.'**
  String get aiNeedsConsent;

  /// No description provided for @aiConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you use the AI'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentLead.
  ///
  /// In en, this message translates to:
  /// **'Your AI friend, the scam checker and the lesson helper use artificial intelligence (AI).'**
  String get aiConsentLead;

  /// No description provided for @aiConsentPoint1.
  ///
  /// In en, this message translates to:
  /// **'They are computer programs, not people, and they can make mistakes. They do not give medical advice.'**
  String get aiConsentPoint1;

  /// No description provided for @aiConsentPoint2.
  ///
  /// In en, this message translates to:
  /// **'What you type is sent to Google\'s Gemini AI to write the answer. Google may use it to improve its services, so never type your IC, bank or card numbers, or passwords.'**
  String get aiConsentPoint2;

  /// No description provided for @aiConsentPoint3.
  ///
  /// In en, this message translates to:
  /// **'Your chat with your AI friend is kept so you can carry on later, and you can delete it at any time. If you write something that sounds like you are in danger, your family who get your alerts are told you may need support, but not what you wrote.'**
  String get aiConsentPoint3;

  /// No description provided for @aiTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off the AI features'**
  String get aiTurnOff;

  /// No description provided for @aiTurnOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off the AI features?'**
  String get aiTurnOffTitle;

  /// No description provided for @aiTurnOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your AI friend, the scam checker and the lesson helper will ask you again before you can use them. Your saved chat stays until you delete it.'**
  String get aiTurnOffBody;

  /// No description provided for @aiTurnOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get aiTurnOffConfirm;

  /// No description provided for @scamIntro.
  ///
  /// In en, this message translates to:
  /// **'Copy the message you got and paste it here. You can also type what a caller told you.'**
  String get scamIntro;

  /// No description provided for @scamMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'The message'**
  String get scamMessageLabel;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @pasteEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been copied. Copy the message first, or type it.'**
  String get pasteEmpty;

  /// No description provided for @checkMessage.
  ///
  /// In en, this message translates to:
  /// **'Check this message'**
  String get checkMessage;

  /// No description provided for @scamLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely a scam'**
  String get scamLikely;

  /// No description provided for @scamSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Be careful: this looks suspicious'**
  String get scamSuspicious;

  /// No description provided for @scamNoSigns.
  ///
  /// In en, this message translates to:
  /// **'No clear warning signs'**
  String get scamNoSigns;

  /// No description provided for @scamNoSignsNote.
  ///
  /// In en, this message translates to:
  /// **'This does not prove it is safe. If it asks for money or codes, check with the person or company using a number you already know.'**
  String get scamNoSignsNote;

  /// No description provided for @scamWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get scamWhy;

  /// No description provided for @scamWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get scamWhatToDo;

  /// No description provided for @scamIfLost.
  ///
  /// In en, this message translates to:
  /// **'If you already gave money, codes or bank details: call your bank now, then the National Scam Response Centre on 997 (8 am to 8 pm, every day).'**
  String get scamIfLost;

  /// No description provided for @call997.
  ///
  /// In en, this message translates to:
  /// **'Call 997'**
  String get call997;

  /// No description provided for @checkAnother.
  ///
  /// In en, this message translates to:
  /// **'Check another message'**
  String get checkAnother;

  /// No description provided for @scamAiNote.
  ///
  /// In en, this message translates to:
  /// **'Checked by AI, which can make mistakes. When in doubt, do not reply, and ask your family.'**
  String get scamAiNote;

  /// No description provided for @askAboutLesson.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about this lesson'**
  String get askAboutLesson;

  /// No description provided for @helperTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask about this lesson'**
  String get helperTitle;

  /// No description provided for @helperIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask anything about \"{lesson}\", or about doing it on your phone. The answers come from AI, which can make mistakes.'**
  String helperIntro(String lesson);

  /// No description provided for @questionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get questionLabel;

  /// No description provided for @questionExample.
  ///
  /// In en, this message translates to:
  /// **'For example: How do I make the text bigger?'**
  String get questionExample;

  /// No description provided for @ask.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get ask;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'Finding an answer…'**
  String get aiThinking;

  /// No description provided for @questionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please write a question first.'**
  String get questionEmpty;

  /// No description provided for @youAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked'**
  String get youAsked;

  /// No description provided for @backToLesson.
  ///
  /// In en, this message translates to:
  /// **'Back to the lesson'**
  String get backToLesson;

  /// No description provided for @supportAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} may need support'**
  String supportAlertTitle(String name);

  /// No description provided for @supportAlertBody.
  ///
  /// In en, this message translates to:
  /// **'At {time}, a message to the AI friend sounded very upset. Please give them a call.'**
  String supportAlertBody(String time);

  /// No description provided for @supportPrivate.
  ///
  /// In en, this message translates to:
  /// **'You are not shown what {name} wrote.'**
  String supportPrivate(String name);

  /// No description provided for @supportResolve.
  ///
  /// In en, this message translates to:
  /// **'I have checked on {name}'**
  String supportResolve(String name);

  /// No description provided for @supportResolveTitle.
  ///
  /// In en, this message translates to:
  /// **'Have you spoken to {name}?'**
  String supportResolveTitle(String name);

  /// No description provided for @supportResolveBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the alert for everyone in the family who gets alerts.'**
  String get supportResolveBody;

  /// No description provided for @supportResolveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, remove the alert'**
  String get supportResolveConfirm;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speak;

  /// No description provided for @speakStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get speakStop;

  /// No description provided for @speakListening.
  ///
  /// In en, this message translates to:
  /// **'Listening. Your phone turns what you say into words in the box. Tap Stop listening when you finish.'**
  String get speakListening;

  /// No description provided for @speakNoPermission.
  ///
  /// In en, this message translates to:
  /// **'Babushka cannot use the microphone. You can allow it in your phone\'s settings, or type instead.'**
  String get speakNoPermission;

  /// No description provided for @speakUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your phone cannot turn speech in this language into words. Please type instead.'**
  String get speakUnavailable;

  /// No description provided for @speakNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'I did not hear anything. Tap Speak and try again.'**
  String get speakNoSpeech;

  /// No description provided for @speakFailed.
  ///
  /// In en, this message translates to:
  /// **'Speaking did not work this time. Please try again, or type instead.'**
  String get speakFailed;

  /// No description provided for @aiRepliesTitle.
  ///
  /// In en, this message translates to:
  /// **'AI friend replies'**
  String get aiRepliesTitle;

  /// No description provided for @aiRepliesHint.
  ///
  /// In en, this message translates to:
  /// **'For talking instead of typing.'**
  String get aiRepliesHint;

  /// No description provided for @aiRepliesShow.
  ///
  /// In en, this message translates to:
  /// **'Show the reply'**
  String get aiRepliesShow;

  /// No description provided for @aiRepliesRead.
  ///
  /// In en, this message translates to:
  /// **'Read it aloud too'**
  String get aiRepliesRead;

  /// No description provided for @aiRepliesReadHint.
  ///
  /// In en, this message translates to:
  /// **'Each new reply is read aloud by itself.'**
  String get aiRepliesReadHint;

  /// No description provided for @nudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Would you like to call {name}?'**
  String nudgeTitle(String name);

  /// No description provided for @nudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Hearing a familiar voice can brighten the day.'**
  String get nudgeBody;

  /// No description provided for @nudgeCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String nudgeCall(String name);

  /// No description provided for @nudgeNoPhone.
  ///
  /// In en, this message translates to:
  /// **'{name} has not added a phone number to Babushka yet. Maybe give them a call from your phone today.'**
  String nudgeNoPhone(String name);

  /// No description provided for @nudgeLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Would you like to stay in touch with your family here?'**
  String get nudgeLinkTitle;

  /// No description provided for @nudgeLinkBody.
  ///
  /// In en, this message translates to:
  /// **'When a family member links to you, you can call them from your AI friend.'**
  String get nudgeLinkBody;

  /// No description provided for @nudgeShowCode.
  ///
  /// In en, this message translates to:
  /// **'Show my family code'**
  String get nudgeShowCode;

  /// No description provided for @memoryBook.
  ///
  /// In en, this message translates to:
  /// **'My memory book'**
  String get memoryBook;

  /// No description provided for @memoryBookHint.
  ///
  /// In en, this message translates to:
  /// **'Remember and keep the stories of your life'**
  String get memoryBookHint;

  /// No description provided for @memoryBookIntro.
  ///
  /// In en, this message translates to:
  /// **'Gentle questions help you remember and keep the stories of your life. A small memory exercise you can do any day, and share with family if you wish. Your stories are private unless you share one.'**
  String get memoryBookIntro;

  /// No description provided for @memoryNew.
  ///
  /// In en, this message translates to:
  /// **'Tell a new story'**
  String get memoryNew;

  /// No description provided for @memoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your memory book is empty. Tell your first story.'**
  String get memoryEmpty;

  /// No description provided for @memoryChooseTopic.
  ///
  /// In en, this message translates to:
  /// **'What would you like to remember?'**
  String get memoryChooseTopic;

  /// No description provided for @memoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic. Answer as much or as little as you like, by typing or speaking. Nothing is saved until you choose.'**
  String get memoryIntro;

  /// No description provided for @memoryTopicChildhood.
  ///
  /// In en, this message translates to:
  /// **'Growing up'**
  String get memoryTopicChildhood;

  /// No description provided for @memoryTopicSchool.
  ///
  /// In en, this message translates to:
  /// **'School days'**
  String get memoryTopicSchool;

  /// No description provided for @memoryTopicWedding.
  ///
  /// In en, this message translates to:
  /// **'My wedding'**
  String get memoryTopicWedding;

  /// No description provided for @memoryTopicWork.
  ///
  /// In en, this message translates to:
  /// **'My working life'**
  String get memoryTopicWork;

  /// No description provided for @memoryTopicFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals and celebrations'**
  String get memoryTopicFestivals;

  /// No description provided for @memoryTopicFood.
  ///
  /// In en, this message translates to:
  /// **'Food and recipes'**
  String get memoryTopicFood;

  /// No description provided for @memoryTopicOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get memoryTopicOther;

  /// No description provided for @memoryAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get memoryAnswerLabel;

  /// No description provided for @memoryMakeHint.
  ///
  /// In en, this message translates to:
  /// **'When you are ready, your AI friend can write it as a story.'**
  String get memoryMakeHint;

  /// No description provided for @memoryMake.
  ///
  /// In en, this message translates to:
  /// **'Make this into a story'**
  String get memoryMake;

  /// No description provided for @memoryWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your story…'**
  String get memoryWriting;

  /// No description provided for @memoryTooShort.
  ///
  /// In en, this message translates to:
  /// **'Tell a little more first, then try again.'**
  String get memoryTooShort;

  /// No description provided for @memoryFull.
  ///
  /// In en, this message translates to:
  /// **'That is a lot to remember. Make it into a story now; you can start another one after.'**
  String get memoryFull;

  /// No description provided for @memoryReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Read it, or listen to it. You can change any words before you save.'**
  String get memoryReviewHint;

  /// No description provided for @storyTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get storyTitleLabel;

  /// No description provided for @storyBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get storyBodyLabel;

  /// No description provided for @storyNeedsWords.
  ///
  /// In en, this message translates to:
  /// **'Please give the story a title and some words.'**
  String get storyNeedsWords;

  /// No description provided for @memorySave.
  ///
  /// In en, this message translates to:
  /// **'Save to my memory book'**
  String get memorySave;

  /// No description provided for @memoryThrowAway.
  ///
  /// In en, this message translates to:
  /// **'Throw away'**
  String get memoryThrowAway;

  /// No description provided for @memoryThrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Throw this story away?'**
  String get memoryThrowTitle;

  /// No description provided for @memoryThrowBody.
  ///
  /// In en, this message translates to:
  /// **'The story and the conversation will be gone.'**
  String get memoryThrowBody;

  /// No description provided for @memoryLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this story?'**
  String get memoryLeaveTitle;

  /// No description provided for @memoryLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'What you told so far will be gone, because nothing is saved until you choose.'**
  String get memoryLeaveBody;

  /// No description provided for @memoryLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get memoryLeave;

  /// No description provided for @storySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved in your memory book.'**
  String get storySaved;

  /// No description provided for @storySavedShare.
  ///
  /// In en, this message translates to:
  /// **'Saved in your memory book. Would you like your family to read it? Tick who below.'**
  String get storySavedShare;

  /// No description provided for @storyPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you can read this'**
  String get storyPrivate;

  /// No description provided for @storySharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {names}'**
  String storySharedWith(String names);

  /// No description provided for @storyHeartsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 heart} other{{count} hearts}}'**
  String storyHeartsCount(int count);

  /// No description provided for @storyHearts.
  ///
  /// In en, this message translates to:
  /// **'{names} sent you a heart for this story.'**
  String storyHearts(String names);

  /// No description provided for @storyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can read this story'**
  String get storyShareTitle;

  /// No description provided for @storyShareHint.
  ///
  /// In en, this message translates to:
  /// **'Only the people you tick. You can change this at any time.'**
  String get storyShareHint;

  /// No description provided for @storyShareNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody in your family is linked to you yet, so only you can read it.'**
  String get storyShareNobody;

  /// No description provided for @storyEdit.
  ///
  /// In en, this message translates to:
  /// **'Change the words'**
  String get storyEdit;

  /// No description provided for @storySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get storySaveChanges;

  /// No description provided for @storyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this story'**
  String get storyDelete;

  /// No description provided for @storyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this story?'**
  String get storyDeleteTitle;

  /// No description provided for @storyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be gone from your memory book.'**
  String get storyDeleteBody;

  /// No description provided for @storyDeleteBodyShared.
  ///
  /// In en, this message translates to:
  /// **'It will be gone from your memory book, and your family will no longer see it.'**
  String get storyDeleteBodyShared;

  /// No description provided for @storyGone.
  ///
  /// In en, this message translates to:
  /// **'This story is no longer in your memory book.'**
  String get storyGone;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories {name} shared'**
  String storiesTitle(String name);

  /// No description provided for @storiesNone.
  ///
  /// In en, this message translates to:
  /// **'None shared yet'**
  String get storiesNone;

  /// No description provided for @storiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 story} other{{count} stories}}'**
  String storiesCount(int count);

  /// No description provided for @storyNewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new story} other{{count} new stories}}'**
  String storyNewCount(int count);

  /// No description provided for @storiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'{name} has not shared any stories with you yet. Stories come from talking with the AI friend in Babushka.'**
  String storiesEmpty(String name);

  /// No description provided for @storyNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get storyNew;

  /// No description provided for @storyBanner.
  ///
  /// In en, this message translates to:
  /// **'{name} shared a story with you'**
  String storyBanner(String name);

  /// No description provided for @storyBy.
  ///
  /// In en, this message translates to:
  /// **'A story by {name}'**
  String storyBy(String name);

  /// No description provided for @storyNoLongerShared.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer shares this story with you.'**
  String storyNoLongerShared(String name);

  /// No description provided for @heartSend.
  ///
  /// In en, this message translates to:
  /// **'Send {name} a heart'**
  String heartSend(String name);

  /// No description provided for @heartSent.
  ///
  /// In en, this message translates to:
  /// **'You sent {name} a heart for this story.'**
  String heartSent(String name);

  /// No description provided for @heartTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take the heart back'**
  String get heartTakeBack;

  /// No description provided for @memoryNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Things you often talk about'**
  String get memoryNotesTitle;

  /// No description provided for @memoryEventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Life events you mentioned'**
  String get memoryEventsTitle;

  /// No description provided for @memoryNotesMentions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Talked about once} other{Talked about {count} times}}'**
  String memoryNotesMentions(int count);

  /// No description provided for @memoryTellThis.
  ///
  /// In en, this message translates to:
  /// **'Tell this story'**
  String get memoryTellThis;

  /// No description provided for @memoryNoteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get memoryNoteRemove;

  /// No description provided for @memoryNoteRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this note?'**
  String get memoryNoteRemoveTitle;

  /// No description provided for @memoryNoteRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Babushka will delete it and will not note it again.'**
  String get memoryNoteRemoveBody;

  /// No description provided for @memoryNotesOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes of what you talk about'**
  String get memoryNotesOffTitle;

  /// No description provided for @memoryNotesOffBody.
  ///
  /// In en, this message translates to:
  /// **'Babushka can keep notes of the people, places and life events you talk about with your AI friend, to help you remember and to suggest stories. Only you can see them. You can turn this off at any time, and the notes are deleted.'**
  String get memoryNotesOffBody;

  /// No description provided for @memoryNotesTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on memory notes'**
  String get memoryNotesTurnOn;

  /// No description provided for @memoryNotesTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off memory notes'**
  String get memoryNotesTurnOff;

  /// No description provided for @memoryNotesOffConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off memory notes?'**
  String get memoryNotesOffConfirmTitle;

  /// No description provided for @memoryNotesOffConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'All your notes will be deleted. Your saved stories stay.'**
  String get memoryNotesOffConfirmBody;

  /// No description provided for @memoryNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notes yet. As you talk with your AI friend, the people, places and life events you mention will appear here.'**
  String get memoryNotesEmpty;

  /// No description provided for @memoryNotesHow.
  ///
  /// In en, this message translates to:
  /// **'These notes are found by simple word rules, not by the AI, so some may be wrong. Remove any you do not want. Only you can see them.'**
  String get memoryNotesHow;

  /// No description provided for @noteThemeCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking and food'**
  String get noteThemeCooking;

  /// No description provided for @noteThemeFaith.
  ///
  /// In en, this message translates to:
  /// **'Faith and prayer'**
  String get noteThemeFaith;

  /// No description provided for @noteThemeWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get noteThemeWork;

  /// No description provided for @noteThemeSchool.
  ///
  /// In en, this message translates to:
  /// **'School days'**
  String get noteThemeSchool;

  /// No description provided for @noteThemeFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get noteThemeFestivals;

  /// No description provided for @noteThemeHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get noteThemeHealth;

  /// No description provided for @noteThemeGarden.
  ///
  /// In en, this message translates to:
  /// **'Gardening'**
  String get noteThemeGarden;

  /// No description provided for @noteThemeTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get noteThemeTravel;

  /// No description provided for @noteThemeFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get noteThemeFamily;

  /// No description provided for @noteThemeMusic.
  ///
  /// In en, this message translates to:
  /// **'Music and songs'**
  String get noteThemeMusic;

  /// No description provided for @eventMarriage.
  ///
  /// In en, this message translates to:
  /// **'Getting married'**
  String get eventMarriage;

  /// No description provided for @eventBirth.
  ///
  /// In en, this message translates to:
  /// **'A birth in the family'**
  String get eventBirth;

  /// No description provided for @eventMoved.
  ///
  /// In en, this message translates to:
  /// **'Moving home'**
  String get eventMoved;

  /// No description provided for @eventWork.
  ///
  /// In en, this message translates to:
  /// **'Working life'**
  String get eventWork;

  /// No description provided for @eventRetired.
  ///
  /// In en, this message translates to:
  /// **'Retiring'**
  String get eventRetired;

  /// No description provided for @eventSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get eventSchool;

  /// No description provided for @eventLoss.
  ///
  /// In en, this message translates to:
  /// **'Losing someone dear'**
  String get eventLoss;

  /// No description provided for @eventFestival.
  ///
  /// In en, this message translates to:
  /// **'A festival'**
  String get eventFestival;

  /// No description provided for @eventYear.
  ///
  /// In en, this message translates to:
  /// **'In {year}'**
  String eventYear(int year);

  /// No description provided for @eventAge.
  ///
  /// In en, this message translates to:
  /// **'At age {age}'**
  String eventAge(int age);

  /// No description provided for @eventQuote.
  ///
  /// In en, this message translates to:
  /// **'You said: “{quote}”'**
  String eventQuote(String quote);

  /// No description provided for @memoryRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember more about this'**
  String get memoryRemember;

  /// No description provided for @memoryRememberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember more'**
  String get memoryRememberTitle;

  /// No description provided for @memoryRevisitReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Here is your story with what you remembered. Read it or listen to it, fix anything, then update your story.'**
  String get memoryRevisitReviewHint;

  /// No description provided for @memoryUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update my story'**
  String get memoryUpdate;

  /// No description provided for @memoryKeepOld.
  ///
  /// In en, this message translates to:
  /// **'Keep the story as it was'**
  String get memoryKeepOld;

  /// No description provided for @memorySkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this question'**
  String get memorySkip;

  /// No description provided for @memorySkipSaid.
  ///
  /// In en, this message translates to:
  /// **'I would rather skip this question.'**
  String get memorySkipSaid;

  /// No description provided for @chatFamilyIntro.
  ///
  /// In en, this message translates to:
  /// **'Write to your family here. Only you and that person can read your chat.'**
  String get chatFamilyIntro;

  /// No description provided for @chatNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Nobody in your family is linked yet. Show them your family code so they can join you.'**
  String get chatNoFamily;

  /// No description provided for @chatNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatNoMessages;

  /// No description provided for @chatUnread.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new message} other{{count} new messages}}'**
  String chatUnread(int count);

  /// No description provided for @chatLastFromMe.
  ///
  /// In en, this message translates to:
  /// **'You: {text}'**
  String chatLastFromMe(String text);

  /// No description provided for @chatRemoved.
  ///
  /// In en, this message translates to:
  /// **'Message removed'**
  String get chatRemoved;

  /// No description provided for @chatSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get chatSending;

  /// No description provided for @chatNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent. Tap to try again.'**
  String get chatNotSent;

  /// No description provided for @chatMessageSemantics.
  ///
  /// In en, this message translates to:
  /// **'{who}, {when}. {text}'**
  String chatMessageSemantics(String who, String when, String text);

  /// No description provided for @chatCantSendBlocked.
  ///
  /// In en, this message translates to:
  /// **'You can\'t send messages here, because one of you has blocked the other.'**
  String get chatCantSendBlocked;

  /// No description provided for @chatCantSendLink.
  ///
  /// In en, this message translates to:
  /// **'You are no longer linked, so you can\'t send messages here. You can still read them.'**
  String get chatCantSendLink;

  /// No description provided for @chatCantSendBanned.
  ///
  /// In en, this message translates to:
  /// **'You can\'t write in groups any more, because of a report to the Babushka team. You can still read.'**
  String get chatCantSendBanned;

  /// No description provided for @chatNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'Babushka can\'t send notifications yet. {name} sees your message the next time they open the app.'**
  String chatNoAlerts(String name);

  /// No description provided for @chatWithName.
  ///
  /// In en, this message translates to:
  /// **'Chat with {name}'**
  String chatWithName(String name);

  /// No description provided for @chatWithNameHint.
  ///
  /// In en, this message translates to:
  /// **'Send {name} a message'**
  String chatWithNameHint(String name);

  /// No description provided for @messageOptions.
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get messageOptions;

  /// No description provided for @messageCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy the words'**
  String get messageCopy;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get messageCopied;

  /// No description provided for @messageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove my message'**
  String get messageRemove;

  /// No description provided for @messageRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this message?'**
  String get messageRemoveTitle;

  /// No description provided for @messageRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Everyone will see “Message removed” instead.'**
  String get messageRemoveBody;

  /// No description provided for @messageRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get messageRemoveAction;

  /// No description provided for @messageReport.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get messageReport;

  /// No description provided for @blockPerson.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String blockPerson(String name);

  /// No description provided for @blockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockTitle(String name);

  /// No description provided for @blockBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t see their messages, and they can\'t send you messages. They won\'t be told. You can unblock them later in People you blocked.'**
  String blockBody(String name);

  /// No description provided for @blockAction.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockAction;

  /// No description provided for @blockDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked.'**
  String blockDone(String name);

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get reportTitle;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'The Babushka team will read your report. {name} won\'t be told who sent it. What is wrong?'**
  String reportIntro(String name);

  /// No description provided for @reportScam.
  ///
  /// In en, this message translates to:
  /// **'Asks for money, codes or bank details'**
  String get reportScam;

  /// No description provided for @reportRude.
  ///
  /// In en, this message translates to:
  /// **'Rude or hurtful'**
  String get reportRude;

  /// No description provided for @reportUnwanted.
  ///
  /// In en, this message translates to:
  /// **'Unwanted or too many messages'**
  String get reportUnwanted;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportOther;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Anything else to tell us? (you can leave this empty)'**
  String get reportNote;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSend;

  /// No description provided for @reportPick.
  ///
  /// In en, this message translates to:
  /// **'Please choose what is wrong.'**
  String get reportPick;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your report was sent to the Babushka team.'**
  String get reportSent;

  /// No description provided for @groupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groupsTitle;

  /// No description provided for @groupsHint.
  ///
  /// In en, this message translates to:
  /// **'Chat with other members about things you enjoy'**
  String get groupsHint;

  /// No description provided for @groupsIntro.
  ///
  /// In en, this message translates to:
  /// **'Groups are for Babushka members to chat about things they enjoy. Everyone in a group can read what you write.'**
  String get groupsIntro;

  /// No description provided for @groupsSafety.
  ///
  /// In en, this message translates to:
  /// **'Never share codes, passwords or bank details in a group. If someone asks, report the message.'**
  String get groupsSafety;

  /// No description provided for @groupsNone.
  ///
  /// In en, this message translates to:
  /// **'There are no groups yet.'**
  String get groupsNone;

  /// No description provided for @groupMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No members yet} =1{1 member} other{{count} members}}'**
  String groupMembers(int count);

  /// No description provided for @groupJoin.
  ///
  /// In en, this message translates to:
  /// **'Join this group'**
  String get groupJoin;

  /// No description provided for @groupJoined.
  ///
  /// In en, this message translates to:
  /// **'You are in this group'**
  String get groupJoined;

  /// No description provided for @groupLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave this group'**
  String get groupLeave;

  /// No description provided for @groupLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave {name}?'**
  String groupLeaveTitle(String name);

  /// No description provided for @groupLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You can join again at any time.'**
  String get groupLeaveBody;

  /// No description provided for @groupLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get groupLeaveAction;

  /// No description provided for @groupWriteHint.
  ///
  /// In en, this message translates to:
  /// **'Write to the group'**
  String get groupWriteHint;

  /// No description provided for @blockedPeople.
  ///
  /// In en, this message translates to:
  /// **'People you blocked'**
  String get blockedPeople;

  /// No description provided for @blockedPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'See who you blocked, or unblock someone'**
  String get blockedPeopleHint;

  /// No description provided for @blockedNone.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get blockedNone;

  /// No description provided for @blockedSince.
  ///
  /// In en, this message translates to:
  /// **'Blocked on {date}'**
  String blockedSince(String date);

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @unblockDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is unblocked.'**
  String unblockDone(String name);

  /// No description provided for @nudgeMessage.
  ///
  /// In en, this message translates to:
  /// **'Send {name} a message'**
  String nudgeMessage(String name);

  /// No description provided for @nudgeDraft.
  ///
  /// In en, this message translates to:
  /// **'Hello {name}, I was thinking of you.'**
  String nudgeDraft(String name);

  /// No description provided for @storyReply.
  ///
  /// In en, this message translates to:
  /// **'Reply in Family chat'**
  String get storyReply;

  /// No description provided for @storyReplyDraft.
  ///
  /// In en, this message translates to:
  /// **'About your story “{title}”: '**
  String storyReplyDraft(String title);

  /// No description provided for @errChatBlocked.
  ///
  /// In en, this message translates to:
  /// **'This message can\'t be sent, because one of you has blocked the other, or you can\'t write in groups any more.'**
  String get errChatBlocked;

  /// No description provided for @errTooManyMessages.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent a lot of messages in one minute. Please wait a moment, then try again.'**
  String get errTooManyMessages;

  /// No description provided for @errMessageInvalid.
  ///
  /// In en, this message translates to:
  /// **'A message can have up to 1,000 letters. Please make it shorter.'**
  String get errMessageInvalid;

  /// No description provided for @errChatNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can only send messages to family you are linked with, and to friends.'**
  String get errChatNotAllowed;

  /// No description provided for @modEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reports right now.'**
  String get modEmpty;

  /// No description provided for @modOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting} =1{1 report waiting} other{{count} reports waiting}}'**
  String modOpenCount(int count);

  /// No description provided for @modReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}'**
  String modReportedBy(String name);

  /// No description provided for @modAbout.
  ///
  /// In en, this message translates to:
  /// **'Sent by {name}'**
  String modAbout(String name);

  /// No description provided for @modInGroup.
  ///
  /// In en, this message translates to:
  /// **'In the group {group}'**
  String modInGroup(String group);

  /// No description provided for @modInFamily.
  ///
  /// In en, this message translates to:
  /// **'In a family chat'**
  String get modInFamily;

  /// No description provided for @modTheirWords.
  ///
  /// In en, this message translates to:
  /// **'Reporter\'s note: {note}'**
  String modTheirWords(String note);

  /// No description provided for @modAlreadyRemoved.
  ///
  /// In en, this message translates to:
  /// **'This message is already removed.'**
  String get modAlreadyRemoved;

  /// No description provided for @modRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove message'**
  String get modRemove;

  /// No description provided for @modBan.
  ///
  /// In en, this message translates to:
  /// **'Remove and stop them writing in groups'**
  String get modBan;

  /// No description provided for @modDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss, nothing wrong'**
  String get modDismiss;

  /// No description provided for @modHandledRemoved.
  ///
  /// In en, this message translates to:
  /// **'Handled: message removed'**
  String get modHandledRemoved;

  /// No description provided for @modHandledBanned.
  ///
  /// In en, this message translates to:
  /// **'Handled: removed, and stopped from writing in groups'**
  String get modHandledBanned;

  /// No description provided for @modHandledDismissed.
  ///
  /// In en, this message translates to:
  /// **'Handled: dismissed'**
  String get modHandledDismissed;

  /// No description provided for @modWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a decision'**
  String get modWaiting;

  /// No description provided for @groupMissing.
  ///
  /// In en, this message translates to:
  /// **'This group is no longer available.'**
  String get groupMissing;

  /// No description provided for @groupsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all groups'**
  String get groupsSeeAll;

  /// No description provided for @inboxIntro.
  ///
  /// In en, this message translates to:
  /// **'Only you and the other person can read a chat.'**
  String get inboxIntro;

  /// No description provided for @inboxFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get inboxFamily;

  /// No description provided for @inboxFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get inboxFriends;

  /// No description provided for @inboxNoFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. You can ask someone you met in a group, or use their phone number.'**
  String get inboxNoFriends;

  /// No description provided for @friendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends & requests'**
  String get friendsTitle;

  /// No description provided for @friendsCardHint.
  ///
  /// In en, this message translates to:
  /// **'Add friends and answer requests'**
  String get friendsCardHint;

  /// No description provided for @friendsAsking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person is asking to be your friend} other{{count} people are asking to be your friend}}'**
  String friendsAsking(int count);

  /// No description provided for @friendsIncomingHeader.
  ///
  /// In en, this message translates to:
  /// **'Asking to be your friend ({count})'**
  String friendsIncomingHeader(int count);

  /// No description provided for @friendsNoIncoming.
  ///
  /// In en, this message translates to:
  /// **'No requests right now.'**
  String get friendsNoIncoming;

  /// No description provided for @friendsListHeader.
  ///
  /// In en, this message translates to:
  /// **'Your friends ({count})'**
  String friendsListHeader(int count);

  /// No description provided for @friendsNoFriends.
  ///
  /// In en, this message translates to:
  /// **'No friends yet. Ask someone by phone number below, or from a group.'**
  String get friendsNoFriends;

  /// No description provided for @friendsOutgoingHeader.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer ({count})'**
  String friendsOutgoingHeader(int count);

  /// No description provided for @friendsNoOutgoing.
  ///
  /// In en, this message translates to:
  /// **'You are not waiting for any answers.'**
  String get friendsNoOutgoing;

  /// No description provided for @friendsShared.
  ///
  /// In en, this message translates to:
  /// **'You are both in {group}'**
  String friendsShared(String group);

  /// No description provided for @friendsSafety.
  ///
  /// In en, this message translates to:
  /// **'Only accept people you know, or have talked with in a group. Never send money or codes to a new friend.'**
  String get friendsSafety;

  /// No description provided for @friendAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get friendAccept;

  /// No description provided for @friendDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get friendDecline;

  /// No description provided for @friendDeclineTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline {name}\'s request?'**
  String friendDeclineTitle(String name);

  /// No description provided for @friendDeclineBody.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be told.'**
  String friendDeclineBody(String name);

  /// No description provided for @friendMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get friendMessage;

  /// No description provided for @friendMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get friendMore;

  /// No description provided for @friendRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove friend'**
  String get friendRemove;

  /// No description provided for @friendRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} as a friend?'**
  String friendRemoveTitle(String name);

  /// No description provided for @friendRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to send each other messages. You can still read your old chat.'**
  String get friendRemoveBody;

  /// No description provided for @friendReport.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String friendReport(String name);

  /// No description provided for @friendCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get friendCancel;

  /// No description provided for @friendAddHeader.
  ///
  /// In en, this message translates to:
  /// **'Add a friend'**
  String get friendAddHeader;

  /// No description provided for @friendAddBody.
  ///
  /// In en, this message translates to:
  /// **'Type your friend\'s full phone number. You can also ask someone in a group: tap their message, then Add friend.'**
  String get friendAddBody;

  /// No description provided for @friendPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Their phone number'**
  String get friendPhoneLabel;

  /// No description provided for @friendSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get friendSend;

  /// No description provided for @friendPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a phone number first.'**
  String get friendPhoneEmpty;

  /// No description provided for @friendSentTo.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {name}. You can chat once they accept.'**
  String friendSentTo(String name);

  /// No description provided for @friendSentPhone.
  ///
  /// In en, this message translates to:
  /// **'Request sent. You can chat once they accept.'**
  String get friendSentPhone;

  /// No description provided for @friendNowFriends.
  ///
  /// In en, this message translates to:
  /// **'You and {name} are now friends.'**
  String friendNowFriends(String name);

  /// No description provided for @friendNowFriendsPhone.
  ///
  /// In en, this message translates to:
  /// **'You are now friends. You will find them under Your friends.'**
  String get friendNowFriendsPhone;

  /// No description provided for @friendRefusedPhone.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send a request to this number.'**
  String get friendRefusedPhone;

  /// No description provided for @friendRefused.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t send a request to {name}.'**
  String friendRefused(String name);

  /// No description provided for @friendWhoHeader.
  ///
  /// In en, this message translates to:
  /// **'Who can send you friend requests'**
  String get friendWhoHeader;

  /// No description provided for @friendWhoPhone.
  ///
  /// In en, this message translates to:
  /// **'People in my groups and people with my number'**
  String get friendWhoPhone;

  /// No description provided for @friendWhoGroups.
  ///
  /// In en, this message translates to:
  /// **'Only people in my groups'**
  String get friendWhoGroups;

  /// No description provided for @errTooManyFriendRequests.
  ///
  /// In en, this message translates to:
  /// **'You have sent 10 friend requests today. Please try again tomorrow.'**
  String get errTooManyFriendRequests;

  /// No description provided for @groupAddFriend.
  ///
  /// In en, this message translates to:
  /// **'Add {name} as a friend'**
  String groupAddFriend(String name);

  /// No description provided for @groupFriendAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked {name} to be your friend'**
  String groupFriendAsked(String name);

  /// No description provided for @chatTyping.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String chatTyping(String name);

  /// No description provided for @chatStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get chatStatusSent;

  /// No description provided for @chatStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get chatStatusDelivered;

  /// No description provided for @chatStatusSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen {time}'**
  String chatStatusSeen(String time);

  /// No description provided for @chatCantSendFriend.
  ///
  /// In en, this message translates to:
  /// **'You are no longer friends, so you can\'t send messages here. You can still read them.'**
  String get chatCantSendFriend;

  /// No description provided for @errPaused.
  ///
  /// In en, this message translates to:
  /// **'Your account is paused for groups, friends and the AI friend. Your family chat, SOS and medicines still work.'**
  String get errPaused;

  /// No description provided for @errContentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Something here breaks a rule: English is needed, some text may be too long, or a question has no right answer.'**
  String get errContentInvalid;

  /// No description provided for @errMalayMissing.
  ///
  /// In en, this message translates to:
  /// **'Malay text is missing, so this course can\'t be published. Add the Malay text listed, then try again.'**
  String get errMalayMissing;

  /// No description provided for @errNotOnSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do this to your own account. Ask another admin.'**
  String get errNotOnSelf;

  /// No description provided for @errLastAdmin.
  ///
  /// In en, this message translates to:
  /// **'This is the last admin. Make someone else an admin first.'**
  String get errLastAdmin;

  /// No description provided for @errHasLinks.
  ///
  /// In en, this message translates to:
  /// **'This person is linked to family or has friends, so their role can\'t change.'**
  String get errHasLinks;

  /// No description provided for @errInUse.
  ///
  /// In en, this message translates to:
  /// **'People have started this, so it can\'t be deleted. Unpublish it instead.'**
  String get errInUse;

  /// No description provided for @errReasonInvalid.
  ///
  /// In en, this message translates to:
  /// **'Write a reason of 5 to 300 characters.'**
  String get errReasonInvalid;

  /// No description provided for @aiPaused.
  ///
  /// In en, this message translates to:
  /// **'Your account is paused, so the AI friend and the scam checker are closed for now. Your family chat, SOS and medicines still work.'**
  String get aiPaused;

  /// No description provided for @pausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is paused'**
  String get pausedTitle;

  /// No description provided for @pausedBody.
  ///
  /// In en, this message translates to:
  /// **'Your family chat, SOS, check-in and medicines still work. Groups, friends and the AI friend are closed for now. Ask the Babushka team why.'**
  String get pausedBody;

  /// No description provided for @chatCantSendPaused.
  ///
  /// In en, this message translates to:
  /// **'Your account is paused, so you can\'t write here for now. You can still read. Your family chat still works.'**
  String get chatCantSendPaused;

  /// No description provided for @chatClosedForNow.
  ///
  /// In en, this message translates to:
  /// **'This chat is closed for now. You can still read it.'**
  String get chatClosedForNow;

  /// No description provided for @adminAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminAudit;

  /// No description provided for @adminDashboardIntro.
  ///
  /// In en, this message translates to:
  /// **'How Babushka is used, from real records. Totals only: no one is named.'**
  String get adminDashboardIntro;

  /// No description provided for @adminUsersIntro.
  ///
  /// In en, this message translates to:
  /// **'Find an account, see who it is linked to, and pause it or change its role.'**
  String get adminUsersIntro;

  /// No description provided for @adminCoursesIntro.
  ///
  /// In en, this message translates to:
  /// **'Write and translate courses, lessons and quizzes, and publish them.'**
  String get adminCoursesIntro;

  /// No description provided for @adminModerationIntro.
  ///
  /// In en, this message translates to:
  /// **'Reported messages, and people stopped from writing in groups. AI friend chats are private and never shown here.'**
  String get adminModerationIntro;

  /// No description provided for @adminAuditIntro.
  ///
  /// In en, this message translates to:
  /// **'What admins and the app have done, newest first. Nobody can change it.'**
  String get adminAuditIntro;

  /// No description provided for @adminActionFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work'**
  String get adminActionFailed;

  /// No description provided for @adminClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get adminClose;

  /// No description provided for @adminReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminReason;

  /// No description provided for @adminReasonHelp.
  ///
  /// In en, this message translates to:
  /// **'5 to 300 characters. Kept in the audit log.'**
  String get adminReasonHelp;

  /// No description provided for @adminReasonWas.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String adminReasonWas(String reason);

  /// No description provided for @adminFewerThan5.
  ///
  /// In en, this message translates to:
  /// **'fewer than 5'**
  String get adminFewerThan5;

  /// No description provided for @adminFewerThan5People.
  ///
  /// In en, this message translates to:
  /// **'fewer than 5 people'**
  String get adminFewerThan5People;

  /// No description provided for @adminPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String adminPeopleCount(int count);

  /// No description provided for @adminRoleSenior.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get adminRoleSenior;

  /// No description provided for @adminRoleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get adminRoleCaregiver;

  /// No description provided for @adminRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminRoleAdmin;

  /// No description provided for @adminRoleSeniors.
  ///
  /// In en, this message translates to:
  /// **'seniors'**
  String get adminRoleSeniors;

  /// No description provided for @adminRoleCaregivers.
  ///
  /// In en, this message translates to:
  /// **'family members'**
  String get adminRoleCaregivers;

  /// No description provided for @adminRoleAdmins.
  ///
  /// In en, this message translates to:
  /// **'admins'**
  String get adminRoleAdmins;

  /// No description provided for @adminStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminStatusActive;

  /// No description provided for @adminStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get adminStatusPaused;

  /// No description provided for @adminSomeone.
  ///
  /// In en, this message translates to:
  /// **'someone'**
  String get adminSomeone;

  /// No description provided for @adminNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get adminNone;

  /// No description provided for @adminNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get adminNever;

  /// No description provided for @adminNoName.
  ///
  /// In en, this message translates to:
  /// **'(no name)'**
  String get adminNoName;

  /// No description provided for @adminOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get adminOpen;

  /// No description provided for @adminEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get adminEdit;

  /// No description provided for @adminDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminDelete;

  /// No description provided for @adminSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get adminSave;

  /// No description provided for @adminSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get adminSaved;

  /// No description provided for @adminUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Not saved yet'**
  String get adminUnsaved;

  /// No description provided for @adminDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get adminDraft;

  /// No description provided for @adminPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get adminPublished;

  /// No description provided for @adminWorkedOut.
  ///
  /// In en, this message translates to:
  /// **'Worked out at {time}'**
  String adminWorkedOut(String time);

  /// No description provided for @adminRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminRefresh;

  /// No description provided for @adminPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get adminPeopleTitle;

  /// No description provided for @adminPausedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} paused'**
  String adminPausedCount(String count);

  /// No description provided for @adminActive7d.
  ///
  /// In en, this message translates to:
  /// **'Active in the last 7 days'**
  String get adminActive7d;

  /// No description provided for @adminLessons30d.
  ///
  /// In en, this message translates to:
  /// **'Lessons finished in the last 30 days'**
  String get adminLessons30d;

  /// No description provided for @adminOpenReports.
  ///
  /// In en, this message translates to:
  /// **'Reports waiting'**
  String get adminOpenReports;

  /// No description provided for @adminNothingToReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review'**
  String get adminNothingToReview;

  /// No description provided for @adminSeeModeration.
  ///
  /// In en, this message translates to:
  /// **'See Moderation'**
  String get adminSeeModeration;

  /// No description provided for @adminMoreThanLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} more than the 7 days before'**
  String adminMoreThanLastWeek(int count);

  /// No description provided for @adminFewerThanLastWeek.
  ///
  /// In en, this message translates to:
  /// **'{count} fewer than the 7 days before'**
  String adminFewerThanLastWeek(int count);

  /// No description provided for @adminSameAsLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Same as the 7 days before'**
  String get adminSameAsLastWeek;

  /// No description provided for @adminMoreThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} more than the 30 days before'**
  String adminMoreThanLastMonth(int count);

  /// No description provided for @adminFewerThanLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{count} fewer than the 30 days before'**
  String adminFewerThanLastMonth(int count);

  /// No description provided for @adminSameAsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Same as the 30 days before'**
  String get adminSameAsLastMonth;

  /// No description provided for @adminActiveChartTitle.
  ///
  /// In en, this message translates to:
  /// **'People active each week'**
  String get adminActiveChartTitle;

  /// No description provided for @adminWeekReading.
  ///
  /// In en, this message translates to:
  /// **'Week of {week}: {people}'**
  String adminWeekReading(String week, String people);

  /// No description provided for @adminNoData.
  ///
  /// In en, this message translates to:
  /// **'No figures yet'**
  String get adminNoData;

  /// No description provided for @adminChartKeyCount.
  ///
  /// In en, this message translates to:
  /// **'Number of people'**
  String get adminChartKeyCount;

  /// No description provided for @adminChartKeyHidden.
  ///
  /// In en, this message translates to:
  /// **'1 to 4 people (exact number hidden)'**
  String get adminChartKeyHidden;

  /// No description provided for @adminActiveMeaning.
  ///
  /// In en, this message translates to:
  /// **'Active means they did something the app records: took a medicine, checked in, finished a lesson, sent a message, used the AI friend or raised an SOS. Opening the app is not recorded.'**
  String get adminActiveMeaning;

  /// No description provided for @adminShowNumbers.
  ///
  /// In en, this message translates to:
  /// **'Show the numbers'**
  String get adminShowNumbers;

  /// No description provided for @adminWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of'**
  String get adminWeekOf;

  /// No description provided for @adminPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get adminPeople;

  /// No description provided for @adminCoursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get adminCoursesTitle;

  /// No description provided for @adminNoCourses.
  ///
  /// In en, this message translates to:
  /// **'No courses yet.'**
  String get adminNoCourses;

  /// No description provided for @adminStarted.
  ///
  /// In en, this message translates to:
  /// **'Started: {count}'**
  String adminStarted(String count);

  /// No description provided for @adminFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished: {count}'**
  String adminFinished(String count);

  /// No description provided for @adminAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average quiz score: {score}%'**
  String adminAverageScore(int score);

  /// No description provided for @adminScoreHidden.
  ///
  /// In en, this message translates to:
  /// **'Average quiz score: needs 5 results'**
  String get adminScoreHidden;

  /// No description provided for @adminCoursesNote.
  ///
  /// In en, this message translates to:
  /// **'Started and finished count people. A course with fewer than 5 quiz results shows no average.'**
  String get adminCoursesNote;

  /// No description provided for @adminSafetyTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety, last 30 days'**
  String get adminSafetyTitle;

  /// No description provided for @adminSafetySos.
  ///
  /// In en, this message translates to:
  /// **'SOS raised'**
  String get adminSafetySos;

  /// No description provided for @adminSafetyCheckins.
  ///
  /// In en, this message translates to:
  /// **'“I\'m OK” check-ins'**
  String get adminSafetyCheckins;

  /// No description provided for @adminSafetyDosesTaken.
  ///
  /// In en, this message translates to:
  /// **'Medicine doses taken'**
  String get adminSafetyDosesTaken;

  /// No description provided for @adminSafetyDosesMissed.
  ///
  /// In en, this message translates to:
  /// **'Medicine doses missed'**
  String get adminSafetyDosesMissed;

  /// No description provided for @adminSafetyZoneExits.
  ///
  /// In en, this message translates to:
  /// **'Left a safe zone'**
  String get adminSafetyZoneExits;

  /// No description provided for @adminSafetySupport.
  ///
  /// In en, this message translates to:
  /// **'AI friend support alerts'**
  String get adminSafetySupport;

  /// No description provided for @adminSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Totals only. Who it was stays with their family.'**
  String get adminSafetyNote;

  /// No description provided for @adminCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Community, last 30 days'**
  String get adminCommunityTitle;

  /// No description provided for @adminCommunityGroup.
  ///
  /// In en, this message translates to:
  /// **'Messages in groups'**
  String get adminCommunityGroup;

  /// No description provided for @adminCommunityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Messages in private chats'**
  String get adminCommunityPrivate;

  /// No description provided for @adminCommunityFriends.
  ///
  /// In en, this message translates to:
  /// **'New friendships'**
  String get adminCommunityFriends;

  /// No description provided for @adminCommunityOpened.
  ///
  /// In en, this message translates to:
  /// **'Reports made'**
  String get adminCommunityOpened;

  /// No description provided for @adminCommunityClosed.
  ///
  /// In en, this message translates to:
  /// **'Reports dealt with'**
  String get adminCommunityClosed;

  /// No description provided for @adminCommunityNote.
  ///
  /// In en, this message translates to:
  /// **'Messages are counted, never read.'**
  String get adminCommunityNote;

  /// No description provided for @adminPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'A total from 1 to 4 shows as “fewer than 5”, so a small number can\'t point to one person.'**
  String get adminPrivacyNote;

  /// No description provided for @adminSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Name, email or phone'**
  String get adminSearchLabel;

  /// No description provided for @adminSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Part of a name or email, or at least 3 digits of a phone number'**
  String get adminSearchHelp;

  /// No description provided for @adminAllRoles.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get adminAllRoles;

  /// No description provided for @adminPausedOnly.
  ///
  /// In en, this message translates to:
  /// **'Paused only'**
  String get adminPausedOnly;

  /// No description provided for @adminPeopleFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one found} =1{1 person found} other{{count} people found}}'**
  String adminPeopleFound(int count);

  /// No description provided for @adminFirst200.
  ///
  /// In en, this message translates to:
  /// **'Showing the first 200. Search to narrow it down.'**
  String get adminFirst200;

  /// No description provided for @adminJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {date}'**
  String adminJoined(String date);

  /// No description provided for @adminPersonTitle.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get adminPersonTitle;

  /// No description provided for @adminPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get adminPausedTitle;

  /// No description provided for @adminPausedBody.
  ///
  /// In en, this message translates to:
  /// **'They can\'t write in groups, have friends or use the AI friend. SOS, check-in, medicines and family chat still work.'**
  String get adminPausedBody;

  /// No description provided for @adminPausedSince.
  ///
  /// In en, this message translates to:
  /// **'Since {time}, by {name}.'**
  String adminPausedSince(String time, String name);

  /// No description provided for @adminDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get adminDetails;

  /// No description provided for @adminPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get adminPhone;

  /// No description provided for @adminEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminEmail;

  /// No description provided for @adminLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get adminLanguage;

  /// No description provided for @adminJoinedLabel.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get adminJoinedLabel;

  /// No description provided for @adminLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last signed in'**
  String get adminLastSignIn;

  /// No description provided for @adminActions.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get adminActions;

  /// No description provided for @adminThisIsYou.
  ///
  /// In en, this message translates to:
  /// **'This is your own account. Another admin must make these changes.'**
  String get adminThisIsYou;

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Pause account'**
  String get adminSuspend;

  /// No description provided for @adminLift.
  ///
  /// In en, this message translates to:
  /// **'Lift the pause'**
  String get adminLift;

  /// No description provided for @adminSuspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Pause {name}\'s account?'**
  String adminSuspendTitle(String name);

  /// No description provided for @adminSuspendBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to write in groups, have friends or use the AI friend. SOS, check-in, medicines and family chat keep working. They are told their account is paused, but not your reason.'**
  String get adminSuspendBody;

  /// No description provided for @adminLiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Lift the pause on {name}\'s account?'**
  String adminLiftTitle(String name);

  /// No description provided for @adminLiftBody.
  ///
  /// In en, this message translates to:
  /// **'Groups, friends and the AI friend open again for them.'**
  String get adminLiftBody;

  /// No description provided for @adminMakeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Make admin'**
  String get adminMakeAdmin;

  /// No description provided for @adminMakeAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Make {name} an admin?'**
  String adminMakeAdminTitle(String name);

  /// No description provided for @adminMakeAdminBody.
  ///
  /// In en, this message translates to:
  /// **'They will see this console: statistics, accounts, courses, reports and the audit log. Only do this for people on the Babushka team.'**
  String get adminMakeAdminBody;

  /// No description provided for @adminRemoveAdmin.
  ///
  /// In en, this message translates to:
  /// **'Remove admin'**
  String get adminRemoveAdmin;

  /// No description provided for @adminRemoveAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} as an admin?'**
  String adminRemoveAdminTitle(String name);

  /// No description provided for @adminRemoveAdminBody.
  ///
  /// In en, this message translates to:
  /// **'They lose the console and become a family member account.'**
  String get adminRemoveAdminBody;

  /// No description provided for @adminToCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Change to family member'**
  String get adminToCaregiver;

  /// No description provided for @adminToCaregiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Change {name} to a family member account?'**
  String adminToCaregiverTitle(String name);

  /// No description provided for @adminToSenior.
  ///
  /// In en, this message translates to:
  /// **'Change to senior'**
  String get adminToSenior;

  /// No description provided for @adminToSeniorTitle.
  ///
  /// In en, this message translates to:
  /// **'Change {name} to a senior account?'**
  String adminToSeniorTitle(String name);

  /// No description provided for @adminSwitchBody.
  ///
  /// In en, this message translates to:
  /// **'For someone who picked the wrong role when signing up. Their home screen changes the next time they open the app.'**
  String get adminSwitchBody;

  /// No description provided for @adminCantSwitch.
  ///
  /// In en, this message translates to:
  /// **'Senior and family member can only be swapped before the account is linked to family or has friends.'**
  String get adminCantSwitch;

  /// No description provided for @adminLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to'**
  String get adminLinkedTo;

  /// No description provided for @adminNoLinks.
  ///
  /// In en, this message translates to:
  /// **'Not linked to anyone.'**
  String get adminNoLinks;

  /// No description provided for @adminLinkSince.
  ///
  /// In en, this message translates to:
  /// **'{role} · since {date}'**
  String adminLinkSince(String role, String date);

  /// No description provided for @adminReportsAbout.
  ///
  /// In en, this message translates to:
  /// **'Reports about them'**
  String get adminReportsAbout;

  /// No description provided for @adminNoReports.
  ///
  /// In en, this message translates to:
  /// **'No reports.'**
  String get adminNoReports;

  /// No description provided for @adminReportsMade.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{They have made no reports.} =1{They have made 1 report.} other{They have made {count} reports.}}'**
  String adminReportsMade(int count);

  /// No description provided for @adminGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get adminGroups;

  /// No description provided for @adminNotBanned.
  ///
  /// In en, this message translates to:
  /// **'They can write in groups.'**
  String get adminNotBanned;

  /// No description provided for @adminBannedSince.
  ///
  /// In en, this message translates to:
  /// **'Stopped from writing in groups since {date}'**
  String adminBannedSince(String date);

  /// No description provided for @adminLiftBan.
  ///
  /// In en, this message translates to:
  /// **'Let them write in groups'**
  String get adminLiftBan;

  /// No description provided for @adminLiftBanTitle.
  ///
  /// In en, this message translates to:
  /// **'Let {name} write in groups again?'**
  String adminLiftBanTitle(String name);

  /// No description provided for @adminLiftBanBody.
  ///
  /// In en, this message translates to:
  /// **'They can post in the groups they belong to again.'**
  String get adminLiftBanBody;

  /// No description provided for @adminPersonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Health, places and chats are not shown here. They belong to the person and the family they chose.'**
  String get adminPersonPrivacy;

  /// No description provided for @adminNewCourse.
  ///
  /// In en, this message translates to:
  /// **'New course'**
  String get adminNewCourse;

  /// No description provided for @adminEditCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get adminEditCourse;

  /// No description provided for @adminLessonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No lessons} =1{1 lesson} other{{count} lessons}}'**
  String adminLessonCount(int count);

  /// No description provided for @adminStartedBy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nobody started yet} =1{Started by 1 person} other{Started by {count} people}}'**
  String adminStartedBy(int count);

  /// No description provided for @adminNeedsMalay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 text needs Malay} other{{count} texts need Malay}}'**
  String adminNeedsMalay(int count);

  /// No description provided for @adminCatDevice.
  ///
  /// In en, this message translates to:
  /// **'Device basics'**
  String get adminCatDevice;

  /// No description provided for @adminCatSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get adminCatSafety;

  /// No description provided for @adminCatCommunication.
  ///
  /// In en, this message translates to:
  /// **'Keeping in touch'**
  String get adminCatCommunication;

  /// No description provided for @adminCatFinance.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get adminCatFinance;

  /// No description provided for @adminCatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily life'**
  String get adminCatDaily;

  /// No description provided for @adminCatHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get adminCatHealth;

  /// No description provided for @adminCourseDetails.
  ///
  /// In en, this message translates to:
  /// **'Course details'**
  String get adminCourseDetails;

  /// No description provided for @adminFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get adminFieldTitle;

  /// No description provided for @adminFieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get adminFieldSummary;

  /// No description provided for @adminFieldText.
  ///
  /// In en, this message translates to:
  /// **'Lesson text'**
  String get adminFieldText;

  /// No description provided for @adminFieldQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get adminFieldQuestion;

  /// No description provided for @adminFieldExplanation.
  ///
  /// In en, this message translates to:
  /// **'Why the right answer is right (optional)'**
  String get adminFieldExplanation;

  /// No description provided for @adminInEnglish.
  ///
  /// In en, this message translates to:
  /// **'{field} (English)'**
  String adminInEnglish(String field);

  /// No description provided for @adminInMalay.
  ///
  /// In en, this message translates to:
  /// **'{field} (Bahasa Melayu)'**
  String adminInMalay(String field);

  /// No description provided for @adminEnglishNeeded.
  ///
  /// In en, this message translates to:
  /// **'English is needed'**
  String get adminEnglishNeeded;

  /// No description provided for @adminMalayBeforePublish.
  ///
  /// In en, this message translates to:
  /// **'Needed before publishing'**
  String get adminMalayBeforePublish;

  /// No description provided for @adminCategory.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get adminCategory;

  /// No description provided for @adminMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes for the whole course'**
  String get adminMinutes;

  /// No description provided for @adminMinutesRange.
  ///
  /// In en, this message translates to:
  /// **'1 to 240 minutes'**
  String get adminMinutesRange;

  /// No description provided for @adminDifficulty.
  ///
  /// In en, this message translates to:
  /// **'How hard'**
  String get adminDifficulty;

  /// No description provided for @adminEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get adminEasy;

  /// No description provided for @adminMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get adminMedium;

  /// No description provided for @adminHarder.
  ///
  /// In en, this message translates to:
  /// **'Harder'**
  String get adminHarder;

  /// No description provided for @adminIcon.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get adminIcon;

  /// No description provided for @adminIconPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get adminIconPhone;

  /// No description provided for @adminIconShield.
  ///
  /// In en, this message translates to:
  /// **'Shield'**
  String get adminIconShield;

  /// No description provided for @adminIconChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get adminIconChat;

  /// No description provided for @adminIconBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get adminIconBank;

  /// No description provided for @adminIconTaxi.
  ///
  /// In en, this message translates to:
  /// **'Taxi'**
  String get adminIconTaxi;

  /// No description provided for @adminIconBasket.
  ///
  /// In en, this message translates to:
  /// **'Basket'**
  String get adminIconBasket;

  /// No description provided for @adminIconWalk.
  ///
  /// In en, this message translates to:
  /// **'Walking'**
  String get adminIconWalk;

  /// No description provided for @adminIconStar.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get adminIconStar;

  /// No description provided for @adminIconBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get adminIconBook;

  /// No description provided for @adminCreateDraft.
  ///
  /// In en, this message translates to:
  /// **'Create draft'**
  String get adminCreateDraft;

  /// No description provided for @adminPublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing'**
  String get adminPublishing;

  /// No description provided for @adminSeniorsSeeIt.
  ///
  /// In en, this message translates to:
  /// **'Seniors can see this course.'**
  String get adminSeniorsSeeIt;

  /// No description provided for @adminSeniorsDontSee.
  ///
  /// In en, this message translates to:
  /// **'This is a draft. Seniors don\'t see it yet.'**
  String get adminSeniorsDontSee;

  /// No description provided for @adminNeedsALesson.
  ///
  /// In en, this message translates to:
  /// **'Add at least one lesson before publishing.'**
  String get adminNeedsALesson;

  /// No description provided for @adminMalayMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Still needs Malay'**
  String get adminMalayMissingTitle;

  /// No description provided for @adminMissingCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Course title'**
  String get adminMissingCourseTitle;

  /// No description provided for @adminMissingCourseSummary.
  ///
  /// In en, this message translates to:
  /// **'Course summary'**
  String get adminMissingCourseSummary;

  /// No description provided for @adminMissingLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}: title'**
  String adminMissingLessonTitle(int n);

  /// No description provided for @adminMissingLessonText.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}: text'**
  String adminMissingLessonText(int n);

  /// No description provided for @adminMissingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}: question {q}'**
  String adminMissingQuestion(int n, int q);

  /// No description provided for @adminPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get adminPublish;

  /// No description provided for @adminUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get adminUnpublish;

  /// No description provided for @adminPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish this course?'**
  String get adminPublishTitle;

  /// No description provided for @adminPublishBody.
  ///
  /// In en, this message translates to:
  /// **'Seniors will see it in Learn straight away.'**
  String get adminPublishBody;

  /// No description provided for @adminUnpublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish this course?'**
  String get adminUnpublishTitle;

  /// No description provided for @adminUnpublishBody.
  ///
  /// In en, this message translates to:
  /// **'Seniors won\'t see it in Learn any more. Their progress and badges are kept.'**
  String get adminUnpublishBody;

  /// No description provided for @adminLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get adminLessons;

  /// No description provided for @adminAddLesson.
  ///
  /// In en, this message translates to:
  /// **'Add lesson'**
  String get adminAddLesson;

  /// No description provided for @adminNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons yet.'**
  String get adminNoLessons;

  /// No description provided for @adminLessonN.
  ///
  /// In en, this message translates to:
  /// **'Lesson {n}: {title}'**
  String adminLessonN(int n, String title);

  /// No description provided for @adminQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No quiz} =1{1 question} other{{count} questions}}'**
  String adminQuestionCount(int count);

  /// No description provided for @adminStartedByPeople.
  ///
  /// In en, this message translates to:
  /// **'Started by people, so it can\'t be deleted'**
  String get adminStartedByPeople;

  /// No description provided for @adminMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get adminMoveUp;

  /// No description provided for @adminMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get adminMoveDown;

  /// No description provided for @adminDeleteLessonTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete lesson {n}?'**
  String adminDeleteLessonTitle(int n);

  /// No description provided for @adminDeleteLessonBody.
  ///
  /// In en, this message translates to:
  /// **'The lesson and its quiz are deleted. The lessons after it move up. This can\'t be undone.'**
  String get adminDeleteLessonBody;

  /// No description provided for @adminDeleteCourse.
  ///
  /// In en, this message translates to:
  /// **'Delete course'**
  String get adminDeleteCourse;

  /// No description provided for @adminDeleteCourseHelp.
  ///
  /// In en, this message translates to:
  /// **'Only for a course nobody has started. Otherwise unpublish it.'**
  String get adminDeleteCourseHelp;

  /// No description provided for @adminDeleteCourseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this course?'**
  String get adminDeleteCourseTitle;

  /// No description provided for @adminDeleteCourseBody.
  ///
  /// In en, this message translates to:
  /// **'The course, its lessons, quizzes and badge are deleted. This can\'t be undone.'**
  String get adminDeleteCourseBody;

  /// No description provided for @adminNewLesson.
  ///
  /// In en, this message translates to:
  /// **'New lesson'**
  String get adminNewLesson;

  /// No description provided for @adminEditLesson.
  ///
  /// In en, this message translates to:
  /// **'Edit lesson {n}'**
  String adminEditLesson(int n);

  /// No description provided for @adminLessonText.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get adminLessonText;

  /// No description provided for @adminFormatHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave an empty line between paragraphs. Start a line with “- ” for a point or “1. ” for a step. Put **two stars** around words to make them bold.'**
  String get adminFormatHelp;

  /// No description provided for @adminPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get adminPreview;

  /// No description provided for @adminPreviewHelp.
  ///
  /// In en, this message translates to:
  /// **'As a senior sees it, at Large text.'**
  String get adminPreviewHelp;

  /// No description provided for @adminPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing written yet'**
  String get adminPreviewEmpty;

  /// No description provided for @adminQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get adminQuiz;

  /// No description provided for @adminNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions. A lesson without a quiz ends with a Finish button.'**
  String get adminNoQuestions;

  /// No description provided for @adminQuestionN.
  ///
  /// In en, this message translates to:
  /// **'Question {n}'**
  String adminQuestionN(int n);

  /// No description provided for @adminRemoveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove question'**
  String get adminRemoveQuestion;

  /// No description provided for @adminAnswersHelp.
  ///
  /// In en, this message translates to:
  /// **'2 to 5 answers. Pick the right one with the round button.'**
  String get adminAnswersHelp;

  /// No description provided for @adminAnswerN.
  ///
  /// In en, this message translates to:
  /// **'Answer {n}'**
  String adminAnswerN(int n);

  /// No description provided for @adminAnswerRight.
  ///
  /// In en, this message translates to:
  /// **'Answer {n} (right answer)'**
  String adminAnswerRight(int n);

  /// No description provided for @adminRightAnswerN.
  ///
  /// In en, this message translates to:
  /// **'Answer {n} is the right answer'**
  String adminRightAnswerN(int n);

  /// No description provided for @adminRemoveAnswer.
  ///
  /// In en, this message translates to:
  /// **'Remove this answer'**
  String get adminRemoveAnswer;

  /// No description provided for @adminAddAnswer.
  ///
  /// In en, this message translates to:
  /// **'Add answer'**
  String get adminAddAnswer;

  /// No description provided for @adminAddQuestion.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get adminAddQuestion;

  /// No description provided for @adminSaveLesson.
  ///
  /// In en, this message translates to:
  /// **'Save lesson'**
  String get adminSaveLesson;

  /// No description provided for @adminFixMarked.
  ///
  /// In en, this message translates to:
  /// **'Fix the fields marked in red, then save again.'**
  String get adminFixMarked;

  /// No description provided for @modShowOpen.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get modShowOpen;

  /// No description provided for @modShowDecided.
  ///
  /// In en, this message translates to:
  /// **'Dealt with'**
  String get modShowDecided;

  /// No description provided for @modShowAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get modShowAll;

  /// No description provided for @modNoneOpen.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting. Choose “Dealt with” to see earlier reports.'**
  String get modNoneOpen;

  /// No description provided for @modOpenPerson.
  ///
  /// In en, this message translates to:
  /// **'Open their page'**
  String get modOpenPerson;

  /// No description provided for @modBansTitle.
  ///
  /// In en, this message translates to:
  /// **'Stopped from writing in groups'**
  String get modBansTitle;

  /// No description provided for @modNoBans.
  ///
  /// In en, this message translates to:
  /// **'Nobody is stopped from writing in groups.'**
  String get modNoBans;

  /// No description provided for @modBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String modBy(String name);

  /// No description provided for @auditIntro.
  ///
  /// In en, this message translates to:
  /// **'Medicines, SOS and safe zones are left out: they would show a named person\'s health and places.'**
  String get auditIntro;

  /// No description provided for @auditWhat.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get auditWhat;

  /// No description provided for @auditAnything.
  ///
  /// In en, this message translates to:
  /// **'Anything'**
  String get auditAnything;

  /// No description provided for @auditWho.
  ///
  /// In en, this message translates to:
  /// **'Who did it'**
  String get auditWho;

  /// No description provided for @auditAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get auditAnyone;

  /// No description provided for @auditAnyDate.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get auditAnyDate;

  /// No description provided for @auditDates.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String auditDates(String from, String to);

  /// No description provided for @auditClearDates.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get auditClearDates;

  /// No description provided for @auditEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get auditEmpty;

  /// No description provided for @auditNewer.
  ///
  /// In en, this message translates to:
  /// **'Newer'**
  String get auditNewer;

  /// No description provided for @auditOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get auditOlder;

  /// No description provided for @auditSystem.
  ///
  /// In en, this message translates to:
  /// **'The app'**
  String get auditSystem;

  /// No description provided for @auditSuspended.
  ///
  /// In en, this message translates to:
  /// **'Paused {name}\'s account'**
  String auditSuspended(String name);

  /// No description provided for @auditUnsuspended.
  ///
  /// In en, this message translates to:
  /// **'Lifted the pause on {name}\'s account'**
  String auditUnsuspended(String name);

  /// No description provided for @auditRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed {name} from {from} to {to}'**
  String auditRoleChanged(String name, String from, String to);

  /// No description provided for @auditBanLifted.
  ///
  /// In en, this message translates to:
  /// **'Let {name} write in groups again'**
  String auditBanLifted(String name);

  /// No description provided for @auditReportRemoved.
  ///
  /// In en, this message translates to:
  /// **'Dealt with a report: removed the message'**
  String get auditReportRemoved;

  /// No description provided for @auditReportBanned.
  ///
  /// In en, this message translates to:
  /// **'Dealt with a report: removed it and stopped the sender writing in groups'**
  String get auditReportBanned;

  /// No description provided for @auditReportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dealt with a report: no action'**
  String get auditReportDismissed;

  /// No description provided for @auditMessageRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed a message'**
  String get auditMessageRemoved;

  /// No description provided for @auditCourseCreated.
  ///
  /// In en, this message translates to:
  /// **'Created the course {title}'**
  String auditCourseCreated(String title);

  /// No description provided for @auditCourseChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed the course {title}'**
  String auditCourseChanged(String title);

  /// No description provided for @auditCoursePublished.
  ///
  /// In en, this message translates to:
  /// **'Published the course {title}'**
  String auditCoursePublished(String title);

  /// No description provided for @auditCourseUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished the course {title}'**
  String auditCourseUnpublished(String title);

  /// No description provided for @auditCourseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted the course {title}'**
  String auditCourseDeleted(String title);

  /// No description provided for @auditLessonCreated.
  ///
  /// In en, this message translates to:
  /// **'Added the lesson {title} to {course}'**
  String auditLessonCreated(String title, String course);

  /// No description provided for @auditLessonChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed the lesson {title} in {course}'**
  String auditLessonChanged(String title, String course);

  /// No description provided for @auditLessonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted the lesson {title} from {course}'**
  String auditLessonDeleted(String title, String course);

  /// No description provided for @auditLessonMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved the lesson {title} in {course} from {from} to {to}'**
  String auditLessonMoved(String title, String course, String from, String to);

  /// No description provided for @auditLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked with {name}'**
  String auditLinked(String name);

  /// No description provided for @auditLinkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed the family link with {name}'**
  String auditLinkRemoved(String name);

  /// No description provided for @auditLinkChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed what family can see'**
  String get auditLinkChanged;

  /// No description provided for @auditKindSuspended.
  ///
  /// In en, this message translates to:
  /// **'Accounts paused'**
  String get auditKindSuspended;

  /// No description provided for @auditKindUnsuspended.
  ///
  /// In en, this message translates to:
  /// **'Pauses lifted'**
  String get auditKindUnsuspended;

  /// No description provided for @auditKindRole.
  ///
  /// In en, this message translates to:
  /// **'Roles changed'**
  String get auditKindRole;

  /// No description provided for @auditKindBanLifted.
  ///
  /// In en, this message translates to:
  /// **'Group bans lifted'**
  String get auditKindBanLifted;

  /// No description provided for @auditKindReport.
  ///
  /// In en, this message translates to:
  /// **'Reports dealt with'**
  String get auditKindReport;

  /// No description provided for @auditKindMessage.
  ///
  /// In en, this message translates to:
  /// **'Messages removed'**
  String get auditKindMessage;

  /// No description provided for @auditKindCourseCreated.
  ///
  /// In en, this message translates to:
  /// **'Courses created'**
  String get auditKindCourseCreated;

  /// No description provided for @auditKindCourseChanged.
  ///
  /// In en, this message translates to:
  /// **'Courses changed'**
  String get auditKindCourseChanged;

  /// No description provided for @auditKindCourseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Courses deleted'**
  String get auditKindCourseDeleted;

  /// No description provided for @auditKindCoursePublished.
  ///
  /// In en, this message translates to:
  /// **'Courses published'**
  String get auditKindCoursePublished;

  /// No description provided for @auditKindCourseUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Courses unpublished'**
  String get auditKindCourseUnpublished;

  /// No description provided for @auditKindLessonCreated.
  ///
  /// In en, this message translates to:
  /// **'Lessons added'**
  String get auditKindLessonCreated;

  /// No description provided for @auditKindLessonChanged.
  ///
  /// In en, this message translates to:
  /// **'Lessons changed'**
  String get auditKindLessonChanged;

  /// No description provided for @auditKindLessonDeleted.
  ///
  /// In en, this message translates to:
  /// **'Lessons deleted'**
  String get auditKindLessonDeleted;

  /// No description provided for @auditKindLessonMoved.
  ///
  /// In en, this message translates to:
  /// **'Lessons moved'**
  String get auditKindLessonMoved;

  /// No description provided for @auditKindPairing.
  ///
  /// In en, this message translates to:
  /// **'Family linked'**
  String get auditKindPairing;

  /// No description provided for @auditKindLink.
  ///
  /// In en, this message translates to:
  /// **'Family links changed'**
  String get auditKindLink;

  /// No description provided for @adminFilterSeniors.
  ///
  /// In en, this message translates to:
  /// **'Seniors'**
  String get adminFilterSeniors;

  /// No description provided for @adminFilterCaregivers.
  ///
  /// In en, this message translates to:
  /// **'Family members'**
  String get adminFilterCaregivers;

  /// No description provided for @adminFilterAdmins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get adminFilterAdmins;

  /// No description provided for @adminStartedByFew.
  ///
  /// In en, this message translates to:
  /// **'Started by fewer than 5 people'**
  String get adminStartedByFew;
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
