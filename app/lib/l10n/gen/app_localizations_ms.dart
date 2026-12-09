// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appTitle => 'Babushka!';

  @override
  String get back => 'Kembali';

  @override
  String get settings => 'Tetapan';

  @override
  String get welcomeTitle => 'Selamat datang ke Babushka!';

  @override
  String get welcomeSubtitle =>
      'Belajar menggunakan telefon, kekal selamat daripada penipuan, dan sentiasa dekat dengan keluarga.';

  @override
  String get continueAsSenior => 'Saya warga emas';

  @override
  String get continueAsCaregiver => 'Saya menjaga seseorang';

  @override
  String get continueAsAdmin => 'Pentadbir';

  @override
  String get previewNotice =>
      'Mod pratonton: pilih peranan untuk melihat-lihat. Log masuk akan tiba dalam Sprint 1.';

  @override
  String get offlineNotice =>
      'Tidak bersambung ke pelayan Babushka. Apa-apa yang anda buat di sini tidak disimpan.';

  @override
  String get settingsDisplay => 'Paparan';

  @override
  String get language => 'Bahasa';

  @override
  String get textSize => 'Saiz tulisan';

  @override
  String get textSizeHint => 'Pilih saiz yang paling mudah untuk anda baca';

  @override
  String get textSizeNormal => 'Biasa';

  @override
  String get textSizeLarge => 'Besar';

  @override
  String get textSizeExtraLarge => 'Sangat besar';

  @override
  String get highContrast => 'Kontras tinggi';

  @override
  String get highContrastHint =>
      'Warna dan garisan yang lebih jelas dan mudah dilihat';

  @override
  String get seniorGreeting => 'Helo';

  @override
  String get tileImOk => 'Saya OK hari ini';

  @override
  String get tileImOkHint => 'Beritahu keluarga bahawa anda sihat';

  @override
  String get tileMedicine => 'Ubat saya';

  @override
  String get tileLearn => 'Belajar';

  @override
  String get tileChat => 'Sembang keluarga';

  @override
  String get tileCompanion => 'Berbual dengan kawan';

  @override
  String get tileScamCheck => 'Adakah ini penipuan?';

  @override
  String get tileScamCheckHint =>
      'Terima mesej atau panggilan yang pelik? Semak di sini';

  @override
  String get sosButton => 'SOS';

  @override
  String get sosHint => 'Tekan dan tahan untuk bantuan';

  @override
  String get sosKeepHolding => 'Teruskan menekan…';

  @override
  String get sosTapHint =>
      'Tahan jari anda pada butang selama 2 saat untuk minta bantuan.';

  @override
  String get caregiverGreeting => 'Orang yang anda jaga';

  @override
  String get caregiverEmptyTitle => 'Belum ada yang dipautkan';

  @override
  String get caregiverEmpty =>
      'Minta ahli keluarga anda membuka Babushka dan tunjukkan kod 6 digit mereka. Mereka yang tentukan apa yang anda boleh lihat.';

  @override
  String get addSenior => 'Pautkan ahli keluarga';

  @override
  String get adminConsoleTitle => 'Babushka! Pentadbir';

  @override
  String get adminDashboard => 'Papan pemuka';

  @override
  String get adminUsers => 'Pengguna';

  @override
  String get adminCourses => 'Kursus';

  @override
  String get adminModeration => 'Moderasi';

  @override
  String get notReadyTitle => 'Belum siap';

  @override
  String notReadyBody(int sprint) {
    return 'Bahagian Babushka ini masih sedang dibina. Ia dirancang untuk Sprint $sprint.';
  }

  @override
  String get whatItWillDo => 'Apa fungsinya';

  @override
  String get plannedLinkSenior =>
      'Masukkan kod 6 digit daripada ahli keluarga anda untuk memautkan akaun. Mereka yang memilih sama ada anda boleh melihat kesihatan, lokasi dan amaran mereka.';

  @override
  String get plannedCheckIn =>
      'Tekan sekali sehari untuk memberitahu keluarga anda OK. Jika anda terlupa, mereka akan menerima peringatan untuk bertanya khabar.';

  @override
  String get plannedMedicine =>
      'Lihat ubat hari ini, terima peringatan pada masa yang betul, dan tandakan setiap dos. Penjaga anda boleh melihat jika ada dos yang terlepas.';

  @override
  String get plannedSos =>
      'Memberi amaran kepada penjaga anda dengan segera berserta lokasi anda, dan butang besar untuk menelefon mereka atau 999.';

  @override
  String get plannedLearn =>
      'Pelajaran ringkas dan mudah tentang menggunakan telefon, WhatsApp dan perbankan dalam talian, serta mengenali penipuan.';

  @override
  String get plannedScamCheck =>
      'Tampal mesej yang anda ragui. Babushka menerangkan sama ada ia kelihatan seperti penipuan dan apa yang perlu dibuat.';

  @override
  String get plannedCompanion =>
      'Kawan AI yang mesra untuk berbual apabila anda rasa sunyi. Ia tidak memberi nasihat perubatan.';

  @override
  String get plannedFamilyChat =>
      'Hantar mesej kepada keluarga anda, dan sertai kumpulan mesra bersama ahli Babushka yang lain.';

  @override
  String get plannedAdminDashboard =>
      'Statistik platform yang dikira daripada penggunaan sebenar: pengguna aktif, pelajaran selesai, amaran yang dibuat.';

  @override
  String get plannedAdminUsers =>
      'Cari, ubah dan gantung akaun warga emas, penjaga dan pentadbir, serta lihat siapa dipautkan dengan siapa.';

  @override
  String get plannedAdminCourses =>
      'Tulis, terjemah dan terbitkan kursus, pelajaran dan kuiz.';

  @override
  String get plannedAdminModeration =>
      'Semak mesej yang dilaporkan dan perbualan AI yang ditanda oleh semakan keselamatan.';

  @override
  String get open => 'Buka';

  @override
  String get selected => 'Dipilih';

  @override
  String get seniorSubtitle => 'Apa yang anda mahu buat?';

  @override
  String get tileMedicineHint => 'Ubat hari ini dan peringatan';

  @override
  String get tileLearnHint => 'Pelajaran ringkas menggunakan telefon';

  @override
  String get tileChatHint => 'Hantar mesej kepada keluarga';

  @override
  String get tileCompanionHint => 'Teman berbual apabila anda rasa sunyi';

  @override
  String get welcomeSeniorHint => 'Gunakan Babushka untuk diri sendiri';

  @override
  String get welcomeCaregiverHint =>
      'Bantu ibu bapa atau saudara kekal selamat';

  @override
  String get previewTitle => 'Pratonton';

  @override
  String get caregiverStepsTitle => 'Cara memautkan akaun';

  @override
  String get caregiverSteps =>
      '1. Ahli keluarga anda membuka Babushka.\n2. Mereka tunjukkan kod 6 digit.\n3. Anda masukkan kod itu di sini.';

  @override
  String get colours => 'Warna';

  @override
  String get standardColours => 'Warna biasa';

  @override
  String get standardColoursHint =>
      'Warna lebih lembut dan garisan lebih nipis';

  @override
  String get reminders => 'Peringatan';

  @override
  String get plannedReminders =>
      'Lihat semua peringatan hari ini di satu tempat: waktu makan ubat dan semakan harian \"Saya OK\".';

  @override
  String get welcomeLead => 'Selamat datang ke';

  @override
  String get navHome => 'Utama';

  @override
  String get navMedicine => 'Ubat';

  @override
  String get navAiFriend => 'Kawan AI';

  @override
  String get seniorNavLabel => 'Menu utama';
}
