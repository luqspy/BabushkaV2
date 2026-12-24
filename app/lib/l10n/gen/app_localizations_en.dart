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
  String get tileChat => 'Messages';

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
  String get tileChatHint => 'Chat with family and friends';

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
      'This needs a signed-in account. This preview is not connected to the server, so it cannot save anything.';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved.';

  @override
  String savedFamilySees(String names) {
    return 'Saved. $names can see it.';
  }

  @override
  String get saveChanges => 'Save changes';

  @override
  String get change => 'Change';

  @override
  String get undo => 'Undo';

  @override
  String get optional => 'You can skip this.';

  @override
  String get today => 'Today';

  @override
  String get loading => 'Loading…';

  @override
  String get backToHome => 'Back to home';

  @override
  String get statusUnavailable =>
      'Couldn\'t load today\'s news. Open to try again.';

  @override
  String get everyDay => 'Every day';

  @override
  String get onlySomeDays => 'Only on some days';

  @override
  String checkInAsk(String names) {
    return 'Tap the button to let $names know you are fine today.';
  }

  @override
  String get checkInAskNoFamily =>
      'Tap the button once a day to say you are fine. Link a family member in My family so someone can see it.';

  @override
  String checkInThanks(String name) {
    return 'Thank you, $name';
  }

  @override
  String get checkInThanksPlain => 'Thank you';

  @override
  String checkInDoneFamily(String names) {
    return '$names can see that you are OK today.';
  }

  @override
  String get checkInDoneNoFamily =>
      'Your check-in is saved. No family member is linked to see it yet.';

  @override
  String checkedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String checkInDoneHint(String time) {
    return 'Done at $time. Thank you.';
  }

  @override
  String get moodQuestion => 'How are you feeling?';

  @override
  String get moodVeryGood => 'Very good';

  @override
  String get moodGood => 'Good';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodNotGood => 'Not so good';

  @override
  String get moodBad => 'Bad';

  @override
  String get checkInNoteLabel => 'Anything to tell your family?';

  @override
  String get checkInNoteHint => 'For example: My knee hurts a little today';

  @override
  String get checkInSection => 'Daily check-in';

  @override
  String checkInWaiting(String time) {
    return 'Not checked in yet. Expected by $time.';
  }

  @override
  String checkInMissed(String time) {
    return 'Missed today\'s check-in (due by $time)';
  }

  @override
  String checkInMissedHelp(String name) {
    return 'It may be nothing, but it is worth giving $name a call.';
  }

  @override
  String get checkInNotShared => 'Check-ins are not shared with you';

  @override
  String checkInDueBy(String time) {
    return 'Expected each day by $time';
  }

  @override
  String get changeCheckInTime => 'Change check-in time';

  @override
  String get checkInTimePickerTitle => 'Expect the check-in by';

  @override
  String moodToday(String mood) {
    return 'Feeling: $mood';
  }

  @override
  String noteToday(String note) {
    return 'Note: $note';
  }

  @override
  String notSharedAlerts(String name) {
    return '$name has not turned on alerts for you, so check-ins and SOS alerts are not shown.';
  }

  @override
  String notSharedHealth(String name) {
    return '$name has not shared health with you, so medicines are not shown.';
  }

  @override
  String get myMedicines => 'My medicines';

  @override
  String theirMedicines(String name) {
    return '$name\'s medicines';
  }

  @override
  String get medicineSection => 'Medicines';

  @override
  String get noMedicinesTitle => 'No medicines yet';

  @override
  String get noMedicinesBody =>
      'Add your medicines so Babushka can remind you at the right time. A family member can also add them for you.';

  @override
  String noMedicinesTheirs(String name) {
    return 'No medicines added for $name yet. You can add them here.';
  }

  @override
  String get noDosesToday => 'No medicine to take today.';

  @override
  String get addMedicine => 'Add a medicine';

  @override
  String get changeMedicine => 'Change medicine';

  @override
  String get changeMyMedicines => 'Add or change my medicines';

  @override
  String get manageMedicines => 'Add or change medicines';

  @override
  String get iTookIt => 'I took it';

  @override
  String doseTakenAt(String time) {
    return 'Taken at $time';
  }

  @override
  String get doseUpcoming => 'Not yet time';

  @override
  String get doseLate => 'Not taken yet';

  @override
  String get doseMissed => 'Missed';

  @override
  String doseOpensAt(String time) {
    return 'You can mark it from $time';
  }

  @override
  String doseOpenUntil(String time) {
    return 'You can mark it until $time';
  }

  @override
  String doseClosedAt(String time) {
    return 'Too late to mark it. The time ended at $time';
  }

  @override
  String pillOfColour(String colour) {
    return '$colour pill';
  }

  @override
  String get pillWhite => 'White';

  @override
  String get pillYellow => 'Yellow';

  @override
  String get pillOrange => 'Orange';

  @override
  String get pillPink => 'Pink';

  @override
  String get pillRed => 'Red';

  @override
  String get pillBlue => 'Blue';

  @override
  String get pillGreen => 'Green';

  @override
  String get pillBrown => 'Brown';

  @override
  String get pillPurple => 'Purple';

  @override
  String get pillLookLabel => 'Which looks most like your pill?';

  @override
  String get pillLookHint =>
      'The pictures show the shape and colour only, not your exact medicine.';

  @override
  String get pillLookNone => 'None of these';

  @override
  String get chosen => 'Chosen';

  @override
  String get pillLookWhiteLong => 'White long pill';

  @override
  String get pillLookWhiteRound => 'White round pill';

  @override
  String get pillLookWhiteOval => 'White oval pill';

  @override
  String get pillLookWhiteHexagon => 'White six-sided pill';

  @override
  String get pillLookYellowRound => 'Yellow round pill';

  @override
  String get pillLookYellowOval => 'Yellow oval pill';

  @override
  String get pillLookPinkRound => 'Pink round pill';

  @override
  String get pillLookRedRound => 'Red round pill';

  @override
  String get pillLookOrangeRound => 'Orange round pill';

  @override
  String get pillLookBlueLong => 'Blue long pill';

  @override
  String get pillLookGreenLong => 'Green long pill';

  @override
  String get pillLookPurpleOval => 'Purple oval pill';

  @override
  String get pillLookBrownRound => 'Brown round pill';

  @override
  String get pillLookRedYellowCapsule => 'Red and yellow capsule';

  @override
  String get medicineNameLabel => 'Medicine name';

  @override
  String get medicineNameHint => 'For example: Metformin';

  @override
  String get medicineNameRequired => 'Please write the medicine\'s name.';

  @override
  String get medicineDoseLabel => 'How much (you can skip this)';

  @override
  String get medicineDoseHint => 'For example: 500 mg, or 1 tablet';

  @override
  String get medicineTimesLabel => 'What time?';

  @override
  String get medicineTimesHint => 'The phone reminds you at each time.';

  @override
  String get medicineTimeRequired => 'Please add at least one time.';

  @override
  String get medicineDaysLabel => 'Which days?';

  @override
  String get medicineDaysRequired => 'Please choose at least one day.';

  @override
  String get medicineNotesLabel => 'How to take it (you can skip this)';

  @override
  String get medicineNotesHint => 'For example: Take with food';

  @override
  String get medicineNotFound => 'This medicine has been stopped or removed.';

  @override
  String get addTime => 'Add a time';

  @override
  String timeLabel(String time) {
    return 'Time: $time';
  }

  @override
  String changeTime(String time) {
    return 'Change $time';
  }

  @override
  String removeTime(String time) {
    return 'Remove $time';
  }

  @override
  String get stopMedicine => 'Stop this medicine';

  @override
  String get stopMedicineHint =>
      'Stopped taking it? Stop it here. Past doses stay in the history.';

  @override
  String stopMedicineTitle(String name) {
    return 'Stop $name?';
  }

  @override
  String get stopMedicineBody =>
      'There will be no more reminders for it. Past doses stay in the history.';

  @override
  String get keepMedicine => 'Keep it';

  @override
  String adherenceWeek(int taken, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$taken of $total doses taken in the last 7 days',
      one: '$taken of 1 dose taken in the last 7 days',
    );
    return '$_temp0';
  }

  @override
  String get adherenceNone => 'No doses to count yet this week.';

  @override
  String get reminderChannel => 'Medicine reminders';

  @override
  String get alertChannel => 'SOS alerts';

  @override
  String get reminderTaken => 'Taken';

  @override
  String get reminderSnooze => 'Remind me in 10 min';

  @override
  String get reminderBodyDefault => 'Time for your medicine';

  @override
  String get reminderTimes => 'When your phone will remind you';

  @override
  String get remindersOnTitle => 'Reminders are on';

  @override
  String get remindersOnBody =>
      'Your phone will ring at each medicine time, even when Babushka is closed.';

  @override
  String get remindersOffTitle => 'Reminders are off';

  @override
  String get remindersOffBody =>
      'Turn them on so your phone rings when it is time for your medicine.';

  @override
  String get remindersWhy =>
      'Babushka needs your permission to ring at medicine times. Your phone will ask you next. Tap Allow.';

  @override
  String get remindersDenied =>
      'Your phone did not allow reminders. You can turn them on in your phone\'s Settings, under Notifications, then Babushka.';

  @override
  String get remindersWebTitle => 'Reminders ring on the phone app';

  @override
  String get remindersWebBody =>
      'This web version of Babushka cannot ring. Install Babushka on your phone to get medicine reminders.';

  @override
  String get turnOnReminders => 'Turn on reminders';

  @override
  String get sendTestReminder => 'Send a test reminder';

  @override
  String get testReminderTitle => 'This is a test reminder';

  @override
  String get testReminderBody => 'Your medicine reminders will look like this.';

  @override
  String get testReminderSent => 'Sent. Look at the top of your screen.';

  @override
  String sosCountdown(String names, int seconds) {
    return 'Alerting $names in $seconds…';
  }

  @override
  String sosCountdownNoFamily(int seconds) {
    return 'Sending your SOS in $seconds…';
  }

  @override
  String get sosCancel => 'Cancel, I\'m OK';

  @override
  String get sosSending => 'Sending your alert…';

  @override
  String get sosFailed =>
      'Your alert could not be sent. Try again, or call 999 now.';

  @override
  String get sosActiveTitle => 'Your SOS is on';

  @override
  String sosSentTo(String names) {
    return '$names has been alerted';
  }

  @override
  String get sosSentNoFamily => 'Your SOS is saved';

  @override
  String sosSentAt(String time) {
    return 'Sent at $time.';
  }

  @override
  String get sosSeenInApp =>
      'They see it in their Babushka app. Call them or 999 below.';

  @override
  String get sosNoFamilyBody =>
      'No family member gets your alerts yet. If you need help now, call 999.';

  @override
  String get callEmergency => 'Call 999 (emergency)';

  @override
  String get sosImSafe => 'I\'m safe now';

  @override
  String get sosKeepOn => 'Keep SOS on';

  @override
  String get sosEndTitle => 'Are you safe now?';

  @override
  String get sosEndBody =>
      'This ends the SOS and tells your family you are safe.';

  @override
  String get sosEndedTitle => 'Glad you are safe';

  @override
  String sosEndedBody(String names) {
    return 'Your SOS has ended. $names can see that you are safe.';
  }

  @override
  String get sosEndedBodyNoFamily => 'Your SOS has ended.';

  @override
  String get sosOpenTitle => 'Your SOS is on';

  @override
  String get sosOpenHint => 'Open to call for help or to say you are safe';

  @override
  String sosAlertTitle(String name) {
    return '$name pressed SOS';
  }

  @override
  String sosAlertBody(String time) {
    return 'At $time. Call now to check on them.';
  }

  @override
  String sosPressedAt(String time) {
    return 'Pressed SOS at $time';
  }

  @override
  String get sosResolve => 'Mark as dealt with';

  @override
  String sosResolveTitle(String name) {
    return 'Has $name been helped?';
  }

  @override
  String sosResolveBody(String name) {
    return 'This ends the SOS for everyone. Only do this once you know $name is safe.';
  }

  @override
  String get myLocation => 'My location';

  @override
  String get locationTitle => 'Location';

  @override
  String get onlyYouSeeLocation => 'Only you can see where you are';

  @override
  String get onlyYouSeeLocationBody =>
      'Your family cannot see your location. If you like, you can share it with them below.';

  @override
  String familySeesLocation(String names) {
    return '$names can see where you are';
  }

  @override
  String get familySeesLocationBody =>
      'They are told when you arrive at or leave a safe place, and they can see you on a map. You can stop this at any time.';

  @override
  String get chooseWhoSees => 'Choose who can see it';

  @override
  String get changeWhoSees => 'Change who can see it';

  @override
  String get stopSharing => 'Stop sharing with everyone';

  @override
  String get stopSharingTitle => 'Stop sharing your location?';

  @override
  String stopSharingBody(String names) {
    return '$names will no longer see where you are, and will not be told when you arrive at or leave a safe place.';
  }

  @override
  String get sharingOnWaiting => 'Sharing is on. Finding your location…';

  @override
  String sharingOnSent(String ago) {
    return 'Sharing is on. Last sent $ago.';
  }

  @override
  String get sharingBackgroundNote =>
      'While sharing, your phone shows a small notice at the top saying so.';

  @override
  String get sharingBrowserNote =>
      'In a web browser, your location is only sent while this page is open.';

  @override
  String get phoneNotSharingTitle => 'Your phone is not sharing yet';

  @override
  String phoneNotSharingBody(String name) {
    return 'You turned on Location for $name, but this phone has not let Babushka use your location yet.';
  }

  @override
  String get allowLocationWhy =>
      'Your phone will ask if Babushka may use your location. Babushka uses it only to show your family where you are, and to add it to an SOS.';

  @override
  String get allowLocation => 'Allow location';

  @override
  String get locationBlocked =>
      'Location is turned off for Babushka in your phone\'s settings. Open the settings, choose Location, then Allow.';

  @override
  String get locationServiceOff =>
      'Your phone\'s location (GPS) is switched off. Turn it on in your phone\'s settings.';

  @override
  String get openPhoneSettings => 'Open phone settings';

  @override
  String get safePlaces => 'Safe places';

  @override
  String get safePlacesSeniorHint =>
      'Your family is told when you arrive at or leave these places.';

  @override
  String get noSafePlacesSenior =>
      'No safe places yet. Your family can add them, such as your home or clinic.';

  @override
  String get sosSendsLocation =>
      'When you press SOS, your location is sent with the alert, if your phone allows it.';

  @override
  String get sharingNoticeTitle => 'Babushka is sharing your location';

  @override
  String sharingNoticeBody(String names) {
    return '$names can see where you are. To stop, open My location.';
  }

  @override
  String locationNotShared(String name) {
    return '$name does not share their location with you.';
  }

  @override
  String get noLocationYet => 'No location yet';

  @override
  String noLocationYetBody(String name) {
    return '$name\'s phone has not sent a location yet. It sends one while Babushka is open and the phone allows location.';
  }

  @override
  String atZone(String zone) {
    return 'At $zone';
  }

  @override
  String distanceFromZone(String distance, String zone) {
    return '$distance from $zone';
  }

  @override
  String get locationReceived => 'Location received';

  @override
  String lastSeen(String ago) {
    return 'Last seen $ago.';
  }

  @override
  String batteryLevel(int pct) {
    return 'Battery $pct%.';
  }

  @override
  String accurateTo(String distance) {
    return 'Accurate to about $distance.';
  }

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String todayAt(String time) {
    return 'today at $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'yesterday at $time';
  }

  @override
  String dayAt(String day, String time) {
    return '$day at $time';
  }

  @override
  String metres(int metres) {
    return '$metres m';
  }

  @override
  String kilometres(String km) {
    return '$km km';
  }

  @override
  String zoneSmall(String size) {
    return 'Small ($size)';
  }

  @override
  String zoneMedium(String size) {
    return 'Medium ($size)';
  }

  @override
  String zoneLarge(String size) {
    return 'Large ($size)';
  }

  @override
  String get zoneOwnShape => 'Own shape';

  @override
  String get zoneShapeCircle => 'A circle around one spot';

  @override
  String get zoneShapeDrawn => 'Draw my own shape';

  @override
  String get zoneShapeDrawnHint =>
      'For a place that isn\'t round, like a housing area or a park.';

  @override
  String drawShapeHint(int min, int max) {
    return 'Tap the map at each corner of the place, going around it in order. Use $min to $max corners.';
  }

  @override
  String get noCornersYet => 'No corners yet.';

  @override
  String cornersSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count corners so far',
      one: '1 corner so far',
    );
    return '$_temp0';
  }

  @override
  String get undoLastCorner => 'Undo last corner';

  @override
  String get startAgain => 'Start again';

  @override
  String get moveMapHint =>
      'To draw somewhere else, move the map or use the buttons below.';

  @override
  String tooManyCorners(int max) {
    return 'That\'s the most corners a place can have ($max). Undo one to move it.';
  }

  @override
  String cornersNeeded(int min) {
    return 'Tap at least $min corners on the map.';
  }

  @override
  String get cornersCrossing =>
      'Two sides cross. Undo the last corner, or start again and tap the corners in order around the place.';

  @override
  String get shapeTooThin =>
      'This shape is too thin. Make it at least about 50 m wide, so the phone\'s location can tell inside from outside.';

  @override
  String get shapeTooBig =>
      'This shape is too big. Keep every corner within 5 km of its middle.';

  @override
  String get drawnShapeNeedsMap =>
      'This place has its own shape, drawn on a map. The map isn\'t available here, so the shape stays as it is. You can still change the name or remove it.';

  @override
  String zoneArrived(String name, String zone, String when) {
    return '$name arrived at $zone $when';
  }

  @override
  String zoneLeft(String name, String zone, String when) {
    return '$name left $zone $when';
  }

  @override
  String get zoneArrivedHint => 'Tap to see them on the map.';

  @override
  String get zoneLeftHint => 'Tap to see where they are now, or call them.';

  @override
  String get seeOnMap => 'See on map';

  @override
  String safePlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Safe places ($count)',
      one: 'Safe places (1)',
      zero: 'Add safe places',
    );
    return '$_temp0';
  }

  @override
  String whereIs(String name) {
    return 'Where is $name?';
  }

  @override
  String get mapNotSetUpTitle => 'No map in this version';

  @override
  String get mapNotSetUpBody =>
      'This copy of Babushka was built without a Google Maps key, so no map is drawn. Where they are is written below.';

  @override
  String sosSentFromHere(String time) {
    return 'SOS sent at $time from the red pin';
  }

  @override
  String get getDirections => 'Get directions';

  @override
  String noSafePlaces(String name) {
    return 'No safe places for $name yet. Add their home, clinic or mosque, and you will be told when they arrive or leave.';
  }

  @override
  String get noSafePlacesTitle => 'No safe places yet';

  @override
  String get changeSafePlaces => 'Change safe places';

  @override
  String get recentMovements => 'Last 7 days';

  @override
  String get noRecentMovements =>
      'No arrivals or departures in the last 7 days.';

  @override
  String get locationKeptFor => 'Locations are deleted after 30 days.';

  @override
  String get hereNow => 'Here now';

  @override
  String get notHere => 'Not here';

  @override
  String get notKnownYet => 'Not known yet';

  @override
  String safePlacesFor(String name) {
    return '$name\'s safe places';
  }

  @override
  String safePlacesCaregiverHint(String name) {
    return 'You are told when $name arrives at or leaves one of these places.';
  }

  @override
  String get addSafePlace => 'Add a safe place';

  @override
  String get changeSafePlace => 'Change safe place';

  @override
  String get zoneNameLabel => 'Name of the place';

  @override
  String get zoneNameHint => 'For example: Home';

  @override
  String get zoneNameRequired => 'Please give the place a name.';

  @override
  String get zonePlaceRequired =>
      'Please choose where the place is, using one of the buttons above.';

  @override
  String get whereIsIt => 'Where is it?';

  @override
  String get noPlaceChosen => 'Not chosen yet.';

  @override
  String get placeSavedBefore => 'Where it was saved';

  @override
  String get placeFromMap => 'Where you tapped on the map';

  @override
  String get placeFromMyPosition => 'Where you are now';

  @override
  String placeFromSenior(String name) {
    return 'Where $name was last seen';
  }

  @override
  String useSeniorPosition(String name) {
    return 'Use where $name is';
  }

  @override
  String get useMyPosition => 'Use where I am now';

  @override
  String get cannotUseMyPosition =>
      'Your phone has not allowed Babushka to use your location. Use another way below.';

  @override
  String get cannotFindMyPosition =>
      'Could not find where you are. Try again outside, or use another way.';

  @override
  String get addressLabel => 'Or type an address';

  @override
  String get addressHint => 'For example: 12 Jalan Masjid, Gelugor';

  @override
  String get findAddress => 'Find this address';

  @override
  String get addressNotFound =>
      'No place found for that address. Check the spelling, or add the town.';

  @override
  String useThisAddress(String label) {
    return 'Use: $label';
  }

  @override
  String get addressSearchPhoneOnly =>
      'Typing an address works in the phone app. Here, use a position or tap the map.';

  @override
  String get addressSearchPhoneOnlyNoMap =>
      'Typing an address works in the phone app. Here, use where they are or where you are.';

  @override
  String zoneOnMap(String zone, String size) {
    return '$zone, $size, shown on the map';
  }

  @override
  String get howBig => 'How big is it?';

  @override
  String howBigHint(String name) {
    return 'Pick a size that covers the whole place, so $name moving around inside it is not reported.';
  }

  @override
  String get removeZone => 'Remove this place';

  @override
  String removeZoneTitle(String zone, String name) {
    return 'Remove $zone from $name\'s safe places?';
  }

  @override
  String removeZoneBody(String name) {
    return 'You will no longer be told when $name arrives at or leaves it.';
  }

  @override
  String get zoneGone => 'This safe place has been removed.';

  @override
  String get sosLocationSent => 'Your location was sent with the alert.';

  @override
  String get sosLocationNotSent =>
      'Your location was not sent: this phone does not allow it.';

  @override
  String get sosHasLocation => 'Their location was sent with the alert.';

  @override
  String get sosNoLocationForCaregiver => 'No location came with this alert.';

  @override
  String get notSharedWithYou => 'Not shared with you';

  @override
  String dosesMissedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doses missed today',
      one: '1 dose missed today',
    );
    return '$_temp0';
  }

  @override
  String get sharesNothing => 'Nothing shared yet';

  @override
  String sharesList(String list) {
    return 'Shares: $list';
  }

  @override
  String get learnIntro =>
      'Short lessons you can read or listen to. Take your time: you can stop and carry on whenever you like.';

  @override
  String get continueLearning => 'Carry on learning';

  @override
  String continueNext(String lesson) {
    return 'Next: $lesson';
  }

  @override
  String get myBadges => 'My badges';

  @override
  String badgesCount(int earned, int total) {
    return '$earned of $total earned';
  }

  @override
  String get coursesHeading => 'Courses';

  @override
  String courseNotStarted(int minutes) {
    return 'Not started · about $minutes minutes';
  }

  @override
  String lessonsDone(int done, int total) {
    return '$done of $total lessons done';
  }

  @override
  String get courseFinished => 'Finished';

  @override
  String get noCourses =>
      'There are no courses yet. New ones will appear here.';

  @override
  String get courseLead => 'Course';

  @override
  String get startCourse => 'Start the first lesson';

  @override
  String continueWith(String lesson) {
    return 'Continue: $lesson';
  }

  @override
  String get readAgain => 'Read again from the start';

  @override
  String get lessonsHeading => 'Lessons';

  @override
  String get lessonDone => 'Done';

  @override
  String lessonDoneScore(int right, int total) {
    return 'Done · $right of $total right first time';
  }

  @override
  String get lessonUpNext => 'Up next';

  @override
  String get lessonNotYet => 'Not read yet';

  @override
  String get lessonGone => 'This lesson is no longer available.';

  @override
  String lessonOf(int number, int total) {
    return 'Lesson $number of $total';
  }

  @override
  String get readAloud => 'Read it to me';

  @override
  String get stopReading => 'Stop reading';

  @override
  String get noVoice =>
      'This phone cannot read aloud in English. You can add a voice in the phone\'s Settings, under Text-to-speech.';

  @override
  String answerQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Answer $count questions',
      one: 'Answer 1 question',
    );
    return '$_temp0';
  }

  @override
  String get finishLesson => 'I have finished this lesson';

  @override
  String questionOf(int number, int total) {
    return 'Question $number of $total';
  }

  @override
  String get quizRight => 'That\'s right';

  @override
  String get quizWrong => 'Not quite. Read this, then try another answer.';

  @override
  String get quizNotThis => 'Not this one';

  @override
  String get quizRightAnswer => 'Right answer';

  @override
  String get nextQuestion => 'Next question';

  @override
  String get finishQuiz => 'Finish the lesson';

  @override
  String get lessonFinished => 'Lesson done';

  @override
  String resultRight(int right, int total) {
    return 'You got $right of $total right on the first try.';
  }

  @override
  String get resultAllRight =>
      'Every answer right on the first try. Well done.';

  @override
  String get resultNoQuiz => 'Well done. Your progress is saved.';

  @override
  String courseFinishedNote(String course) {
    return 'You have finished $course.';
  }

  @override
  String newBadge(String badge) {
    return 'New badge: $badge';
  }

  @override
  String get nextLesson => 'Next lesson';

  @override
  String get backToCourse => 'Back to the course';

  @override
  String get backToCourses => 'Back to all courses';

  @override
  String get badgesIntro =>
      'You earn a badge for your first lesson, for each course you finish, and for full marks.';

  @override
  String get badgesEarned => 'Earned';

  @override
  String get badgesToEarn => 'Still to earn';

  @override
  String badgeEarnedOn(String date) {
    return 'Earned on $date';
  }

  @override
  String get noBadgesYet => 'None yet. Finish your first lesson to earn one.';

  @override
  String get aiNotice =>
      'I\'m Kuro, your AI friend. I am a computer program, not a person. I cannot give medical advice. In an emergency, press SOS.';

  @override
  String get companionStarters => 'Not sure what to say? Tap one:';

  @override
  String get starterLonely => 'I feel lonely today';

  @override
  String get starterCheerful => 'Tell me something cheerful';

  @override
  String get starterPlan => 'Help me plan my day';

  @override
  String get starterMemories => 'Let\'s talk about the old days';

  @override
  String get chatYou => 'You';

  @override
  String get messageLabel => 'Your message';

  @override
  String get send => 'Send';

  @override
  String get aiWriting => 'Your AI friend is writing…';

  @override
  String get messageEmpty => 'Please write a message first.';

  @override
  String get deleteChat => 'Delete this chat';

  @override
  String get deleteChatTitle => 'Delete your chat with your AI friend?';

  @override
  String get deleteChatBody =>
      'All the messages will be removed. This cannot be undone.';

  @override
  String get deleteAction => 'Delete';

  @override
  String get maskedNote =>
      'We hid a number that looked like an IC or card number. Please never share these.';

  @override
  String get supportTitle => 'You are not alone';

  @override
  String get supportBody =>
      'Befrienders is free, private and open 24 hours. You can talk to them about anything.';

  @override
  String get callBefrienders => 'Call Befrienders 03-7627 2929';

  @override
  String get call999 => 'Call 999 (emergency)';

  @override
  String supportAlerted(String names) {
    return 'We let $names know you may need support. They were not shown what you wrote.';
  }

  @override
  String get aiNotConfigured =>
      'The AI helper is not switched on yet. Please try again later.';

  @override
  String aiWaitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'You have asked a lot just now. Please wait $_temp0 and try again.';
  }

  @override
  String get aiWaitTomorrow =>
      'You have used the AI a lot today. Please try again tomorrow.';

  @override
  String aiTooLong(int max) {
    return 'This is too long. Please make it shorter than $max letters.';
  }

  @override
  String get aiBlocked =>
      'The AI could not answer that. Please try asking in another way.';

  @override
  String get aiFailed =>
      'The AI is not answering right now. Please try again in a few minutes.';

  @override
  String get aiNeedsConsent =>
      'Please read and agree to the AI notice first, then try again.';

  @override
  String get aiConsentTitle => 'Before you use the AI';

  @override
  String get aiConsentLead =>
      'Your AI friend, the scam checker and the lesson helper use artificial intelligence (AI).';

  @override
  String get aiConsentPoint1 =>
      'They are computer programs, not people, and they can make mistakes. They do not give medical advice.';

  @override
  String get aiConsentPoint2 =>
      'What you type is sent to Google\'s Gemini AI to write the answer. Google may use it to improve its services, so never type your IC, bank or card numbers, or passwords.';

  @override
  String get aiConsentPoint3 =>
      'Your chat with your AI friend is kept so you can carry on later, and you can delete it at any time. If you write something that sounds like you are in danger, your family who get your alerts are told you may need support, but not what you wrote.';

  @override
  String get aiTurnOff => 'Turn off the AI features';

  @override
  String get aiTurnOffTitle => 'Turn off the AI features?';

  @override
  String get aiTurnOffBody =>
      'Your AI friend, the scam checker and the lesson helper will ask you again before you can use them. Your saved chat stays until you delete it.';

  @override
  String get aiTurnOffConfirm => 'Turn off';

  @override
  String get scamIntro =>
      'Copy the message you got and paste it here. You can also type what a caller told you.';

  @override
  String get scamMessageLabel => 'The message';

  @override
  String get paste => 'Paste';

  @override
  String get pasteEmpty =>
      'Nothing has been copied. Copy the message first, or type it.';

  @override
  String get checkMessage => 'Check this message';

  @override
  String get scamLikely => 'Likely a scam';

  @override
  String get scamSuspicious => 'Be careful: this looks suspicious';

  @override
  String get scamNoSigns => 'No clear warning signs';

  @override
  String get scamNoSignsNote =>
      'This does not prove it is safe. If it asks for money or codes, check with the person or company using a number you already know.';

  @override
  String get scamWhy => 'Why';

  @override
  String get scamWhatToDo => 'What to do';

  @override
  String get scamIfLost =>
      'If you already gave money, codes or bank details: call your bank now, then the National Scam Response Centre on 997 (8 am to 8 pm, every day).';

  @override
  String get call997 => 'Call 997';

  @override
  String get checkAnother => 'Check another message';

  @override
  String get scamAiNote =>
      'Checked by AI, which can make mistakes. When in doubt, do not reply, and ask your family.';

  @override
  String get askAboutLesson => 'Ask a question about this lesson';

  @override
  String get helperTitle => 'Ask about this lesson';

  @override
  String helperIntro(String lesson) {
    return 'Ask anything about \"$lesson\", or about doing it on your phone. The answers come from AI, which can make mistakes.';
  }

  @override
  String get questionLabel => 'Your question';

  @override
  String get questionExample => 'For example: How do I make the text bigger?';

  @override
  String get ask => 'Ask';

  @override
  String get aiThinking => 'Finding an answer…';

  @override
  String get questionEmpty => 'Please write a question first.';

  @override
  String get youAsked => 'You asked';

  @override
  String get backToLesson => 'Back to the lesson';

  @override
  String supportAlertTitle(String name) {
    return '$name may need support';
  }

  @override
  String supportAlertBody(String time) {
    return 'At $time, a message to the AI friend sounded very upset. Please give them a call.';
  }

  @override
  String supportPrivate(String name) {
    return 'You are not shown what $name wrote.';
  }

  @override
  String supportResolve(String name) {
    return 'I have checked on $name';
  }

  @override
  String supportResolveTitle(String name) {
    return 'Have you spoken to $name?';
  }

  @override
  String get supportResolveBody =>
      'This removes the alert for everyone in the family who gets alerts.';

  @override
  String get supportResolveConfirm => 'Yes, remove the alert';

  @override
  String get speak => 'Speak';

  @override
  String get speakStop => 'Stop listening';

  @override
  String get speakListening =>
      'Listening. Your phone turns what you say into words in the box. Tap Stop listening when you finish.';

  @override
  String get speakNoPermission =>
      'Babushka cannot use the microphone. You can allow it in your phone\'s settings, or type instead.';

  @override
  String get speakUnavailable =>
      'Your phone cannot turn speech in this language into words. Please type instead.';

  @override
  String get speakNoSpeech =>
      'I did not hear anything. Tap Speak and try again.';

  @override
  String get speakFailed =>
      'Speaking did not work this time. Please try again, or type instead.';

  @override
  String get aiRepliesTitle => 'AI friend replies';

  @override
  String get aiRepliesHint => 'For talking instead of typing.';

  @override
  String get aiRepliesShow => 'Show the reply';

  @override
  String get aiRepliesRead => 'Read it aloud too';

  @override
  String get aiRepliesReadHint => 'Each new reply is read aloud by itself.';

  @override
  String nudgeTitle(String name) {
    return 'Would you like to call $name?';
  }

  @override
  String get nudgeBody => 'Hearing a familiar voice can brighten the day.';

  @override
  String nudgeCall(String name) {
    return 'Call $name';
  }

  @override
  String nudgeNoPhone(String name) {
    return '$name has not added a phone number to Babushka yet. Maybe give them a call from your phone today.';
  }

  @override
  String get nudgeLinkTitle =>
      'Would you like to stay in touch with your family here?';

  @override
  String get nudgeLinkBody =>
      'When a family member links to you, you can call them from your AI friend.';

  @override
  String get nudgeShowCode => 'Show my family code';

  @override
  String get memoryBook => 'My memory book';

  @override
  String get memoryBookHint => 'Remember and keep the stories of your life';

  @override
  String get memoryBookIntro =>
      'Gentle questions help you remember and keep the stories of your life. A small memory exercise you can do any day, and share with family if you wish. Your stories are private unless you share one.';

  @override
  String get memoryNew => 'Tell a new story';

  @override
  String get memoryEmpty => 'Your memory book is empty. Tell your first story.';

  @override
  String get memoryChooseTopic => 'What would you like to remember?';

  @override
  String get memoryIntro =>
      'Choose a topic. Answer as much or as little as you like, by typing or speaking. Nothing is saved until you choose.';

  @override
  String get memoryTopicChildhood => 'Growing up';

  @override
  String get memoryTopicSchool => 'School days';

  @override
  String get memoryTopicWedding => 'My wedding';

  @override
  String get memoryTopicWork => 'My working life';

  @override
  String get memoryTopicFestivals => 'Festivals and celebrations';

  @override
  String get memoryTopicFood => 'Food and recipes';

  @override
  String get memoryTopicOther => 'Something else';

  @override
  String get memoryAnswerLabel => 'Your answer';

  @override
  String get memoryMakeHint =>
      'When you are ready, your AI friend can write it as a story.';

  @override
  String get memoryMake => 'Make this into a story';

  @override
  String get memoryWriting => 'Writing your story…';

  @override
  String get memoryTooShort => 'Tell a little more first, then try again.';

  @override
  String get memoryFull =>
      'That is a lot to remember. Make it into a story now; you can start another one after.';

  @override
  String get memoryReviewHint =>
      'Read it, or listen to it. You can change any words before you save.';

  @override
  String get storyTitleLabel => 'Title';

  @override
  String get storyBodyLabel => 'Story';

  @override
  String get storyNeedsWords => 'Please give the story a title and some words.';

  @override
  String get memorySave => 'Save to my memory book';

  @override
  String get memoryThrowAway => 'Throw away';

  @override
  String get memoryThrowTitle => 'Throw this story away?';

  @override
  String get memoryThrowBody => 'The story and the conversation will be gone.';

  @override
  String get memoryLeaveTitle => 'Leave this story?';

  @override
  String get memoryLeaveBody =>
      'What you told so far will be gone, because nothing is saved until you choose.';

  @override
  String get memoryLeave => 'Leave';

  @override
  String get storySaved => 'Saved in your memory book.';

  @override
  String get storySavedShare =>
      'Saved in your memory book. Would you like your family to read it? Tick who below.';

  @override
  String get storyPrivate => 'Only you can read this';

  @override
  String storySharedWith(String names) {
    return 'Shared with $names';
  }

  @override
  String storyHeartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hearts',
      one: '1 heart',
    );
    return '$_temp0';
  }

  @override
  String storyHearts(String names) {
    return '$names sent you a heart for this story.';
  }

  @override
  String get storyShareTitle => 'Who can read this story';

  @override
  String get storyShareHint =>
      'Only the people you tick. You can change this at any time.';

  @override
  String get storyShareNobody =>
      'Nobody in your family is linked to you yet, so only you can read it.';

  @override
  String get storyEdit => 'Change the words';

  @override
  String get storySaveChanges => 'Save changes';

  @override
  String get storyDelete => 'Delete this story';

  @override
  String get storyDeleteTitle => 'Delete this story?';

  @override
  String get storyDeleteBody => 'It will be gone from your memory book.';

  @override
  String get storyDeleteBodyShared =>
      'It will be gone from your memory book, and your family will no longer see it.';

  @override
  String get storyGone => 'This story is no longer in your memory book.';

  @override
  String storiesTitle(String name) {
    return 'Stories $name shared';
  }

  @override
  String get storiesNone => 'None shared yet';

  @override
  String storiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String storyNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new stories',
      one: '1 new story',
    );
    return '$_temp0';
  }

  @override
  String storiesEmpty(String name) {
    return '$name has not shared any stories with you yet. Stories come from talking with the AI friend in Babushka.';
  }

  @override
  String get storyNew => 'New';

  @override
  String storyBanner(String name) {
    return '$name shared a story with you';
  }

  @override
  String storyBy(String name) {
    return 'A story by $name';
  }

  @override
  String storyNoLongerShared(String name) {
    return '$name no longer shares this story with you.';
  }

  @override
  String heartSend(String name) {
    return 'Send $name a heart';
  }

  @override
  String heartSent(String name) {
    return 'You sent $name a heart for this story.';
  }

  @override
  String get heartTakeBack => 'Take the heart back';

  @override
  String get memoryNotesTitle => 'Things you often talk about';

  @override
  String get memoryEventsTitle => 'Life events you mentioned';

  @override
  String memoryNotesMentions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Talked about $count times',
      one: 'Talked about once',
    );
    return '$_temp0';
  }

  @override
  String get memoryTellThis => 'Tell this story';

  @override
  String get memoryNoteRemove => 'Remove';

  @override
  String get memoryNoteRemoveTitle => 'Remove this note?';

  @override
  String get memoryNoteRemoveBody =>
      'Babushka will delete it and will not note it again.';

  @override
  String get memoryNotesOffTitle => 'Notes of what you talk about';

  @override
  String get memoryNotesOffBody =>
      'Babushka can keep notes of the people, places and life events you talk about with your AI friend, to help you remember and to suggest stories. Only you can see them. You can turn this off at any time, and the notes are deleted.';

  @override
  String get memoryNotesTurnOn => 'Turn on memory notes';

  @override
  String get memoryNotesTurnOff => 'Turn off memory notes';

  @override
  String get memoryNotesOffConfirmTitle => 'Turn off memory notes?';

  @override
  String get memoryNotesOffConfirmBody =>
      'All your notes will be deleted. Your saved stories stay.';

  @override
  String get memoryNotesEmpty =>
      'No notes yet. As you talk with your AI friend, the people, places and life events you mention will appear here.';

  @override
  String get memoryNotesHow =>
      'These notes are found by simple word rules, not by the AI, so some may be wrong. Remove any you do not want. Only you can see them.';

  @override
  String get noteThemeCooking => 'Cooking and food';

  @override
  String get noteThemeFaith => 'Faith and prayer';

  @override
  String get noteThemeWork => 'Work';

  @override
  String get noteThemeSchool => 'School days';

  @override
  String get noteThemeFestivals => 'Festivals';

  @override
  String get noteThemeHealth => 'Health';

  @override
  String get noteThemeGarden => 'Gardening';

  @override
  String get noteThemeTravel => 'Travel';

  @override
  String get noteThemeFamily => 'Family';

  @override
  String get noteThemeMusic => 'Music and songs';

  @override
  String get eventMarriage => 'Getting married';

  @override
  String get eventBirth => 'A birth in the family';

  @override
  String get eventMoved => 'Moving home';

  @override
  String get eventWork => 'Working life';

  @override
  String get eventRetired => 'Retiring';

  @override
  String get eventSchool => 'School';

  @override
  String get eventLoss => 'Losing someone dear';

  @override
  String get eventFestival => 'A festival';

  @override
  String eventYear(int year) {
    return 'In $year';
  }

  @override
  String eventAge(int age) {
    return 'At age $age';
  }

  @override
  String eventQuote(String quote) {
    return 'You said: “$quote”';
  }

  @override
  String get memoryRemember => 'Remember more about this';

  @override
  String get memoryRememberTitle => 'Remember more';

  @override
  String get memoryRevisitReviewHint =>
      'Here is your story with what you remembered. Read it or listen to it, fix anything, then update your story.';

  @override
  String get memoryUpdate => 'Update my story';

  @override
  String get memoryKeepOld => 'Keep the story as it was';

  @override
  String get memorySkip => 'Skip this question';

  @override
  String get memorySkipSaid => 'I would rather skip this question.';

  @override
  String get chatFamilyIntro =>
      'Write to your family here. Only you and that person can read your chat.';

  @override
  String get chatNoFamily =>
      'Nobody in your family is linked yet. Show them your family code so they can join you.';

  @override
  String get chatNoMessages => 'No messages yet';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '1 new message',
    );
    return '$_temp0';
  }

  @override
  String chatLastFromMe(String text) {
    return 'You: $text';
  }

  @override
  String get chatRemoved => 'Message removed';

  @override
  String get chatSending => 'Sending…';

  @override
  String get chatNotSent => 'Not sent. Tap to try again.';

  @override
  String chatMessageSemantics(String who, String when, String text) {
    return '$who, $when. $text';
  }

  @override
  String get chatCantSendBlocked =>
      'You can\'t send messages here, because one of you has blocked the other.';

  @override
  String get chatCantSendLink =>
      'You are no longer linked, so you can\'t send messages here. You can still read them.';

  @override
  String get chatCantSendBanned =>
      'You can\'t write in groups any more, because of a report to the Babushka team. You can still read.';

  @override
  String chatNoAlerts(String name) {
    return 'Babushka can\'t send notifications yet. $name sees your message the next time they open the app.';
  }

  @override
  String chatWithName(String name) {
    return 'Chat with $name';
  }

  @override
  String chatWithNameHint(String name) {
    return 'Send $name a message';
  }

  @override
  String get messageOptions => 'Message options';

  @override
  String get messageCopy => 'Copy the words';

  @override
  String get messageCopied => 'Copied';

  @override
  String get messageRemove => 'Remove my message';

  @override
  String get messageRemoveTitle => 'Remove this message?';

  @override
  String get messageRemoveBody =>
      'Everyone will see “Message removed” instead.';

  @override
  String get messageRemoveAction => 'Remove';

  @override
  String get messageReport => 'Report this message';

  @override
  String blockPerson(String name) {
    return 'Block $name';
  }

  @override
  String blockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String blockBody(String name) {
    return 'You won\'t see their messages, and they can\'t send you messages. They won\'t be told. You can unblock them later in People you blocked.';
  }

  @override
  String get blockAction => 'Block';

  @override
  String blockDone(String name) {
    return '$name is blocked.';
  }

  @override
  String get reportTitle => 'Report this message';

  @override
  String reportIntro(String name) {
    return 'The Babushka team will read your report. $name won\'t be told who sent it. What is wrong?';
  }

  @override
  String get reportScam => 'Asks for money, codes or bank details';

  @override
  String get reportRude => 'Rude or hurtful';

  @override
  String get reportUnwanted => 'Unwanted or too many messages';

  @override
  String get reportOther => 'Something else';

  @override
  String get reportNote =>
      'Anything else to tell us? (you can leave this empty)';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportPick => 'Please choose what is wrong.';

  @override
  String get reportSent =>
      'Thank you. Your report was sent to the Babushka team.';

  @override
  String get groupsTitle => 'Groups';

  @override
  String get groupsHint => 'Chat with other members about things you enjoy';

  @override
  String get groupsIntro =>
      'Groups are for Babushka members to chat about things they enjoy. Everyone in a group can read what you write.';

  @override
  String get groupsSafety =>
      'Never share codes, passwords or bank details in a group. If someone asks, report the message.';

  @override
  String get groupsNone => 'There are no groups yet.';

  @override
  String groupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'No members yet',
    );
    return '$_temp0';
  }

  @override
  String get groupJoin => 'Join this group';

  @override
  String get groupJoined => 'You are in this group';

  @override
  String get groupLeave => 'Leave this group';

  @override
  String groupLeaveTitle(String name) {
    return 'Leave $name?';
  }

  @override
  String get groupLeaveBody => 'You can join again at any time.';

  @override
  String get groupLeaveAction => 'Leave';

  @override
  String get groupWriteHint => 'Write to the group';

  @override
  String get blockedPeople => 'People you blocked';

  @override
  String get blockedPeopleHint => 'See who you blocked, or unblock someone';

  @override
  String get blockedNone => 'You haven\'t blocked anyone.';

  @override
  String blockedSince(String date) {
    return 'Blocked on $date';
  }

  @override
  String get unblock => 'Unblock';

  @override
  String unblockDone(String name) {
    return '$name is unblocked.';
  }

  @override
  String nudgeMessage(String name) {
    return 'Send $name a message';
  }

  @override
  String nudgeDraft(String name) {
    return 'Hello $name, I was thinking of you.';
  }

  @override
  String get storyReply => 'Reply in Family chat';

  @override
  String storyReplyDraft(String title) {
    return 'About your story “$title”: ';
  }

  @override
  String get errChatBlocked =>
      'This message can\'t be sent, because one of you has blocked the other, or you can\'t write in groups any more.';

  @override
  String get errTooManyMessages =>
      'You\'ve sent a lot of messages in one minute. Please wait a moment, then try again.';

  @override
  String get errMessageInvalid =>
      'A message can have up to 1,000 letters. Please make it shorter.';

  @override
  String get errChatNotAllowed =>
      'You can only send messages to family you are linked with, and to friends.';

  @override
  String get modEmpty => 'No reports right now.';

  @override
  String modOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reports waiting',
      one: '1 report waiting',
      zero: 'Nothing waiting',
    );
    return '$_temp0';
  }

  @override
  String modReportedBy(String name) {
    return 'Reported by $name';
  }

  @override
  String modAbout(String name) {
    return 'Sent by $name';
  }

  @override
  String modInGroup(String group) {
    return 'In the group $group';
  }

  @override
  String get modInFamily => 'In a family chat';

  @override
  String modTheirWords(String note) {
    return 'Reporter\'s note: $note';
  }

  @override
  String get modAlreadyRemoved => 'This message is already removed.';

  @override
  String get modRemove => 'Remove message';

  @override
  String get modBan => 'Remove and stop them writing in groups';

  @override
  String get modDismiss => 'Dismiss, nothing wrong';

  @override
  String get modHandledRemoved => 'Handled: message removed';

  @override
  String get modHandledBanned =>
      'Handled: removed, and stopped from writing in groups';

  @override
  String get modHandledDismissed => 'Handled: dismissed';

  @override
  String get modWaiting => 'Waiting for a decision';

  @override
  String get groupMissing => 'This group is no longer available.';

  @override
  String get groupsSeeAll => 'See all groups';

  @override
  String get inboxIntro => 'Only you and the other person can read a chat.';

  @override
  String get inboxFamily => 'Family';

  @override
  String get inboxFriends => 'Friends';

  @override
  String get inboxNoFriends =>
      'No friends yet. You can ask someone you met in a group, or use their phone number.';

  @override
  String get friendsTitle => 'Friends & requests';

  @override
  String get friendsCardHint => 'Add friends and answer requests';

  @override
  String friendsAsking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are asking to be your friend',
      one: '1 person is asking to be your friend',
    );
    return '$_temp0';
  }

  @override
  String friendsIncomingHeader(int count) {
    return 'Asking to be your friend ($count)';
  }

  @override
  String get friendsNoIncoming => 'No requests right now.';

  @override
  String friendsListHeader(int count) {
    return 'Your friends ($count)';
  }

  @override
  String get friendsNoFriends =>
      'No friends yet. Ask someone by phone number below, or from a group.';

  @override
  String friendsOutgoingHeader(int count) {
    return 'Waiting for an answer ($count)';
  }

  @override
  String get friendsNoOutgoing => 'You are not waiting for any answers.';

  @override
  String friendsShared(String group) {
    return 'You are both in $group';
  }

  @override
  String get friendsSafety =>
      'Only accept people you know, or have talked with in a group. Never send money or codes to a new friend.';

  @override
  String get friendAccept => 'Accept';

  @override
  String get friendDecline => 'Decline';

  @override
  String friendDeclineTitle(String name) {
    return 'Decline $name\'s request?';
  }

  @override
  String friendDeclineBody(String name) {
    return '$name won\'t be told.';
  }

  @override
  String get friendMessage => 'Message';

  @override
  String get friendMore => 'More';

  @override
  String get friendRemove => 'Remove friend';

  @override
  String friendRemoveTitle(String name) {
    return 'Remove $name as a friend?';
  }

  @override
  String get friendRemoveBody =>
      'You won\'t be able to send each other messages. You can still read your old chat.';

  @override
  String friendReport(String name) {
    return 'Report $name';
  }

  @override
  String get friendCancel => 'Cancel request';

  @override
  String get friendAddHeader => 'Add a friend';

  @override
  String get friendAddBody =>
      'Type your friend\'s full phone number. You can also ask someone in a group: tap their message, then Add friend.';

  @override
  String get friendPhoneLabel => 'Their phone number';

  @override
  String get friendSend => 'Send request';

  @override
  String get friendPhoneEmpty => 'Type a phone number first.';

  @override
  String friendSentTo(String name) {
    return 'Request sent to $name. You can chat once they accept.';
  }

  @override
  String get friendSentPhone => 'Request sent. You can chat once they accept.';

  @override
  String friendNowFriends(String name) {
    return 'You and $name are now friends.';
  }

  @override
  String get friendNowFriendsPhone =>
      'You are now friends. You will find them under Your friends.';

  @override
  String get friendRefusedPhone =>
      'We couldn\'t send a request to this number.';

  @override
  String friendRefused(String name) {
    return 'We couldn\'t send a request to $name.';
  }

  @override
  String get friendWhoHeader => 'Who can send you friend requests';

  @override
  String get friendWhoPhone => 'People in my groups and people with my number';

  @override
  String get friendWhoGroups => 'Only people in my groups';

  @override
  String get errTooManyFriendRequests =>
      'You have sent 10 friend requests today. Please try again tomorrow.';

  @override
  String groupAddFriend(String name) {
    return 'Add $name as a friend';
  }

  @override
  String groupFriendAsked(String name) {
    return 'You asked $name to be your friend';
  }

  @override
  String chatTyping(String name) {
    return '$name is typing…';
  }

  @override
  String get chatStatusSent => 'Sent';

  @override
  String get chatStatusDelivered => 'Delivered';

  @override
  String chatStatusSeen(String time) {
    return 'Seen $time';
  }

  @override
  String get chatCantSendFriend =>
      'You are no longer friends, so you can\'t send messages here. You can still read them.';

  @override
  String get errPaused =>
      'Your account is paused for groups, friends and the AI friend. Your family chat, SOS and medicines still work.';

  @override
  String get errContentInvalid =>
      'Something here breaks a rule: English is needed, some text may be too long, or a question has no right answer.';

  @override
  String get errMalayMissing =>
      'Malay text is missing, so this course can\'t be published. Add the Malay text listed, then try again.';

  @override
  String get errNotOnSelf =>
      'You can\'t do this to your own account. Ask another admin.';

  @override
  String get errLastAdmin =>
      'This is the last admin. Make someone else an admin first.';

  @override
  String get errHasLinks =>
      'This person is linked to family or has friends, so their role can\'t change.';

  @override
  String get errInUse =>
      'People have started this, so it can\'t be deleted. Unpublish it instead.';

  @override
  String get errReasonInvalid => 'Write a reason of 5 to 300 characters.';

  @override
  String get aiPaused =>
      'Your account is paused, so the AI friend and the scam checker are closed for now. Your family chat, SOS and medicines still work.';

  @override
  String get pausedTitle => 'Your account is paused';

  @override
  String get pausedBody =>
      'Your family chat, SOS, check-in and medicines still work. Groups, friends and the AI friend are closed for now. Ask the Babushka team why.';

  @override
  String get chatCantSendPaused =>
      'Your account is paused, so you can\'t write here for now. You can still read. Your family chat still works.';

  @override
  String get chatClosedForNow =>
      'This chat is closed for now. You can still read it.';

  @override
  String get adminAudit => 'Audit log';

  @override
  String get adminDashboardIntro =>
      'How Babushka is used, from real records. Totals only: no one is named.';

  @override
  String get adminUsersIntro =>
      'Find an account, see who it is linked to, and pause it or change its role.';

  @override
  String get adminCoursesIntro =>
      'Write and translate courses, lessons and quizzes, and publish them.';

  @override
  String get adminModerationIntro =>
      'Reported messages, and people stopped from writing in groups. AI friend chats are private and never shown here.';

  @override
  String get adminAuditIntro =>
      'What admins and the app have done, newest first. Nobody can change it.';

  @override
  String get adminActionFailed => 'That didn\'t work';

  @override
  String get adminClose => 'Close';

  @override
  String get adminReason => 'Reason';

  @override
  String get adminReasonHelp => '5 to 300 characters. Kept in the audit log.';

  @override
  String adminReasonWas(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get adminFewerThan5 => 'fewer than 5';

  @override
  String get adminFewerThan5People => 'fewer than 5 people';

  @override
  String adminPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get adminRoleSenior => 'Senior';

  @override
  String get adminRoleCaregiver => 'Family member';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleSeniors => 'seniors';

  @override
  String get adminRoleCaregivers => 'family members';

  @override
  String get adminRoleAdmins => 'admins';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusPaused => 'Paused';

  @override
  String get adminSomeone => 'someone';

  @override
  String get adminNone => 'None';

  @override
  String get adminNever => 'Never';

  @override
  String get adminNoName => '(no name)';

  @override
  String get adminOpen => 'Open';

  @override
  String get adminEdit => 'Edit';

  @override
  String get adminDelete => 'Delete';

  @override
  String get adminSave => 'Save';

  @override
  String get adminSaved => 'Saved';

  @override
  String get adminUnsaved => 'Not saved yet';

  @override
  String get adminDraft => 'Draft';

  @override
  String get adminPublished => 'Published';

  @override
  String adminWorkedOut(String time) {
    return 'Worked out at $time';
  }

  @override
  String get adminRefresh => 'Refresh';

  @override
  String get adminPeopleTitle => 'People';

  @override
  String adminPausedCount(String count) {
    return '$count paused';
  }

  @override
  String get adminActive7d => 'Active in the last 7 days';

  @override
  String get adminLessons30d => 'Lessons finished in the last 30 days';

  @override
  String get adminOpenReports => 'Reports waiting';

  @override
  String get adminNothingToReview => 'Nothing to review';

  @override
  String get adminSeeModeration => 'See Moderation';

  @override
  String adminMoreThanLastWeek(int count) {
    return '$count more than the 7 days before';
  }

  @override
  String adminFewerThanLastWeek(int count) {
    return '$count fewer than the 7 days before';
  }

  @override
  String get adminSameAsLastWeek => 'Same as the 7 days before';

  @override
  String adminMoreThanLastMonth(int count) {
    return '$count more than the 30 days before';
  }

  @override
  String adminFewerThanLastMonth(int count) {
    return '$count fewer than the 30 days before';
  }

  @override
  String get adminSameAsLastMonth => 'Same as the 30 days before';

  @override
  String get adminActiveChartTitle => 'People active each week';

  @override
  String adminWeekReading(String week, String people) {
    return 'Week of $week: $people';
  }

  @override
  String get adminNoData => 'No figures yet';

  @override
  String get adminChartKeyCount => 'Number of people';

  @override
  String get adminChartKeyHidden => '1 to 4 people (exact number hidden)';

  @override
  String get adminActiveMeaning =>
      'Active means they did something the app records: took a medicine, checked in, finished a lesson, sent a message, used the AI friend or raised an SOS. Opening the app is not recorded.';

  @override
  String get adminShowNumbers => 'Show the numbers';

  @override
  String get adminWeekOf => 'Week of';

  @override
  String get adminPeople => 'People';

  @override
  String get adminCoursesTitle => 'Courses';

  @override
  String get adminNoCourses => 'No courses yet.';

  @override
  String adminStarted(String count) {
    return 'Started: $count';
  }

  @override
  String adminFinished(String count) {
    return 'Finished: $count';
  }

  @override
  String adminAverageScore(int score) {
    return 'Average quiz score: $score%';
  }

  @override
  String get adminScoreHidden => 'Average quiz score: needs 5 results';

  @override
  String get adminCoursesNote =>
      'Started and finished count people. A course with fewer than 5 quiz results shows no average.';

  @override
  String get adminSafetyTitle => 'Safety, last 30 days';

  @override
  String get adminSafetySos => 'SOS raised';

  @override
  String get adminSafetyCheckins => '“I\'m OK” check-ins';

  @override
  String get adminSafetyDosesTaken => 'Medicine doses taken';

  @override
  String get adminSafetyDosesMissed => 'Medicine doses missed';

  @override
  String get adminSafetyZoneExits => 'Left a safe zone';

  @override
  String get adminSafetySupport => 'AI friend support alerts';

  @override
  String get adminSafetyNote =>
      'Totals only. Who it was stays with their family.';

  @override
  String get adminCommunityTitle => 'Community, last 30 days';

  @override
  String get adminCommunityGroup => 'Messages in groups';

  @override
  String get adminCommunityPrivate => 'Messages in private chats';

  @override
  String get adminCommunityFriends => 'New friendships';

  @override
  String get adminCommunityOpened => 'Reports made';

  @override
  String get adminCommunityClosed => 'Reports dealt with';

  @override
  String get adminCommunityNote => 'Messages are counted, never read.';

  @override
  String get adminPrivacyNote =>
      'A total from 1 to 4 shows as “fewer than 5”, so a small number can\'t point to one person.';

  @override
  String get adminSearchLabel => 'Name, email or phone';

  @override
  String get adminSearchHelp =>
      'Part of a name or email, or at least 3 digits of a phone number';

  @override
  String get adminAllRoles => 'Everyone';

  @override
  String get adminPausedOnly => 'Paused only';

  @override
  String adminPeopleFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people found',
      one: '1 person found',
      zero: 'No one found',
    );
    return '$_temp0';
  }

  @override
  String get adminFirst200 =>
      'Showing the first 200. Search to narrow it down.';

  @override
  String adminJoined(String date) {
    return 'Joined $date';
  }

  @override
  String get adminPersonTitle => 'Person';

  @override
  String get adminPausedTitle => 'Paused';

  @override
  String get adminPausedBody =>
      'They can\'t write in groups, have friends or use the AI friend. SOS, check-in, medicines and family chat still work.';

  @override
  String adminPausedSince(String time, String name) {
    return 'Since $time, by $name.';
  }

  @override
  String get adminDetails => 'Details';

  @override
  String get adminPhone => 'Phone';

  @override
  String get adminEmail => 'Email';

  @override
  String get adminLanguage => 'Language';

  @override
  String get adminJoinedLabel => 'Joined';

  @override
  String get adminLastSignIn => 'Last signed in';

  @override
  String get adminActions => 'What you can do';

  @override
  String get adminThisIsYou =>
      'This is your own account. Another admin must make these changes.';

  @override
  String get adminSuspend => 'Pause account';

  @override
  String get adminLift => 'Lift the pause';

  @override
  String adminSuspendTitle(String name) {
    return 'Pause $name\'s account?';
  }

  @override
  String get adminSuspendBody =>
      'They won\'t be able to write in groups, have friends or use the AI friend. SOS, check-in, medicines and family chat keep working. They are told their account is paused, but not your reason.';

  @override
  String adminLiftTitle(String name) {
    return 'Lift the pause on $name\'s account?';
  }

  @override
  String get adminLiftBody =>
      'Groups, friends and the AI friend open again for them.';

  @override
  String get adminMakeAdmin => 'Make admin';

  @override
  String adminMakeAdminTitle(String name) {
    return 'Make $name an admin?';
  }

  @override
  String get adminMakeAdminBody =>
      'They will see this console: statistics, accounts, courses, reports and the audit log. Only do this for people on the Babushka team.';

  @override
  String get adminRemoveAdmin => 'Remove admin';

  @override
  String adminRemoveAdminTitle(String name) {
    return 'Remove $name as an admin?';
  }

  @override
  String get adminRemoveAdminBody =>
      'They lose the console and become a family member account.';

  @override
  String get adminToCaregiver => 'Change to family member';

  @override
  String adminToCaregiverTitle(String name) {
    return 'Change $name to a family member account?';
  }

  @override
  String get adminToSenior => 'Change to senior';

  @override
  String adminToSeniorTitle(String name) {
    return 'Change $name to a senior account?';
  }

  @override
  String get adminSwitchBody =>
      'For someone who picked the wrong role when signing up. Their home screen changes the next time they open the app.';

  @override
  String get adminCantSwitch =>
      'Senior and family member can only be swapped before the account is linked to family or has friends.';

  @override
  String get adminLinkedTo => 'Linked to';

  @override
  String get adminNoLinks => 'Not linked to anyone.';

  @override
  String adminLinkSince(String role, String date) {
    return '$role · since $date';
  }

  @override
  String get adminReportsAbout => 'Reports about them';

  @override
  String get adminNoReports => 'No reports.';

  @override
  String adminReportsMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They have made $count reports.',
      one: 'They have made 1 report.',
      zero: 'They have made no reports.',
    );
    return '$_temp0';
  }

  @override
  String get adminGroups => 'Groups';

  @override
  String get adminNotBanned => 'They can write in groups.';

  @override
  String adminBannedSince(String date) {
    return 'Stopped from writing in groups since $date';
  }

  @override
  String get adminLiftBan => 'Let them write in groups';

  @override
  String adminLiftBanTitle(String name) {
    return 'Let $name write in groups again?';
  }

  @override
  String get adminLiftBanBody =>
      'They can post in the groups they belong to again.';

  @override
  String get adminPersonPrivacy =>
      'Health, places and chats are not shown here. They belong to the person and the family they chose.';

  @override
  String get adminNewCourse => 'New course';

  @override
  String get adminEditCourse => 'Edit course';

  @override
  String adminLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'No lessons',
    );
    return '$_temp0';
  }

  @override
  String adminStartedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Started by $count people',
      one: 'Started by 1 person',
      zero: 'Nobody started yet',
    );
    return '$_temp0';
  }

  @override
  String adminNeedsMalay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count texts need Malay',
      one: '1 text needs Malay',
    );
    return '$_temp0';
  }

  @override
  String get adminCatDevice => 'Device basics';

  @override
  String get adminCatSafety => 'Safety';

  @override
  String get adminCatCommunication => 'Keeping in touch';

  @override
  String get adminCatFinance => 'Money';

  @override
  String get adminCatDaily => 'Daily life';

  @override
  String get adminCatHealth => 'Health';

  @override
  String get adminCourseDetails => 'Course details';

  @override
  String get adminFieldTitle => 'Title';

  @override
  String get adminFieldSummary => 'Summary';

  @override
  String get adminFieldText => 'Lesson text';

  @override
  String get adminFieldQuestion => 'Question';

  @override
  String get adminFieldExplanation =>
      'Why the right answer is right (optional)';

  @override
  String adminInEnglish(String field) {
    return '$field (English)';
  }

  @override
  String adminInMalay(String field) {
    return '$field (Bahasa Melayu)';
  }

  @override
  String get adminEnglishNeeded => 'English is needed';

  @override
  String get adminMalayBeforePublish => 'Needed before publishing';

  @override
  String get adminCategory => 'Topic';

  @override
  String get adminMinutes => 'Minutes for the whole course';

  @override
  String get adminMinutesRange => '1 to 240 minutes';

  @override
  String get adminDifficulty => 'How hard';

  @override
  String get adminEasy => 'Easy';

  @override
  String get adminMedium => 'Medium';

  @override
  String get adminHarder => 'Harder';

  @override
  String get adminIcon => 'Picture';

  @override
  String get adminIconPhone => 'Phone';

  @override
  String get adminIconShield => 'Shield';

  @override
  String get adminIconChat => 'Chat';

  @override
  String get adminIconBank => 'Bank';

  @override
  String get adminIconTaxi => 'Taxi';

  @override
  String get adminIconBasket => 'Basket';

  @override
  String get adminIconWalk => 'Walking';

  @override
  String get adminIconStar => 'Star';

  @override
  String get adminIconBook => 'Book';

  @override
  String get adminCreateDraft => 'Create draft';

  @override
  String get adminPublishing => 'Publishing';

  @override
  String get adminSeniorsSeeIt => 'Seniors can see this course.';

  @override
  String get adminSeniorsDontSee =>
      'This is a draft. Seniors don\'t see it yet.';

  @override
  String get adminNeedsALesson => 'Add at least one lesson before publishing.';

  @override
  String get adminMalayMissingTitle => 'Still needs Malay';

  @override
  String get adminMissingCourseTitle => 'Course title';

  @override
  String get adminMissingCourseSummary => 'Course summary';

  @override
  String adminMissingLessonTitle(int n) {
    return 'Lesson $n: title';
  }

  @override
  String adminMissingLessonText(int n) {
    return 'Lesson $n: text';
  }

  @override
  String adminMissingQuestion(int n, int q) {
    return 'Lesson $n: question $q';
  }

  @override
  String get adminPublish => 'Publish';

  @override
  String get adminUnpublish => 'Unpublish';

  @override
  String get adminPublishTitle => 'Publish this course?';

  @override
  String get adminPublishBody => 'Seniors will see it in Learn straight away.';

  @override
  String get adminUnpublishTitle => 'Unpublish this course?';

  @override
  String get adminUnpublishBody =>
      'Seniors won\'t see it in Learn any more. Their progress and badges are kept.';

  @override
  String get adminLessons => 'Lessons';

  @override
  String get adminAddLesson => 'Add lesson';

  @override
  String get adminNoLessons => 'No lessons yet.';

  @override
  String adminLessonN(int n, String title) {
    return 'Lesson $n: $title';
  }

  @override
  String adminQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
      zero: 'No quiz',
    );
    return '$_temp0';
  }

  @override
  String get adminStartedByPeople =>
      'Started by people, so it can\'t be deleted';

  @override
  String get adminMoveUp => 'Move up';

  @override
  String get adminMoveDown => 'Move down';

  @override
  String adminDeleteLessonTitle(int n) {
    return 'Delete lesson $n?';
  }

  @override
  String get adminDeleteLessonBody =>
      'The lesson and its quiz are deleted. The lessons after it move up. This can\'t be undone.';

  @override
  String get adminDeleteCourse => 'Delete course';

  @override
  String get adminDeleteCourseHelp =>
      'Only for a course nobody has started. Otherwise unpublish it.';

  @override
  String get adminDeleteCourseTitle => 'Delete this course?';

  @override
  String get adminDeleteCourseBody =>
      'The course, its lessons, quizzes and badge are deleted. This can\'t be undone.';

  @override
  String get adminNewLesson => 'New lesson';

  @override
  String adminEditLesson(int n) {
    return 'Edit lesson $n';
  }

  @override
  String get adminLessonText => 'Lesson';

  @override
  String get adminFormatHelp =>
      'Leave an empty line between paragraphs. Start a line with “- ” for a point or “1. ” for a step. Put **two stars** around words to make them bold.';

  @override
  String get adminPreview => 'Preview';

  @override
  String get adminPreviewHelp => 'As a senior sees it, at Large text.';

  @override
  String get adminPreviewEmpty => 'Nothing written yet';

  @override
  String get adminQuiz => 'Quiz';

  @override
  String get adminNoQuestions =>
      'No questions. A lesson without a quiz ends with a Finish button.';

  @override
  String adminQuestionN(int n) {
    return 'Question $n';
  }

  @override
  String get adminRemoveQuestion => 'Remove question';

  @override
  String get adminAnswersHelp =>
      '2 to 5 answers. Pick the right one with the round button.';

  @override
  String adminAnswerN(int n) {
    return 'Answer $n';
  }

  @override
  String adminAnswerRight(int n) {
    return 'Answer $n (right answer)';
  }

  @override
  String adminRightAnswerN(int n) {
    return 'Answer $n is the right answer';
  }

  @override
  String get adminRemoveAnswer => 'Remove this answer';

  @override
  String get adminAddAnswer => 'Add answer';

  @override
  String get adminAddQuestion => 'Add question';

  @override
  String get adminSaveLesson => 'Save lesson';

  @override
  String get adminFixMarked => 'Fix the fields marked in red, then save again.';

  @override
  String get modShowOpen => 'Waiting';

  @override
  String get modShowDecided => 'Dealt with';

  @override
  String get modShowAll => 'All';

  @override
  String get modNoneOpen =>
      'Nothing is waiting. Choose “Dealt with” to see earlier reports.';

  @override
  String get modOpenPerson => 'Open their page';

  @override
  String get modBansTitle => 'Stopped from writing in groups';

  @override
  String get modNoBans => 'Nobody is stopped from writing in groups.';

  @override
  String modBy(String name) {
    return 'by $name';
  }

  @override
  String get auditIntro =>
      'Medicines, SOS and safe zones are left out: they would show a named person\'s health and places.';

  @override
  String get auditWhat => 'What happened';

  @override
  String get auditAnything => 'Anything';

  @override
  String get auditWho => 'Who did it';

  @override
  String get auditAnyone => 'Anyone';

  @override
  String get auditAnyDate => 'Any date';

  @override
  String auditDates(String from, String to) {
    return '$from to $to';
  }

  @override
  String get auditClearDates => 'Any date';

  @override
  String get auditEmpty => 'Nothing matches.';

  @override
  String get auditNewer => 'Newer';

  @override
  String get auditOlder => 'Older';

  @override
  String get auditSystem => 'The app';

  @override
  String auditSuspended(String name) {
    return 'Paused $name\'s account';
  }

  @override
  String auditUnsuspended(String name) {
    return 'Lifted the pause on $name\'s account';
  }

  @override
  String auditRoleChanged(String name, String from, String to) {
    return 'Changed $name from $from to $to';
  }

  @override
  String auditBanLifted(String name) {
    return 'Let $name write in groups again';
  }

  @override
  String get auditReportRemoved => 'Dealt with a report: removed the message';

  @override
  String get auditReportBanned =>
      'Dealt with a report: removed it and stopped the sender writing in groups';

  @override
  String get auditReportDismissed => 'Dealt with a report: no action';

  @override
  String get auditMessageRemoved => 'Removed a message';

  @override
  String auditCourseCreated(String title) {
    return 'Created the course $title';
  }

  @override
  String auditCourseChanged(String title) {
    return 'Changed the course $title';
  }

  @override
  String auditCoursePublished(String title) {
    return 'Published the course $title';
  }

  @override
  String auditCourseUnpublished(String title) {
    return 'Unpublished the course $title';
  }

  @override
  String auditCourseDeleted(String title) {
    return 'Deleted the course $title';
  }

  @override
  String auditLessonCreated(String title, String course) {
    return 'Added the lesson $title to $course';
  }

  @override
  String auditLessonChanged(String title, String course) {
    return 'Changed the lesson $title in $course';
  }

  @override
  String auditLessonDeleted(String title, String course) {
    return 'Deleted the lesson $title from $course';
  }

  @override
  String auditLessonMoved(String title, String course, String from, String to) {
    return 'Moved the lesson $title in $course from $from to $to';
  }

  @override
  String auditLinked(String name) {
    return 'Linked with $name';
  }

  @override
  String auditLinkRemoved(String name) {
    return 'Removed the family link with $name';
  }

  @override
  String get auditLinkChanged => 'Changed what family can see';

  @override
  String get auditKindSuspended => 'Accounts paused';

  @override
  String get auditKindUnsuspended => 'Pauses lifted';

  @override
  String get auditKindRole => 'Roles changed';

  @override
  String get auditKindBanLifted => 'Group bans lifted';

  @override
  String get auditKindReport => 'Reports dealt with';

  @override
  String get auditKindMessage => 'Messages removed';

  @override
  String get auditKindCourseCreated => 'Courses created';

  @override
  String get auditKindCourseChanged => 'Courses changed';

  @override
  String get auditKindCourseDeleted => 'Courses deleted';

  @override
  String get auditKindCoursePublished => 'Courses published';

  @override
  String get auditKindCourseUnpublished => 'Courses unpublished';

  @override
  String get auditKindLessonCreated => 'Lessons added';

  @override
  String get auditKindLessonChanged => 'Lessons changed';

  @override
  String get auditKindLessonDeleted => 'Lessons deleted';

  @override
  String get auditKindLessonMoved => 'Lessons moved';

  @override
  String get auditKindPairing => 'Family linked';

  @override
  String get auditKindLink => 'Family links changed';

  @override
  String get adminFilterSeniors => 'Seniors';

  @override
  String get adminFilterCaregivers => 'Family members';

  @override
  String get adminFilterAdmins => 'Admins';

  @override
  String get adminStartedByFew => 'Started by fewer than 5 people';
}
