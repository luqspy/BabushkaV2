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
      'Mod pratonton: binaan ini tiada pelayan, jadi anda boleh melihat setiap peranan tanpa akaun. Log masuk memerlukan pelayan (lihat docs/SETUP.md).';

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
      '1. Ahli keluarga anda membuka Babushka dan menekan \"Keluarga saya\".\n2. Mereka menunjukkan kod 6 digit atau kod QR mereka.\n3. Anda taip kod di sini, atau imbas kod QR.';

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

  @override
  String get createAccount => 'Buat akaun';

  @override
  String get haveAccount => 'Saya sudah ada akaun';

  @override
  String stepOf(int current, int total) {
    return 'Langkah $current daripada $total';
  }

  @override
  String get whoIsAccountFor => 'Akaun ini untuk siapa?';

  @override
  String get accountForMe => 'Untuk saya';

  @override
  String get accountForMeHint =>
      'Saya mahu bantuan dengan telefon, ubat dan keluarga';

  @override
  String get accountForCaregiver => 'Saya menjaga seseorang';

  @override
  String get accountForCaregiverHint =>
      'Saya mahu membantu ibu bapa atau saudara';

  @override
  String get askName => 'Apakah nama panggilan anda?';

  @override
  String get nameLabel => 'Nama anda';

  @override
  String get nameHint => 'Contoh: Siti';

  @override
  String get nameRequired => 'Sila taip nama anda';

  @override
  String get askPhone => 'Apakah nombor telefon bimbit anda?';

  @override
  String get phoneLabel => 'Nombor telefon bimbit';

  @override
  String get phoneHint => 'Contoh: 012-345 6789';

  @override
  String get phoneInvalid =>
      'Ini bukan nombor telefon bimbit Malaysia. Ia patut bermula dengan 01 dan mempunyai 10 atau 11 digit.';

  @override
  String get useEmailInstead => 'Guna e-mel';

  @override
  String get usePhoneInstead => 'Guna nombor telefon';

  @override
  String get sendCode => 'Hantar kod kepada saya';

  @override
  String get sending => 'Menghantar…';

  @override
  String get askCode => 'Taip kod 6 digit';

  @override
  String codeSentTo(String phone) {
    return 'Kami telah menghantar kod melalui SMS ke $phone.';
  }

  @override
  String get codeNeverShare =>
      'Jangan kongsi kod ini dengan sesiapa. Babushka tidak akan memintanya melalui telefon.';

  @override
  String get codeLabel => 'Kod 6 digit';

  @override
  String get confirm => 'Sahkan';

  @override
  String get checking => 'Menyemak…';

  @override
  String get resendCode => 'Hantar kod baharu';

  @override
  String get codeResent => 'Kod baharu sedang dihantar.';

  @override
  String get smsDemoTitle => 'Demo: SMS tidak disambungkan';

  @override
  String get smsDemoBody =>
      'Tiada mesej SMS dihantar. Log masuk dengan 012-000 0001 (warga emas) atau 012-000 0002 (penjaga), atau cuba daftar dengan 012-000 0003. Kodnya sentiasa 123456.';

  @override
  String get askEmail => 'Apakah e-mel anda?';

  @override
  String get emailLabel => 'E-mel';

  @override
  String get emailInvalid => 'Sila semak alamat e-mel';

  @override
  String get askNewPassword => 'Pilih kata laluan';

  @override
  String get askPassword => 'Taip kata laluan anda';

  @override
  String get passwordLabel => 'Kata laluan';

  @override
  String get passwordRule => 'Sekurang-kurangnya 8 aksara';

  @override
  String get passwordTooShort => 'Sila guna sekurang-kurangnya 8 aksara';

  @override
  String get showPassword => 'Tunjuk kata laluan';

  @override
  String get hidePassword => 'Sembunyi kata laluan';

  @override
  String get signIn => 'Log masuk';

  @override
  String get signOut => 'Log keluar';

  @override
  String get next => 'Seterusnya';

  @override
  String get errWrongPassword =>
      'E-mel atau kata laluan tidak betul. Sila cuba lagi.';

  @override
  String get errNoAccount =>
      'Kami tidak menjumpai akaun. Semak butiran, atau buat akaun.';

  @override
  String get errAlreadyRegistered =>
      'Sudah ada akaun yang menggunakan ini. Cuba log masuk.';

  @override
  String get errWrongCode =>
      'Kod itu tidak betul atau telah tamat tempoh. Semak SMS, atau hantar kod baharu.';

  @override
  String get errSmsNotSent =>
      'Kami tidak dapat menghantar SMS. Sila cuba lagi nanti.';

  @override
  String get errSmsNotSentDemo =>
      'Kami tidak dapat menghantar SMS: demo ini tiada perkhidmatan SMS, jadi hanya nombor demo yang berfungsi.';

  @override
  String get errPairingInvalid =>
      'Kod itu tidak berfungsi. Ia mungkin telah tamat tempoh atau digunakan. Minta kod baharu daripada ahli keluarga anda.';

  @override
  String get errTooManyAttempts =>
      'Terlalu banyak cubaan. Sila tunggu sejam, kemudian cuba lagi.';

  @override
  String get errWeakPassword =>
      'Sila pilih kata laluan yang lebih kukuh: sekurang-kurangnya 8 aksara dan bukan perkataan biasa.';

  @override
  String get errOffline =>
      'Tiada sambungan internet. Semak Wi-Fi atau data mudah alih anda, kemudian cuba lagi.';

  @override
  String get errUnknown => 'Ada masalah. Sila cuba lagi.';

  @override
  String get tryAgain => 'Cuba lagi';

  @override
  String get starting => 'Membuka Babushka…';

  @override
  String get startingError => 'Kami tidak dapat membuka akaun anda.';

  @override
  String get consentLead => 'Sebelum anda mula';

  @override
  String get consentTitle => 'Privasi anda';

  @override
  String get consentPoint1 =>
      'Maklumat anda disimpan dengan selamat dan hanya digunakan untuk Babushka.';

  @override
  String get consentPoint2 =>
      'Ahli keluarga hanya melihat apa yang anda benarkan. Anda boleh mengubahnya bila-bila masa.';

  @override
  String get consentPoint3 =>
      'Kami tidak sekali-kali menjual maklumat anda atau menggunakannya untuk melatih AI.';

  @override
  String get consentReadMore => 'Baca notis penuh';

  @override
  String get consentHideFull => 'Sembunyi notis penuh';

  @override
  String get consentFull =>
      'Notis ini mematuhi Akta Perlindungan Data Peribadi 2010 Malaysia.\n\nApa yang kami simpan: nama, nombor telefon atau e-mel, tetapan anda, dan apa yang anda tambah kemudian, seperti ubat, daftar masuk dan mesej.\n\nMengapa: untuk menjalankan Babushka bagi anda dan ahli keluarga yang anda pautkan.\n\nSiapa yang melihatnya: anda, ahli keluarga yang anda pautkan (hanya apa yang anda benarkan), dan pentadbir Babushka apabila perlu untuk memastikan perkhidmatan selamat.\n\nHak anda: anda boleh melihat dan membetulkan maklumat anda, mengubah apa yang keluarga boleh lihat, atau berhenti menggunakan Babushka pada bila-bila masa.';

  @override
  String get agree => 'Saya setuju';

  @override
  String get notNow => 'Bukan sekarang';

  @override
  String get consentDeclined =>
      'Anda belum bersetuju, jadi anda telah dilog keluar. Anda boleh kembali bila-bila masa.';

  @override
  String get myFamily => 'Keluarga saya';

  @override
  String get myFamilyHint => 'Tunjuk kod anda supaya keluarga boleh dipautkan';

  @override
  String get yourCode => 'Kod anda';

  @override
  String get codeHowTo =>
      'Minta ahli keluarga anda membuka Babushka, tekan \"Pautkan ahli keluarga\" dan taip kod ini.';

  @override
  String codeValidFor(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sah untuk $minutes minit lagi',
      one: 'Sah untuk 1 minit lagi',
    );
    return '$_temp0';
  }

  @override
  String get codeExpired => 'Kod ini telah tamat tempoh.';

  @override
  String get newCode => 'Dapatkan kod baharu';

  @override
  String get shareWhatsApp => 'Kongsi melalui WhatsApp';

  @override
  String whatsAppMessage(String code) {
    return 'Kod Babushka saya ialah $code. Buka Babushka, tekan \"Pautkan ahli keluarga\" dan taip kod ini. Ia sah selama 15 minit.';
  }

  @override
  String qrLabel(String code) {
    return 'Kod QR untuk $code';
  }

  @override
  String get linkedFamily => 'Keluarga yang dipautkan';

  @override
  String get noFamilyYet => 'Belum ada sesiapa dipautkan.';

  @override
  String whatTheySee(String name) {
    return 'Apa yang $name boleh lihat';
  }

  @override
  String get tapToChange => 'Tekan untuk ubah apa yang mereka boleh lihat';

  @override
  String get permHealth => 'Kesihatan';

  @override
  String get permHealthDesc =>
      'Ubat anda, sama ada anda telah mengambilnya, dan \"Saya OK\" harian anda.';

  @override
  String get permLocation => 'Lokasi';

  @override
  String get permLocationDesc =>
      'Di mana anda berada, dan mesej apabila anda meninggalkan tempat selamat. Tutup sehingga anda menghidupkannya.';

  @override
  String get permAlerts => 'Amaran';

  @override
  String get permAlertsDesc =>
      'Mesej apabila anda menekan SOS atau terlepas daftar masuk harian.';

  @override
  String get permOn => 'Hidup';

  @override
  String get permOff => 'Tutup';

  @override
  String get permSaved => 'Disimpan';

  @override
  String removePerson(String name) {
    return 'Buang $name';
  }

  @override
  String removePersonTitle(String name) {
    return 'Buang $name?';
  }

  @override
  String removePersonBody(String name) {
    return '$name tidak akan melihat apa-apa tentang anda lagi. Anda boleh memaut semula kemudian dengan kod baharu.';
  }

  @override
  String get remove => 'Buang';

  @override
  String get cancel => 'Batal';

  @override
  String get linkAnother => 'Pautkan ahli keluarga lain';

  @override
  String get enterCodeTitle => 'Taip kod mereka';

  @override
  String get enterCodeHelp =>
      'Minta ahli keluarga anda membuka Babushka dan tekan \"Keluarga saya\". Kod 6 digit mereka ada pada skrin itu.';

  @override
  String get relationshipLabel => 'Apakah hubungan anda? (pilihan)';

  @override
  String get relationshipHint => 'Contoh: Anak perempuan';

  @override
  String get link => 'Pautkan';

  @override
  String get linking => 'Memaut…';

  @override
  String get scanQr => 'Imbas kod QR mereka';

  @override
  String get scanQrHelp => 'Halakan kamera anda ke kod QR pada skrin mereka.';

  @override
  String get cameraUnavailable => 'Kamera tidak tersedia. Sila taip kod.';

  @override
  String linkedTo(String name) {
    return 'Anda kini dipautkan dengan $name';
  }

  @override
  String linkedToBody(String name) {
    return '$name menentukan apa yang anda boleh lihat. Anda akan menjumpai mereka di skrin utama.';
  }

  @override
  String get done => 'Selesai';

  @override
  String sharesWithYou(String name) {
    return 'Apa yang $name kongsi dengan anda';
  }

  @override
  String callPerson(String name) {
    return 'Telefon $name';
  }

  @override
  String get seniorDetailPlanned =>
      'Ubat, daftar masuk harian dan amaran SOS mereka akan dipaparkan di sini dalam Sprint 2.';

  @override
  String removeLinkWith(String name) {
    return 'Buang pautan dengan $name';
  }

  @override
  String removeLinkTitle(String name) {
    return 'Buang pautan dengan $name?';
  }

  @override
  String removeLinkBody(String name) {
    return 'Anda tidak akan melihat apa-apa tentang $name lagi. Mereka boleh memaut anda semula dengan kod baharu.';
  }

  @override
  String get account => 'Akaun';

  @override
  String signedInAs(String name) {
    return 'Log masuk sebagai $name';
  }

  @override
  String get needsAccountTitle => 'Perlukan akaun';

  @override
  String get needsAccountBody =>
      'Memautkan ahli keluarga memerlukan akaun yang log masuk. Pratonton ini tidak disambungkan ke pelayan.';
}
