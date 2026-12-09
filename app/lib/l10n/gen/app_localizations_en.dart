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
      'Preview mode: choose a role to look around. Signing in arrives in Sprint 1.';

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
  String get plannedLinkSenior =>
      'Enter the 6-digit code from your family member to link your accounts. They choose whether you see their health, location and alerts.';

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
      '1. Your family member opens Babushka.\n2. They show you their 6-digit code.\n3. You enter the code here.';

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
}
