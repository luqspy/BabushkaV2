// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Babushka!';

  @override
  String get back => 'Back';

  @override
  String get settings => 'Settings';

  @override
  String get welcomeTitle => 'Welcome to Babushka!';

  @override
  String get welcomeSubtitle =>
      'Learn to use your phone, stay safe from scams, and stay close to your family.';

  @override
  String get continueAsSenior => 'I am a senior';

  @override
  String get continueAsCaregiver => 'I look after someone';

  @override
  String get continueAsAdmin => 'Administrator';

  @override
  String get previewNotice =>
      'Preview mode: this build has no server, so you can look around each role without an account. Signing in needs the server (see docs/SETUP.md).';

  @override
  String get offlineNotice =>
      'Not connected to the Babushka server. Nothing you do here is saved.';

  @override
  String get settingsDisplay => 'Display';

  @override
  String get language => 'Language';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeHint => 'Choose the size that is easiest for you to read';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get highContrast => 'High contrast';

  @override
  String get highContrastHint =>
      'Stronger colours and borders that are easier to see';

  @override
  String get seniorGreeting => 'Hello';

  @override
  String get tileImOk => 'I\'m OK today';

  @override
  String get tileImOkHint => 'Let your family know you are fine';

  @override
  String get tileMedicine => 'My medicine';

  @override
  String get tileLearn => 'Learn';

  @override
  String get tileChat => 'Family chat';

  @override
  String get tileCompanion => 'Talk to a friend';

  @override
  String get tileScamCheck => 'Is this a scam?';

  @override
  String get tileScamCheckHint =>
      'Got a strange message or call? Check it here';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosHint => 'Press and hold for help';

  @override
  String get sosKeepHolding => 'Keep holding…';

  @override
  String get sosTapHint =>
      'Hold your finger on the button for 2 seconds to call for help.';

  @override
  String get caregiverGreeting => 'People you look after';

  @override
  String get caregiverEmptyTitle => 'No one linked yet';

  @override
  String get caregiverEmpty =>
      'Ask your family member to open Babushka and show you their 6-digit code. They decide what you can see.';

  @override
  String get addSenior => 'Link a family member';

  @override
  String get adminConsoleTitle => 'Babushka! Admin';

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String get adminUsers => 'Users';

  @override
  String get adminCourses => 'Courses';

  @override
  String get adminModeration => 'Moderation';

  @override
  String get notReadyTitle => 'Not ready yet';

  @override
  String notReadyBody(int sprint) {
    return 'This part of Babushka is still being built. It is planned for Sprint $sprint.';
  }

  @override
  String get whatItWillDo => 'What it will do';

  @override
  String get plannedCheckIn =>
      'Tap once a day to tell your family you are OK. If you forget, they get a gentle reminder to check on you.';

  @override
  String get plannedMedicine =>
      'See today\'s medicines, get a reminder at the right time, and tick each dose. Your caregiver can see if a dose was missed.';

  @override
  String get plannedSos =>
      'Alerts your caregivers straight away with your location, and gives you big buttons to call them or 999.';

  @override
  String get plannedLearn =>
      'Short, simple lessons on using your phone, WhatsApp and online banking, and on spotting scams.';

  @override
  String get plannedScamCheck =>
      'Paste a message you are unsure about. Babushka explains whether it looks like a scam and what to do next.';

  @override
  String get plannedCompanion =>
      'A friendly AI to chat with when you feel lonely. It does not give medical advice.';

  @override
  String get plannedFamilyChat =>
      'Send messages to your family, and join friendly groups with other Babushka members.';

  @override
  String get plannedAdminDashboard =>
      'Platform statistics calculated from real usage: active users, lessons completed, alerts raised.';

  @override
  String get plannedAdminUsers =>
      'Find, edit and suspend senior, caregiver and admin accounts, and see who is linked to whom.';

  @override
  String get plannedAdminCourses =>
      'Write, translate and publish courses, lessons and quizzes.';

  @override
  String get plannedAdminModeration =>
      'Review reported messages and AI conversations flagged by the safety checks.';

  @override
  String get open => 'Open';

  @override
  String get selected => 'Selected';

  @override
  String get seniorSubtitle => 'What would you like to do?';

  @override
  String get tileMedicineHint => 'Today\'s medicines and reminders';

  @override
  String get tileLearnHint => 'Short lessons on using your phone';

  @override
  String get tileChatHint => 'Send messages to your family';

  @override
  String get tileCompanionHint => 'A friendly chat when you feel lonely';

  @override
  String get welcomeSeniorHint => 'Use Babushka for yourself';

  @override
  String get welcomeCaregiverHint => 'Help a parent or relative stay safe';

  @override
  String get previewTitle => 'Preview';

  @override
  String get caregiverStepsTitle => 'How linking works';

  @override
  String get caregiverSteps =>
      '1. Your family member opens Babushka and taps \"My family\".\n2. They show you their 6-digit code or QR code.\n3. You type the code here, or scan the QR code.';

  @override
  String get colours => 'Colours';

  @override
  String get standardColours => 'Standard colours';

  @override
  String get standardColoursHint => 'Softer colours and lighter borders';

  @override
  String get reminders => 'Reminders';

  @override
  String get plannedReminders =>
      'See today\'s reminders in one place: medicine times and your daily \"I\'m OK\" check-in.';

  @override
  String get welcomeLead => 'Welcome to';

  @override
  String get navHome => 'Home';

  @override
  String get navMedicine => 'Medicine';

  @override
  String get navAiFriend => 'AI friend';

  @override
  String get seniorNavLabel => 'Main menu';

  @override
  String get createAccount => 'Create an account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get whoIsAccountFor => 'Who is this account for?';

  @override
  String get accountForMe => 'For me';

  @override
  String get accountForMeHint =>
      'I want help with my phone, medicine and family';

  @override
  String get accountForCaregiver => 'I look after someone';

  @override
  String get accountForCaregiverHint => 'I want to help a parent or relative';

  @override
  String get askName => 'What should we call you?';

  @override
  String get nameLabel => 'Your name';

  @override
  String get nameHint => 'For example: Siti';

  @override
  String get nameRequired => 'Please type your name';

  @override
  String get askPhone => 'What is your mobile number?';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get phoneHint => 'For example: 012-345 6789';

  @override
  String get phoneInvalid =>
      'That is not a Malaysian mobile number. It should start with 01 and have 10 or 11 digits.';

  @override
  String get useEmailInstead => 'Use email instead';

  @override
  String get usePhoneInstead => 'Use mobile number instead';

  @override
  String get sendCode => 'Send me a code';

  @override
  String get sending => 'Sending…';

  @override
  String get askCode => 'Type the 6-digit code';

  @override
  String codeSentTo(String phone) {
    return 'We sent a code by SMS to $phone.';
  }

  @override
  String get codeNeverShare =>
      'Never share this code with anyone. Babushka will never ask for it by phone.';

  @override
  String get codeLabel => '6-digit code';

  @override
  String get confirm => 'Confirm';

  @override
  String get checking => 'Checking…';

  @override
  String get resendCode => 'Send a new code';

  @override
  String get codeResent => 'A new code is on its way.';

  @override
  String get smsDemoTitle => 'Demo: SMS is not connected';

  @override
  String get smsDemoBody =>
      'No text message is sent. Sign in with 012-000 0001 (senior) or 012-000 0002 (caregiver), or try signing up with 012-000 0003. The code is always 123456.';

  @override
  String get askEmail => 'What is your email?';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailInvalid => 'Please check the email address';

  @override
  String get askNewPassword => 'Choose a password';

  @override
  String get askPassword => 'Type your password';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordRule => 'At least 8 characters';

  @override
  String get passwordTooShort => 'Please use at least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get next => 'Next';

  @override
  String get errWrongPassword =>
      'The email or password is not right. Please try again.';

  @override
  String get errNoAccount =>
      'We couldn\'t find an account. Check the details, or create an account.';

  @override
  String get errAlreadyRegistered =>
      'An account already uses this. Try signing in instead.';

  @override
  String get errWrongCode =>
      'That code is not right or has expired. Check the SMS, or send a new code.';

  @override
  String get errSmsNotSent =>
      'We couldn\'t send the SMS. Please try again later.';

  @override
  String get errSmsNotSentDemo =>
      'We couldn\'t send the SMS: this demo has no SMS service, so only the demo numbers work.';

  @override
  String get errPairingInvalid =>
      'That code didn\'t work. It may have expired or been used. Ask your family member for a new one.';

  @override
  String get errTooManyAttempts =>
      'Too many tries. Please wait an hour, then try again.';

  @override
  String get errWeakPassword =>
      'Please choose a stronger password: at least 8 characters and not a common word.';

  @override
  String get errOffline =>
      'No internet connection. Check your Wi-Fi or mobile data, then try again.';

  @override
  String get errUnknown => 'Something went wrong. Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get starting => 'Opening Babushka…';

  @override
  String get startingError => 'We couldn\'t open your account.';

  @override
  String get consentLead => 'Before you start';

  @override
  String get consentTitle => 'Your privacy';

  @override
  String get consentPoint1 =>
      'Your information is kept safe and used only to run Babushka.';

  @override
  String get consentPoint2 =>
      'Family members see only what you allow. You can change this any time.';

  @override
  String get consentPoint3 =>
      'We never sell your information or use it to train AI.';

  @override
  String get consentReadMore => 'Read the full notice';

  @override
  String get consentHideFull => 'Hide the full notice';

  @override
  String get consentFull =>
      'This notice follows Malaysia\'s Personal Data Protection Act 2010.\n\nWhat we keep: your name, phone number or email, your settings, and what you choose to add later, such as medicines, check-ins and messages.\n\nWhy: to run Babushka for you and the family members you link.\n\nWho sees it: you, the family members you link (only what you allow), and Babushka administrators when they need to keep the service safe.\n\nYour rights: you can see and correct your information, change what family can see, or stop using Babushka at any time.';

  @override
  String get agree => 'I agree';

  @override
  String get notNow => 'Not now';

  @override
  String get consentDeclined =>
      'You have not agreed, so you are signed out. You can come back any time.';

  @override
  String get myFamily => 'My family';

  @override
  String get myFamilyHint => 'Show your code so family can link';

  @override
  String get yourCode => 'Your code';

  @override
  String get codeHowTo =>
      'Ask your family member to open Babushka, tap \"Link a family member\" and type this code.';

  @override
  String codeValidFor(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Valid for $minutes more minutes',
      one: 'Valid for 1 more minute',
    );
    return '$_temp0';
  }

  @override
  String get codeExpired => 'This code has expired.';

  @override
  String get newCode => 'Get a new code';

  @override
  String get shareWhatsApp => 'Share by WhatsApp';

  @override
  String whatsAppMessage(String code) {
    return 'My Babushka code is $code. Open Babushka, tap \"Link a family member\" and type it in. It works for 15 minutes.';
  }

  @override
  String qrLabel(String code) {
    return 'QR code for $code';
  }

  @override
  String get linkedFamily => 'Linked family';

  @override
  String get noFamilyYet => 'No one is linked yet.';

  @override
  String whatTheySee(String name) {
    return 'What $name can see';
  }

  @override
  String get tapToChange => 'Tap to change what they can see';

  @override
  String get permHealth => 'Health';

  @override
  String get permHealthDesc =>
      'Your medicines, whether you took them, and your daily \"I\'m OK\".';

  @override
  String get permLocation => 'Location';

  @override
  String get permLocationDesc =>
      'Where you are, and a message when you leave a safe place. Off until you turn it on.';

  @override
  String get permAlerts => 'Alerts';

  @override
  String get permAlertsDesc =>
      'A message when you press SOS or miss your daily check-in.';

  @override
  String get permOn => 'On';

  @override
  String get permOff => 'Off';

  @override
  String get permSaved => 'Saved';

  @override
  String removePerson(String name) {
    return 'Remove $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String removePersonBody(String name) {
    return '$name will no longer see anything about you. You can link again later with a new code.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get cancel => 'Cancel';

  @override
  String get linkAnother => 'Link another family member';

  @override
  String get enterCodeTitle => 'Type their code';

  @override
  String get enterCodeHelp =>
      'Ask your family member to open Babushka and tap \"My family\". Their 6-digit code is on that screen.';

  @override
  String get relationshipLabel => 'How are you related? (optional)';

  @override
  String get relationshipHint => 'For example: Daughter';

  @override
  String get link => 'Link';

  @override
  String get linking => 'Linking…';

  @override
  String get scanQr => 'Scan their QR code';

  @override
  String get scanQrHelp => 'Point your camera at the QR code on their screen.';

  @override
  String get cameraUnavailable =>
      'The camera isn\'t available. Please type the code instead.';

  @override
  String linkedTo(String name) {
    return 'You are now linked to $name';
  }

  @override
  String linkedToBody(String name) {
    return '$name decides what you can see. You will find them on your home screen.';
  }

  @override
  String get done => 'Done';

  @override
  String sharesWithYou(String name) {
    return 'What $name shares with you';
  }

  @override
  String callPerson(String name) {
    return 'Call $name';
  }

  @override
  String get seniorDetailPlanned =>
      'Their medicines, daily check-ins and SOS alerts will appear here in Sprint 2.';

  @override
  String removeLinkWith(String name) {
    return 'Remove link with $name';
  }

  @override
  String removeLinkTitle(String name) {
    return 'Remove the link with $name?';
  }

  @override
  String removeLinkBody(String name) {
    return 'You will no longer see anything about $name. They can link you again with a new code.';
  }

  @override
  String get account => 'Account';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get needsAccountTitle => 'Needs an account';

  @override
  String get needsAccountBody =>
      'Linking family members needs a signed-in account. This preview is not connected to the server.';
}
