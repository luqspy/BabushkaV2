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
  String get tileChat => 'Mesej';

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
  String get tileChatHint => 'Bersembang dengan keluarga dan kawan';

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
      'Ini memerlukan akaun yang telah log masuk. Pratonton ini tidak disambungkan ke pelayan, jadi ia tidak dapat menyimpan apa-apa.';

  @override
  String get save => 'Simpan';

  @override
  String get saving => 'Menyimpan…';

  @override
  String get saved => 'Disimpan.';

  @override
  String savedFamilySees(String names) {
    return 'Disimpan. $names boleh melihatnya.';
  }

  @override
  String get saveChanges => 'Simpan perubahan';

  @override
  String get change => 'Tukar';

  @override
  String get undo => 'Batal';

  @override
  String get optional => 'Anda boleh langkau bahagian ini.';

  @override
  String get today => 'Hari ini';

  @override
  String get loading => 'Memuatkan…';

  @override
  String get backToHome => 'Kembali ke laman utama';

  @override
  String get statusUnavailable =>
      'Tidak dapat memuatkan berita hari ini. Buka untuk cuba lagi.';

  @override
  String get everyDay => 'Setiap hari';

  @override
  String get onlySomeDays => 'Pada hari tertentu sahaja';

  @override
  String checkInAsk(String names) {
    return 'Tekan butang untuk memberitahu $names bahawa anda sihat hari ini.';
  }

  @override
  String get checkInAskNoFamily =>
      'Tekan butang sekali sehari untuk memberitahu anda sihat. Hubungkan ahli keluarga dalam Keluarga saya supaya ada yang boleh melihatnya.';

  @override
  String checkInThanks(String name) {
    return 'Terima kasih, $name';
  }

  @override
  String get checkInThanksPlain => 'Terima kasih';

  @override
  String checkInDoneFamily(String names) {
    return '$names boleh melihat bahawa anda OK hari ini.';
  }

  @override
  String get checkInDoneNoFamily =>
      'Daftar masuk anda disimpan. Belum ada ahli keluarga yang dihubungkan untuk melihatnya.';

  @override
  String checkedInAt(String time) {
    return 'Daftar masuk pada $time';
  }

  @override
  String checkInDoneHint(String time) {
    return 'Selesai pada $time. Terima kasih.';
  }

  @override
  String get moodQuestion => 'Apa khabar anda hari ini?';

  @override
  String get moodVeryGood => 'Sangat baik';

  @override
  String get moodGood => 'Baik';

  @override
  String get moodOkay => 'Biasa sahaja';

  @override
  String get moodNotGood => 'Kurang baik';

  @override
  String get moodBad => 'Tidak baik';

  @override
  String get checkInNoteLabel =>
      'Ada apa-apa untuk diberitahu kepada keluarga?';

  @override
  String get checkInNoteHint => 'Contoh: Lutut saya sakit sedikit hari ini';

  @override
  String get checkInSection => 'Daftar masuk harian';

  @override
  String checkInWaiting(String time) {
    return 'Belum daftar masuk. Dijangka sebelum $time.';
  }

  @override
  String checkInMissed(String time) {
    return 'Terlepas daftar masuk hari ini (sebelum $time)';
  }

  @override
  String checkInMissedHelp(String name) {
    return 'Mungkin tiada apa-apa, tetapi elok untuk menelefon $name.';
  }

  @override
  String get checkInNotShared => 'Daftar masuk tidak dikongsi dengan anda';

  @override
  String checkInDueBy(String time) {
    return 'Dijangka setiap hari sebelum $time';
  }

  @override
  String get changeCheckInTime => 'Tukar masa daftar masuk';

  @override
  String get checkInTimePickerTitle => 'Jangka daftar masuk sebelum';

  @override
  String moodToday(String mood) {
    return 'Perasaan: $mood';
  }

  @override
  String noteToday(String note) {
    return 'Nota: $note';
  }

  @override
  String notSharedAlerts(String name) {
    return '$name belum menghidupkan amaran untuk anda, jadi daftar masuk dan amaran SOS tidak dipaparkan.';
  }

  @override
  String notSharedHealth(String name) {
    return '$name belum berkongsi maklumat kesihatan dengan anda, jadi ubat tidak dipaparkan.';
  }

  @override
  String get myMedicines => 'Ubat-ubat saya';

  @override
  String theirMedicines(String name) {
    return 'Ubat $name';
  }

  @override
  String get medicineSection => 'Ubat';

  @override
  String get noMedicinesTitle => 'Belum ada ubat';

  @override
  String get noMedicinesBody =>
      'Tambah ubat anda supaya Babushka boleh mengingatkan anda pada masa yang betul. Ahli keluarga juga boleh menambahnya untuk anda.';

  @override
  String noMedicinesTheirs(String name) {
    return 'Belum ada ubat untuk $name. Anda boleh menambahnya di sini.';
  }

  @override
  String get noDosesToday => 'Tiada ubat untuk diambil hari ini.';

  @override
  String get addMedicine => 'Tambah ubat';

  @override
  String get changeMedicine => 'Tukar ubat';

  @override
  String get changeMyMedicines => 'Tambah atau tukar ubat saya';

  @override
  String get manageMedicines => 'Tambah atau tukar ubat';

  @override
  String get iTookIt => 'Saya sudah makan';

  @override
  String doseTakenAt(String time) {
    return 'Diambil pada $time';
  }

  @override
  String get doseUpcoming => 'Belum masanya';

  @override
  String get doseLate => 'Belum diambil';

  @override
  String get doseMissed => 'Terlepas';

  @override
  String doseOpensAt(String time) {
    return 'Anda boleh menandanya mulai $time';
  }

  @override
  String doseOpenUntil(String time) {
    return 'Anda boleh menandanya sehingga $time';
  }

  @override
  String doseClosedAt(String time) {
    return 'Sudah terlambat untuk menandanya. Masanya tamat pada $time';
  }

  @override
  String pillOfColour(String colour) {
    return 'Pil $colour';
  }

  @override
  String get pillWhite => 'Putih';

  @override
  String get pillYellow => 'Kuning';

  @override
  String get pillOrange => 'Oren';

  @override
  String get pillPink => 'Merah jambu';

  @override
  String get pillRed => 'Merah';

  @override
  String get pillBlue => 'Biru';

  @override
  String get pillGreen => 'Hijau';

  @override
  String get pillBrown => 'Perang';

  @override
  String get pillPurple => 'Ungu';

  @override
  String get pillLookLabel => 'Yang mana paling serupa dengan pil anda?';

  @override
  String get pillLookHint =>
      'Gambar hanya menunjukkan bentuk dan warna, bukan ubat anda yang sebenar.';

  @override
  String get pillLookNone => 'Tiada yang serupa';

  @override
  String get chosen => 'Dipilih';

  @override
  String get pillLookWhiteLong => 'Pil putih panjang';

  @override
  String get pillLookWhiteRound => 'Pil putih bulat';

  @override
  String get pillLookWhiteOval => 'Pil putih bujur';

  @override
  String get pillLookWhiteHexagon => 'Pil putih enam segi';

  @override
  String get pillLookYellowRound => 'Pil kuning bulat';

  @override
  String get pillLookYellowOval => 'Pil kuning bujur';

  @override
  String get pillLookPinkRound => 'Pil merah jambu bulat';

  @override
  String get pillLookRedRound => 'Pil merah bulat';

  @override
  String get pillLookOrangeRound => 'Pil oren bulat';

  @override
  String get pillLookBlueLong => 'Pil biru panjang';

  @override
  String get pillLookGreenLong => 'Pil hijau panjang';

  @override
  String get pillLookPurpleOval => 'Pil ungu bujur';

  @override
  String get pillLookBrownRound => 'Pil perang bulat';

  @override
  String get pillLookRedYellowCapsule => 'Kapsul merah dan kuning';

  @override
  String get medicineNameLabel => 'Nama ubat';

  @override
  String get medicineNameHint => 'Contoh: Metformin';

  @override
  String get medicineNameRequired => 'Sila tulis nama ubat.';

  @override
  String get medicineDoseLabel => 'Berapa banyak (boleh dilangkau)';

  @override
  String get medicineDoseHint => 'Contoh: 500 mg, atau 1 biji';

  @override
  String get medicineTimesLabel => 'Pukul berapa?';

  @override
  String get medicineTimesHint =>
      'Telefon akan mengingatkan anda pada setiap masa ini.';

  @override
  String get medicineTimeRequired =>
      'Sila tambah sekurang-kurangnya satu masa.';

  @override
  String get medicineDaysLabel => 'Hari apa?';

  @override
  String get medicineDaysRequired => 'Sila pilih sekurang-kurangnya satu hari.';

  @override
  String get medicineNotesLabel => 'Cara mengambilnya (boleh dilangkau)';

  @override
  String get medicineNotesHint => 'Contoh: Ambil selepas makan';

  @override
  String get medicineNotFound => 'Ubat ini telah dihentikan atau dibuang.';

  @override
  String get addTime => 'Tambah masa';

  @override
  String timeLabel(String time) {
    return 'Masa: $time';
  }

  @override
  String changeTime(String time) {
    return 'Tukar $time';
  }

  @override
  String removeTime(String time) {
    return 'Buang $time';
  }

  @override
  String get stopMedicine => 'Hentikan ubat ini';

  @override
  String get stopMedicineHint =>
      'Sudah berhenti mengambilnya? Hentikan di sini. Dos yang lalu kekal dalam sejarah.';

  @override
  String stopMedicineTitle(String name) {
    return 'Hentikan $name?';
  }

  @override
  String get stopMedicineBody =>
      'Tiada lagi peringatan untuknya. Dos yang lalu kekal dalam sejarah.';

  @override
  String get keepMedicine => 'Kekalkan';

  @override
  String adherenceWeek(int taken, int total) {
    return '$taken daripada $total dos diambil dalam 7 hari lalu';
  }

  @override
  String get adherenceNone => 'Belum ada dos untuk dikira minggu ini.';

  @override
  String get reminderChannel => 'Peringatan ubat';

  @override
  String get alertChannel => 'Amaran SOS';

  @override
  String get reminderTaken => 'Sudah makan';

  @override
  String get reminderSnooze => 'Ingatkan dalam 10 minit';

  @override
  String get reminderBodyDefault => 'Masa untuk makan ubat';

  @override
  String get reminderTimes => 'Bila telefon anda akan mengingatkan';

  @override
  String get remindersOnTitle => 'Peringatan dihidupkan';

  @override
  String get remindersOnBody =>
      'Telefon anda akan berbunyi pada setiap masa ubat, walaupun Babushka ditutup.';

  @override
  String get remindersOffTitle => 'Peringatan dimatikan';

  @override
  String get remindersOffBody =>
      'Hidupkan supaya telefon anda berbunyi apabila tiba masa makan ubat.';

  @override
  String get remindersWhy =>
      'Babushka memerlukan kebenaran anda untuk berbunyi pada masa ubat. Telefon anda akan bertanya selepas ini. Tekan Benarkan.';

  @override
  String get remindersDenied =>
      'Telefon anda tidak membenarkan peringatan. Anda boleh menghidupkannya dalam Tetapan telefon, di bawah Pemberitahuan, kemudian Babushka.';

  @override
  String get remindersWebTitle => 'Peringatan berbunyi pada aplikasi telefon';

  @override
  String get remindersWebBody =>
      'Versi web Babushka ini tidak boleh berbunyi. Pasang Babushka pada telefon anda untuk menerima peringatan ubat.';

  @override
  String get turnOnReminders => 'Hidupkan peringatan';

  @override
  String get sendTestReminder => 'Hantar peringatan percubaan';

  @override
  String get testReminderTitle => 'Ini peringatan percubaan';

  @override
  String get testReminderBody =>
      'Peringatan ubat anda akan kelihatan seperti ini.';

  @override
  String get testReminderSent => 'Dihantar. Lihat di bahagian atas skrin anda.';

  @override
  String sosCountdown(String names, int seconds) {
    return 'Memberi amaran kepada $names dalam $seconds…';
  }

  @override
  String sosCountdownNoFamily(int seconds) {
    return 'Menghantar SOS anda dalam $seconds…';
  }

  @override
  String get sosCancel => 'Batal, saya OK';

  @override
  String get sosSending => 'Menghantar amaran anda…';

  @override
  String get sosFailed =>
      'Amaran anda tidak dapat dihantar. Cuba lagi, atau telefon 999 sekarang.';

  @override
  String get sosActiveTitle => 'SOS anda sedang aktif';

  @override
  String sosSentTo(String names) {
    return '$names telah dimaklumkan';
  }

  @override
  String get sosSentNoFamily => 'SOS anda telah disimpan';

  @override
  String sosSentAt(String time) {
    return 'Dihantar pada $time.';
  }

  @override
  String get sosSeenInApp =>
      'Mereka melihatnya dalam aplikasi Babushka mereka. Telefon mereka atau 999 di bawah.';

  @override
  String get sosNoFamilyBody =>
      'Belum ada ahli keluarga yang menerima amaran anda. Jika anda perlukan bantuan sekarang, telefon 999.';

  @override
  String get callEmergency => 'Telefon 999 (kecemasan)';

  @override
  String get sosImSafe => 'Saya sudah selamat';

  @override
  String get sosKeepOn => 'Kekalkan SOS';

  @override
  String get sosEndTitle => 'Adakah anda sudah selamat?';

  @override
  String get sosEndBody =>
      'Ini menamatkan SOS dan memberitahu keluarga anda bahawa anda selamat.';

  @override
  String get sosEndedTitle => 'Syukur anda selamat';

  @override
  String sosEndedBody(String names) {
    return 'SOS anda telah tamat. $names boleh melihat bahawa anda selamat.';
  }

  @override
  String get sosEndedBodyNoFamily => 'SOS anda telah tamat.';

  @override
  String get sosOpenTitle => 'SOS anda sedang aktif';

  @override
  String get sosOpenHint =>
      'Buka untuk minta bantuan atau memberitahu anda selamat';

  @override
  String sosAlertTitle(String name) {
    return '$name menekan SOS';
  }

  @override
  String sosAlertBody(String time) {
    return 'Pada $time. Telefon sekarang untuk bertanya khabar.';
  }

  @override
  String sosPressedAt(String time) {
    return 'Menekan SOS pada $time';
  }

  @override
  String get sosResolve => 'Tandakan sudah diuruskan';

  @override
  String sosResolveTitle(String name) {
    return 'Adakah $name sudah dibantu?';
  }

  @override
  String sosResolveBody(String name) {
    return 'Ini menamatkan SOS untuk semua orang. Lakukan hanya selepas anda tahu $name selamat.';
  }

  @override
  String get myLocation => 'Lokasi saya';

  @override
  String get locationTitle => 'Lokasi';

  @override
  String get onlyYouSeeLocation =>
      'Hanya anda boleh melihat di mana anda berada';

  @override
  String get onlyYouSeeLocationBody =>
      'Keluarga anda tidak dapat melihat lokasi anda. Jika mahu, anda boleh berkongsi dengan mereka di bawah.';

  @override
  String familySeesLocation(String names) {
    return '$names boleh melihat di mana anda berada';
  }

  @override
  String get familySeesLocationBody =>
      'Mereka dimaklumkan apabila anda tiba di atau meninggalkan tempat selamat, dan boleh melihat anda pada peta. Anda boleh hentikan bila-bila masa.';

  @override
  String get chooseWhoSees => 'Pilih siapa boleh melihatnya';

  @override
  String get changeWhoSees => 'Tukar siapa boleh melihatnya';

  @override
  String get stopSharing => 'Berhenti berkongsi dengan semua';

  @override
  String get stopSharingTitle => 'Berhenti berkongsi lokasi anda?';

  @override
  String stopSharingBody(String names) {
    return '$names tidak lagi dapat melihat di mana anda berada, dan tidak akan dimaklumkan apabila anda tiba di atau meninggalkan tempat selamat.';
  }

  @override
  String get sharingOnWaiting => 'Perkongsian dihidupkan. Mencari lokasi anda…';

  @override
  String sharingOnSent(String ago) {
    return 'Perkongsian dihidupkan. Kali terakhir dihantar $ago.';
  }

  @override
  String get sharingBackgroundNote =>
      'Semasa berkongsi, telefon anda menunjukkan notis kecil di bahagian atas.';

  @override
  String get sharingBrowserNote =>
      'Dalam pelayar web, lokasi anda hanya dihantar semasa halaman ini dibuka.';

  @override
  String get phoneNotSharingTitle => 'Telefon anda belum berkongsi lagi';

  @override
  String phoneNotSharingBody(String name) {
    return 'Anda menghidupkan Lokasi untuk $name, tetapi telefon ini belum membenarkan Babushka menggunakan lokasi anda.';
  }

  @override
  String get allowLocationWhy =>
      'Telefon anda akan bertanya sama ada Babushka boleh menggunakan lokasi anda. Babushka menggunakannya hanya untuk menunjukkan kepada keluarga di mana anda berada, dan untuk menambahnya pada SOS.';

  @override
  String get allowLocation => 'Benarkan lokasi';

  @override
  String get locationBlocked =>
      'Lokasi dimatikan untuk Babushka dalam tetapan telefon. Buka tetapan, pilih Lokasi, kemudian Benarkan.';

  @override
  String get locationServiceOff =>
      'Lokasi (GPS) telefon anda dimatikan. Hidupkannya dalam tetapan telefon.';

  @override
  String get openPhoneSettings => 'Buka tetapan telefon';

  @override
  String get safePlaces => 'Tempat selamat';

  @override
  String get safePlacesSeniorHint =>
      'Keluarga anda dimaklumkan apabila anda tiba di atau meninggalkan tempat-tempat ini.';

  @override
  String get noSafePlacesSenior =>
      'Belum ada tempat selamat. Keluarga anda boleh menambahnya, seperti rumah atau klinik anda.';

  @override
  String get sosSendsLocation =>
      'Apabila anda menekan SOS, lokasi anda dihantar bersama amaran, jika telefon anda membenarkannya.';

  @override
  String get sharingNoticeTitle => 'Babushka sedang berkongsi lokasi anda';

  @override
  String sharingNoticeBody(String names) {
    return '$names boleh melihat di mana anda berada. Untuk berhenti, buka Lokasi saya.';
  }

  @override
  String locationNotShared(String name) {
    return '$name tidak berkongsi lokasi dengan anda.';
  }

  @override
  String get noLocationYet => 'Belum ada lokasi';

  @override
  String noLocationYetBody(String name) {
    return 'Telefon $name belum menghantar lokasi. Ia menghantar lokasi semasa Babushka dibuka dan telefon membenarkan lokasi.';
  }

  @override
  String atZone(String zone) {
    return 'Di $zone';
  }

  @override
  String distanceFromZone(String distance, String zone) {
    return '$distance dari $zone';
  }

  @override
  String get locationReceived => 'Lokasi diterima';

  @override
  String lastSeen(String ago) {
    return 'Kali terakhir dilihat $ago.';
  }

  @override
  String batteryLevel(int pct) {
    return 'Bateri $pct%.';
  }

  @override
  String accurateTo(String distance) {
    return 'Tepat kira-kira $distance.';
  }

  @override
  String get justNow => 'sebentar tadi';

  @override
  String minutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minit lalu',
      one: '1 minit lalu',
    );
    return '$_temp0';
  }

  @override
  String todayAt(String time) {
    return 'hari ini pada $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'semalam pada $time';
  }

  @override
  String dayAt(String day, String time) {
    return '$day pada $time';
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
    return 'Kecil ($size)';
  }

  @override
  String zoneMedium(String size) {
    return 'Sederhana ($size)';
  }

  @override
  String zoneLarge(String size) {
    return 'Besar ($size)';
  }

  @override
  String get zoneOwnShape => 'Bentuk sendiri';

  @override
  String get zoneShapeCircle => 'Bulatan di sekeliling satu tempat';

  @override
  String get zoneShapeDrawn => 'Lukis bentuk sendiri';

  @override
  String get zoneShapeDrawnHint =>
      'Untuk tempat yang tidak bulat, seperti kawasan perumahan atau taman.';

  @override
  String drawShapeHint(int min, int max) {
    return 'Ketik peta di setiap bucu tempat itu, mengikut urutan di sekelilingnya. Gunakan $min hingga $max bucu.';
  }

  @override
  String get noCornersYet => 'Belum ada bucu.';

  @override
  String cornersSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bucu setakat ini',
      one: '1 bucu setakat ini',
    );
    return '$_temp0';
  }

  @override
  String get undoLastCorner => 'Buat asal bucu terakhir';

  @override
  String get startAgain => 'Mula semula';

  @override
  String get moveMapHint =>
      'Untuk melukis di tempat lain, alihkan peta atau gunakan butang di bawah.';

  @override
  String tooManyCorners(int max) {
    return 'Itu bilangan bucu paling banyak bagi satu tempat ($max). Buat asal satu untuk mengalihkannya.';
  }

  @override
  String cornersNeeded(int min) {
    return 'Ketik sekurang-kurangnya $min bucu pada peta.';
  }

  @override
  String get cornersCrossing =>
      'Dua sisi bersilang. Buat asal bucu terakhir, atau mula semula dan ketik bucu mengikut urutan di sekeliling tempat itu.';

  @override
  String get shapeTooThin =>
      'Bentuk ini terlalu nipis. Jadikan lebarnya sekurang-kurangnya kira-kira 50 m, supaya lokasi telefon dapat membezakan di dalam dan di luar.';

  @override
  String get shapeTooBig =>
      'Bentuk ini terlalu besar. Pastikan setiap bucu dalam lingkungan 5 km dari tengahnya.';

  @override
  String get drawnShapeNeedsMap =>
      'Tempat ini mempunyai bentuk sendiri yang dilukis pada peta. Peta tidak tersedia di sini, jadi bentuknya kekal. Anda masih boleh menukar nama atau membuangnya.';

  @override
  String zoneArrived(String name, String zone, String when) {
    return '$name tiba di $zone $when';
  }

  @override
  String zoneLeft(String name, String zone, String when) {
    return '$name meninggalkan $zone $when';
  }

  @override
  String get zoneArrivedHint => 'Ketik untuk melihatnya pada peta.';

  @override
  String get zoneLeftHint =>
      'Ketik untuk melihat di mana mereka sekarang, atau hubungi mereka.';

  @override
  String get seeOnMap => 'Lihat pada peta';

  @override
  String safePlacesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tempat selamat ($count)',
      one: 'Tempat selamat (1)',
      zero: 'Tambah tempat selamat',
    );
    return '$_temp0';
  }

  @override
  String whereIs(String name) {
    return 'Di mana $name?';
  }

  @override
  String get mapNotSetUpTitle => 'Tiada peta dalam versi ini';

  @override
  String get mapNotSetUpBody =>
      'Salinan Babushka ini dibina tanpa kunci Google Maps, jadi peta tidak dipaparkan. Lokasi mereka ditulis di bawah.';

  @override
  String sosSentFromHere(String time) {
    return 'SOS dihantar pada $time dari pin merah';
  }

  @override
  String get getDirections => 'Dapatkan arah';

  @override
  String noSafePlaces(String name) {
    return 'Belum ada tempat selamat untuk $name. Tambah rumah, klinik atau masjid mereka, dan anda akan dimaklumkan apabila mereka tiba atau pergi.';
  }

  @override
  String get noSafePlacesTitle => 'Belum ada tempat selamat';

  @override
  String get changeSafePlaces => 'Tukar tempat selamat';

  @override
  String get recentMovements => '7 hari lalu';

  @override
  String get noRecentMovements =>
      'Tiada ketibaan atau pemergian dalam 7 hari lalu.';

  @override
  String get locationKeptFor => 'Lokasi dipadam selepas 30 hari.';

  @override
  String get hereNow => 'Di sini sekarang';

  @override
  String get notHere => 'Tiada di sini';

  @override
  String get notKnownYet => 'Belum diketahui';

  @override
  String safePlacesFor(String name) {
    return 'Tempat selamat $name';
  }

  @override
  String safePlacesCaregiverHint(String name) {
    return 'Anda dimaklumkan apabila $name tiba di atau meninggalkan salah satu tempat ini.';
  }

  @override
  String get addSafePlace => 'Tambah tempat selamat';

  @override
  String get changeSafePlace => 'Tukar tempat selamat';

  @override
  String get zoneNameLabel => 'Nama tempat';

  @override
  String get zoneNameHint => 'Contohnya: Rumah';

  @override
  String get zoneNameRequired => 'Sila beri nama tempat ini.';

  @override
  String get zonePlaceRequired =>
      'Sila pilih di mana tempat itu, menggunakan salah satu butang di atas.';

  @override
  String get whereIsIt => 'Di mana tempatnya?';

  @override
  String get noPlaceChosen => 'Belum dipilih.';

  @override
  String get placeSavedBefore => 'Lokasi yang disimpan';

  @override
  String get placeFromMap => 'Tempat yang anda ketik pada peta';

  @override
  String get placeFromMyPosition => 'Tempat anda berada sekarang';

  @override
  String placeFromSenior(String name) {
    return 'Tempat $name kali terakhir dilihat';
  }

  @override
  String useSeniorPosition(String name) {
    return 'Guna tempat $name berada';
  }

  @override
  String get useMyPosition => 'Guna tempat saya sekarang';

  @override
  String get cannotUseMyPosition =>
      'Telefon anda belum membenarkan Babushka menggunakan lokasi anda. Gunakan cara lain di bawah.';

  @override
  String get cannotFindMyPosition =>
      'Tidak dapat mencari lokasi anda. Cuba lagi di luar, atau gunakan cara lain.';

  @override
  String get addressLabel => 'Atau taip alamat';

  @override
  String get addressHint => 'Contohnya: 12 Jalan Masjid, Gelugor';

  @override
  String get findAddress => 'Cari alamat ini';

  @override
  String get addressNotFound =>
      'Tiada tempat ditemui untuk alamat itu. Semak ejaan, atau tambah nama bandar.';

  @override
  String useThisAddress(String label) {
    return 'Guna: $label';
  }

  @override
  String get addressSearchPhoneOnly =>
      'Menaip alamat berfungsi dalam aplikasi telefon. Di sini, gunakan lokasi atau ketik peta.';

  @override
  String get addressSearchPhoneOnlyNoMap =>
      'Menaip alamat berfungsi dalam aplikasi telefon. Di sini, gunakan lokasi mereka atau lokasi anda.';

  @override
  String zoneOnMap(String zone, String size) {
    return '$zone, $size, ditunjukkan pada peta';
  }

  @override
  String get howBig => 'Berapa besar?';

  @override
  String howBigHint(String name) {
    return 'Pilih saiz yang meliputi seluruh tempat, supaya pergerakan $name di dalamnya tidak dilaporkan.';
  }

  @override
  String get removeZone => 'Buang tempat ini';

  @override
  String removeZoneTitle(String zone, String name) {
    return 'Buang $zone daripada tempat selamat $name?';
  }

  @override
  String removeZoneBody(String name) {
    return 'Anda tidak lagi akan dimaklumkan apabila $name tiba di atau meninggalkannya.';
  }

  @override
  String get zoneGone => 'Tempat selamat ini telah dibuang.';

  @override
  String get sosLocationSent => 'Lokasi anda dihantar bersama amaran.';

  @override
  String get sosLocationNotSent =>
      'Lokasi anda tidak dihantar: telefon ini tidak membenarkannya.';

  @override
  String get sosHasLocation => 'Lokasi mereka dihantar bersama amaran.';

  @override
  String get sosNoLocationForCaregiver =>
      'Tiada lokasi dihantar bersama amaran ini.';

  @override
  String get notSharedWithYou => 'Tidak dikongsi dengan anda';

  @override
  String dosesMissedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dos tertinggal hari ini',
      one: '1 dos tertinggal hari ini',
    );
    return '$_temp0';
  }

  @override
  String get sharesNothing => 'Belum ada yang dikongsi';

  @override
  String sharesList(String list) {
    return 'Dikongsi: $list';
  }

  @override
  String get learnIntro =>
      'Pelajaran pendek yang boleh dibaca atau didengar. Ambil masa anda: anda boleh berhenti dan sambung bila-bila masa.';

  @override
  String get continueLearning => 'Sambung belajar';

  @override
  String continueNext(String lesson) {
    return 'Seterusnya: $lesson';
  }

  @override
  String get myBadges => 'Lencana saya';

  @override
  String badgesCount(int earned, int total) {
    return '$earned daripada $total diperoleh';
  }

  @override
  String get coursesHeading => 'Kursus';

  @override
  String courseNotStarted(int minutes) {
    return 'Belum mula · kira-kira $minutes minit';
  }

  @override
  String lessonsDone(int done, int total) {
    return '$done daripada $total pelajaran selesai';
  }

  @override
  String get courseFinished => 'Selesai';

  @override
  String get noCourses =>
      'Belum ada kursus. Kursus baharu akan dipaparkan di sini.';

  @override
  String get courseLead => 'Kursus';

  @override
  String get startCourse => 'Mulakan pelajaran pertama';

  @override
  String continueWith(String lesson) {
    return 'Sambung: $lesson';
  }

  @override
  String get readAgain => 'Baca semula dari awal';

  @override
  String get lessonsHeading => 'Pelajaran';

  @override
  String get lessonDone => 'Selesai';

  @override
  String lessonDoneScore(int right, int total) {
    return 'Selesai · $right daripada $total betul kali pertama';
  }

  @override
  String get lessonUpNext => 'Seterusnya';

  @override
  String get lessonNotYet => 'Belum dibaca';

  @override
  String get lessonGone => 'Pelajaran ini tidak lagi tersedia.';

  @override
  String lessonOf(int number, int total) {
    return 'Pelajaran $number daripada $total';
  }

  @override
  String get readAloud => 'Bacakan untuk saya';

  @override
  String get stopReading => 'Berhenti membaca';

  @override
  String get noVoice =>
      'Telefon ini tidak dapat membaca dengan kuat dalam Bahasa Melayu. Anda boleh menambah suara dalam Tetapan telefon, di bawah Teks-ke-pertuturan.';

  @override
  String answerQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jawab $count soalan',
    );
    return '$_temp0';
  }

  @override
  String get finishLesson => 'Saya sudah habis pelajaran ini';

  @override
  String questionOf(int number, int total) {
    return 'Soalan $number daripada $total';
  }

  @override
  String get quizRight => 'Betul';

  @override
  String get quizWrong => 'Belum tepat. Baca ini, kemudian cuba jawapan lain.';

  @override
  String get quizNotThis => 'Bukan yang ini';

  @override
  String get quizRightAnswer => 'Jawapan betul';

  @override
  String get nextQuestion => 'Soalan seterusnya';

  @override
  String get finishQuiz => 'Habiskan pelajaran';

  @override
  String get lessonFinished => 'Pelajaran selesai';

  @override
  String resultRight(int right, int total) {
    return 'Anda menjawab $right daripada $total dengan betul pada cubaan pertama.';
  }

  @override
  String get resultAllRight =>
      'Semua jawapan betul pada cubaan pertama. Syabas.';

  @override
  String get resultNoQuiz => 'Syabas. Kemajuan anda telah disimpan.';

  @override
  String courseFinishedNote(String course) {
    return 'Anda telah menamatkan $course.';
  }

  @override
  String newBadge(String badge) {
    return 'Lencana baharu: $badge';
  }

  @override
  String get nextLesson => 'Pelajaran seterusnya';

  @override
  String get backToCourse => 'Kembali ke kursus';

  @override
  String get backToCourses => 'Kembali ke semua kursus';

  @override
  String get badgesIntro =>
      'Anda memperoleh lencana untuk pelajaran pertama, untuk setiap kursus yang ditamatkan, dan untuk markah penuh.';

  @override
  String get badgesEarned => 'Diperoleh';

  @override
  String get badgesToEarn => 'Belum diperoleh';

  @override
  String badgeEarnedOn(String date) {
    return 'Diperoleh pada $date';
  }

  @override
  String get noBadgesYet =>
      'Belum ada. Habiskan pelajaran pertama untuk memperolehnya.';

  @override
  String get aiNotice =>
      'Saya Kuro, kawan AI anda. Saya program komputer, bukan manusia. Saya tidak boleh memberi nasihat perubatan. Dalam kecemasan, tekan SOS.';

  @override
  String get companionStarters => 'Tidak pasti mahu cakap apa? Tekan satu:';

  @override
  String get starterLonely => 'Saya rasa sunyi hari ini';

  @override
  String get starterCheerful => 'Ceritakan sesuatu yang menggembirakan';

  @override
  String get starterPlan => 'Bantu saya merancang hari saya';

  @override
  String get starterMemories => 'Mari berbual tentang zaman dahulu';

  @override
  String get chatYou => 'Anda';

  @override
  String get messageLabel => 'Mesej anda';

  @override
  String get send => 'Hantar';

  @override
  String get aiWriting => 'Kawan AI anda sedang menulis…';

  @override
  String get messageEmpty => 'Sila tulis mesej dahulu.';

  @override
  String get deleteChat => 'Padam perbualan ini';

  @override
  String get deleteChatTitle => 'Padam perbualan anda dengan kawan AI?';

  @override
  String get deleteChatBody =>
      'Semua mesej akan dibuang. Ini tidak boleh dibatalkan.';

  @override
  String get deleteAction => 'Padam';

  @override
  String get maskedNote =>
      'Kami menyembunyikan nombor yang kelihatan seperti nombor IC atau kad. Jangan sekali-kali kongsikannya.';

  @override
  String get supportTitle => 'Anda tidak keseorangan';

  @override
  String get supportBody =>
      'Befrienders adalah percuma, sulit dan dibuka 24 jam. Anda boleh bercakap tentang apa sahaja.';

  @override
  String get callBefrienders => 'Hubungi Befrienders 03-7627 2929';

  @override
  String get call999 => 'Hubungi 999 (kecemasan)';

  @override
  String supportAlerted(String names) {
    return 'Kami telah memberitahu $names bahawa anda mungkin memerlukan sokongan. Mereka tidak ditunjukkan apa yang anda tulis.';
  }

  @override
  String get aiNotConfigured =>
      'Pembantu AI belum dihidupkan. Sila cuba lagi kemudian.';

  @override
  String aiWaitMinutes(int minutes) {
    return 'Anda telah banyak bertanya sebentar tadi. Sila tunggu $minutes minit dan cuba lagi.';
  }

  @override
  String get aiWaitTomorrow =>
      'Anda telah banyak menggunakan AI hari ini. Sila cuba lagi esok.';

  @override
  String aiTooLong(int max) {
    return 'Ini terlalu panjang. Sila pendekkan kepada kurang daripada $max huruf.';
  }

  @override
  String get aiBlocked =>
      'AI tidak dapat menjawabnya. Sila cuba tanya dengan cara lain.';

  @override
  String get aiFailed =>
      'AI tidak menjawab sekarang. Sila cuba lagi dalam beberapa minit.';

  @override
  String get aiNeedsConsent =>
      'Sila baca dan bersetuju dengan notis AI dahulu, kemudian cuba lagi.';

  @override
  String get aiConsentTitle => 'Sebelum anda menggunakan AI';

  @override
  String get aiConsentLead =>
      'Kawan AI, penyemak penipuan dan pembantu pelajaran menggunakan kecerdasan buatan (AI).';

  @override
  String get aiConsentPoint1 =>
      'Ia program komputer, bukan manusia, dan boleh membuat kesilapan. Ia tidak memberi nasihat perubatan.';

  @override
  String get aiConsentPoint2 =>
      'Apa yang anda taip dihantar kepada AI Gemini milik Google untuk menulis jawapan. Google mungkin menggunakannya untuk menambah baik perkhidmatannya, jadi jangan sekali-kali taip nombor IC, bank atau kad, atau kata laluan anda.';

  @override
  String get aiConsentPoint3 =>
      'Perbualan dengan kawan AI disimpan supaya anda boleh menyambungnya kemudian, dan anda boleh memadamnya bila-bila masa. Jika anda menulis sesuatu yang kedengaran seperti anda dalam bahaya, keluarga yang menerima amaran anda akan diberitahu bahawa anda mungkin memerlukan sokongan, tetapi bukan apa yang anda tulis.';

  @override
  String get aiTurnOff => 'Matikan ciri AI';

  @override
  String get aiTurnOffTitle => 'Matikan ciri AI?';

  @override
  String get aiTurnOffBody =>
      'Kawan AI, penyemak penipuan dan pembantu pelajaran akan bertanya sekali lagi sebelum anda boleh menggunakannya. Perbualan yang disimpan kekal sehingga anda memadamnya.';

  @override
  String get aiTurnOffConfirm => 'Matikan';

  @override
  String get scamIntro =>
      'Salin mesej yang anda terima dan tampal di sini. Anda juga boleh menaip apa yang pemanggil beritahu anda.';

  @override
  String get scamMessageLabel => 'Mesej itu';

  @override
  String get paste => 'Tampal';

  @override
  String get pasteEmpty =>
      'Tiada apa yang disalin. Salin mesej dahulu, atau taipkannya.';

  @override
  String get checkMessage => 'Semak mesej ini';

  @override
  String get scamLikely => 'Kemungkinan besar penipuan';

  @override
  String get scamSuspicious => 'Berhati-hati: ini kelihatan mencurigakan';

  @override
  String get scamNoSigns => 'Tiada tanda amaran yang jelas';

  @override
  String get scamNoSignsNote =>
      'Ini tidak membuktikan ia selamat. Jika ia meminta wang atau kod, semak dengan orang atau syarikat itu menggunakan nombor yang anda sudah tahu.';

  @override
  String get scamWhy => 'Sebab';

  @override
  String get scamWhatToDo => 'Apa yang perlu dibuat';

  @override
  String get scamIfLost =>
      'Jika anda sudah memberi wang, kod atau butiran bank: hubungi bank anda sekarang, kemudian Pusat Respons Scam Kebangsaan di 997 (8 pagi hingga 8 malam, setiap hari).';

  @override
  String get call997 => 'Hubungi 997';

  @override
  String get checkAnother => 'Semak mesej lain';

  @override
  String get scamAiNote =>
      'Disemak oleh AI, yang boleh membuat kesilapan. Jika ragu-ragu, jangan balas, dan tanya keluarga anda.';

  @override
  String get askAboutLesson => 'Tanya soalan tentang pelajaran ini';

  @override
  String get helperTitle => 'Tanya tentang pelajaran ini';

  @override
  String helperIntro(String lesson) {
    return 'Tanya apa sahaja tentang \"$lesson\", atau cara melakukannya di telefon anda. Jawapan datang daripada AI, yang boleh membuat kesilapan.';
  }

  @override
  String get questionLabel => 'Soalan anda';

  @override
  String get questionExample => 'Contoh: Bagaimana mahu besarkan tulisan?';

  @override
  String get ask => 'Tanya';

  @override
  String get aiThinking => 'Sedang mencari jawapan…';

  @override
  String get questionEmpty => 'Sila tulis soalan dahulu.';

  @override
  String get youAsked => 'Anda bertanya';

  @override
  String get backToLesson => 'Kembali ke pelajaran';

  @override
  String supportAlertTitle(String name) {
    return '$name mungkin memerlukan sokongan';
  }

  @override
  String supportAlertBody(String time) {
    return 'Pada $time, satu mesej kepada kawan AI kedengaran sangat sedih. Sila hubungi mereka.';
  }

  @override
  String supportPrivate(String name) {
    return 'Anda tidak ditunjukkan apa yang $name tulis.';
  }

  @override
  String supportResolve(String name) {
    return 'Saya sudah bertanya khabar $name';
  }

  @override
  String supportResolveTitle(String name) {
    return 'Sudahkah anda bercakap dengan $name?';
  }

  @override
  String get supportResolveBody =>
      'Ini membuang amaran untuk semua ahli keluarga yang menerima amaran.';

  @override
  String get supportResolveConfirm => 'Ya, buang amaran';

  @override
  String get speak => 'Bercakap';

  @override
  String get speakStop => 'Berhenti mendengar';

  @override
  String get speakListening =>
      'Sedang mendengar. Telefon anda menukar kata-kata anda menjadi tulisan dalam kotak. Tekan Berhenti mendengar apabila selesai.';

  @override
  String get speakNoPermission =>
      'Babushka tidak dapat menggunakan mikrofon. Anda boleh membenarkannya dalam tetapan telefon, atau taip sahaja.';

  @override
  String get speakUnavailable =>
      'Telefon anda tidak dapat menukar percakapan dalam bahasa ini menjadi tulisan. Sila taip sahaja.';

  @override
  String get speakNoSpeech =>
      'Saya tidak mendengar apa-apa. Tekan Bercakap dan cuba lagi.';

  @override
  String get speakFailed =>
      'Bercakap tidak berjaya kali ini. Sila cuba lagi, atau taip sahaja.';

  @override
  String get aiRepliesTitle => 'Balasan kawan AI';

  @override
  String get aiRepliesHint => 'Untuk bercakap dan bukannya menaip.';

  @override
  String get aiRepliesShow => 'Tunjukkan balasan';

  @override
  String get aiRepliesRead => 'Bacakan juga';

  @override
  String get aiRepliesReadHint =>
      'Setiap balasan baharu dibacakan dengan sendiri.';

  @override
  String nudgeTitle(String name) {
    return 'Mahu telefon $name?';
  }

  @override
  String get nudgeBody =>
      'Mendengar suara yang dikenali boleh menceriakan hari.';

  @override
  String nudgeCall(String name) {
    return 'Telefon $name';
  }

  @override
  String nudgeNoPhone(String name) {
    return '$name belum menambah nombor telefon dalam Babushka. Mungkin telefon mereka dari telefon anda hari ini.';
  }

  @override
  String get nudgeLinkTitle => 'Mahu berhubung dengan keluarga anda di sini?';

  @override
  String get nudgeLinkBody =>
      'Apabila ahli keluarga dihubungkan dengan anda, anda boleh menelefon mereka dari kawan AI.';

  @override
  String get nudgeShowCode => 'Tunjukkan kod keluarga saya';

  @override
  String get memoryBook => 'Buku kenangan saya';

  @override
  String get memoryBookHint => 'Ingat dan simpan kisah-kisah hidup anda';

  @override
  String get memoryBookIntro =>
      'Soalan-soalan lembut membantu anda mengingati dan menyimpan kisah-kisah hidup anda. Latihan ingatan yang kecil untuk dibuat bila-bila hari, dan dikongsi dengan keluarga jika anda mahu. Kisah anda peribadi kecuali anda berkongsi.';

  @override
  String get memoryNew => 'Ceritakan kisah baharu';

  @override
  String get memoryEmpty =>
      'Buku kenangan anda masih kosong. Ceritakan kisah pertama anda.';

  @override
  String get memoryChooseTopic => 'Apa yang anda mahu kenang?';

  @override
  String get memoryIntro =>
      'Pilih satu topik. Jawab sebanyak atau sesedikit yang anda mahu, dengan menaip atau bercakap. Tiada apa disimpan sehingga anda memilih.';

  @override
  String get memoryTopicChildhood => 'Zaman kanak-kanak';

  @override
  String get memoryTopicSchool => 'Zaman sekolah';

  @override
  String get memoryTopicWedding => 'Perkahwinan saya';

  @override
  String get memoryTopicWork => 'Kerjaya saya';

  @override
  String get memoryTopicFestivals => 'Perayaan';

  @override
  String get memoryTopicFood => 'Makanan dan resipi';

  @override
  String get memoryTopicOther => 'Perkara lain';

  @override
  String get memoryAnswerLabel => 'Jawapan anda';

  @override
  String get memoryMakeHint =>
      'Apabila anda sedia, kawan AI boleh menulisnya sebagai kisah.';

  @override
  String get memoryMake => 'Jadikan kisah';

  @override
  String get memoryWriting => 'Sedang menulis kisah anda…';

  @override
  String get memoryTooShort =>
      'Ceritakan sedikit lagi dahulu, kemudian cuba lagi.';

  @override
  String get memoryFull =>
      'Banyak yang telah diceritakan. Jadikan kisah sekarang; anda boleh mulakan kisah lain selepas itu.';

  @override
  String get memoryReviewHint =>
      'Baca atau dengar. Anda boleh mengubah mana-mana perkataan sebelum menyimpan.';

  @override
  String get storyTitleLabel => 'Tajuk';

  @override
  String get storyBodyLabel => 'Kisah';

  @override
  String get storyNeedsWords =>
      'Sila beri kisah ini tajuk dan beberapa perkataan.';

  @override
  String get memorySave => 'Simpan dalam buku kenangan';

  @override
  String get memoryThrowAway => 'Buang';

  @override
  String get memoryThrowTitle => 'Buang kisah ini?';

  @override
  String get memoryThrowBody => 'Kisah dan perbualan ini akan hilang.';

  @override
  String get memoryLeaveTitle => 'Tinggalkan kisah ini?';

  @override
  String get memoryLeaveBody =>
      'Apa yang anda ceritakan setakat ini akan hilang, kerana tiada apa disimpan sehingga anda memilih.';

  @override
  String get memoryLeave => 'Tinggalkan';

  @override
  String get storySaved => 'Disimpan dalam buku kenangan anda.';

  @override
  String get storySavedShare =>
      'Disimpan dalam buku kenangan anda. Mahu keluarga anda membacanya? Tandakan siapa di bawah.';

  @override
  String get storyPrivate => 'Hanya anda boleh membaca';

  @override
  String storySharedWith(String names) {
    return 'Dikongsi dengan $names';
  }

  @override
  String storyHeartsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hati',
      one: '1 hati',
    );
    return '$_temp0';
  }

  @override
  String storyHearts(String names) {
    return '$names menghantar hati untuk kisah ini.';
  }

  @override
  String get storyShareTitle => 'Siapa boleh membaca kisah ini';

  @override
  String get storyShareHint =>
      'Hanya orang yang anda tandakan. Anda boleh mengubahnya bila-bila masa.';

  @override
  String get storyShareNobody =>
      'Belum ada ahli keluarga yang dihubungkan dengan anda, jadi hanya anda boleh membacanya.';

  @override
  String get storyEdit => 'Ubah perkataan';

  @override
  String get storySaveChanges => 'Simpan perubahan';

  @override
  String get storyDelete => 'Padam kisah ini';

  @override
  String get storyDeleteTitle => 'Padam kisah ini?';

  @override
  String get storyDeleteBody => 'Ia akan hilang dari buku kenangan anda.';

  @override
  String get storyDeleteBodyShared =>
      'Ia akan hilang dari buku kenangan anda, dan keluarga anda tidak lagi dapat melihatnya.';

  @override
  String get storyGone => 'Kisah ini tiada lagi dalam buku kenangan anda.';

  @override
  String storiesTitle(String name) {
    return 'Kisah yang dikongsi $name';
  }

  @override
  String get storiesNone => 'Belum ada yang dikongsi';

  @override
  String storiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kisah',
      one: '1 kisah',
    );
    return '$_temp0';
  }

  @override
  String storyNewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kisah baharu',
      one: '1 kisah baharu',
    );
    return '$_temp0';
  }

  @override
  String storiesEmpty(String name) {
    return '$name belum berkongsi sebarang kisah dengan anda. Kisah datang daripada berbual dengan kawan AI dalam Babushka.';
  }

  @override
  String get storyNew => 'Baharu';

  @override
  String storyBanner(String name) {
    return '$name berkongsi kisah dengan anda';
  }

  @override
  String storyBy(String name) {
    return 'Kisah oleh $name';
  }

  @override
  String storyNoLongerShared(String name) {
    return '$name tidak lagi berkongsi kisah ini dengan anda.';
  }

  @override
  String heartSend(String name) {
    return 'Hantar hati kepada $name';
  }

  @override
  String heartSent(String name) {
    return 'Anda menghantar hati kepada $name untuk kisah ini.';
  }

  @override
  String get heartTakeBack => 'Tarik balik hati';

  @override
  String get memoryNotesTitle => 'Perkara yang selalu anda bualkan';

  @override
  String get memoryEventsTitle => 'Peristiwa hidup yang anda sebut';

  @override
  String memoryNotesMentions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dibualkan $count kali',
      one: 'Dibualkan sekali',
    );
    return '$_temp0';
  }

  @override
  String get memoryTellThis => 'Ceritakan kisah ini';

  @override
  String get memoryNoteRemove => 'Buang';

  @override
  String get memoryNoteRemoveTitle => 'Buang catatan ini?';

  @override
  String get memoryNoteRemoveBody =>
      'Babushka akan memadamnya dan tidak akan mencatatnya lagi.';

  @override
  String get memoryNotesOffTitle => 'Catatan tentang apa yang anda bualkan';

  @override
  String get memoryNotesOffBody =>
      'Babushka boleh menyimpan catatan tentang orang, tempat dan peristiwa hidup yang anda bualkan dengan kawan AI anda, untuk membantu anda mengingat dan mencadangkan kisah. Hanya anda boleh melihatnya. Anda boleh mematikannya bila-bila masa, dan catatan itu akan dipadam.';

  @override
  String get memoryNotesTurnOn => 'Hidupkan catatan ingatan';

  @override
  String get memoryNotesTurnOff => 'Matikan catatan ingatan';

  @override
  String get memoryNotesOffConfirmTitle => 'Matikan catatan ingatan?';

  @override
  String get memoryNotesOffConfirmBody =>
      'Semua catatan anda akan dipadam. Kisah yang anda simpan kekal.';

  @override
  String get memoryNotesEmpty =>
      'Belum ada catatan. Semasa anda berbual dengan kawan AI anda, orang, tempat dan peristiwa hidup yang anda sebut akan muncul di sini.';

  @override
  String get memoryNotesHow =>
      'Catatan ini dikesan dengan peraturan perkataan yang mudah, bukan oleh AI, jadi ada yang mungkin salah. Buang mana-mana yang anda tidak mahu. Hanya anda boleh melihatnya.';

  @override
  String get noteThemeCooking => 'Memasak dan makanan';

  @override
  String get noteThemeFaith => 'Agama dan doa';

  @override
  String get noteThemeWork => 'Pekerjaan';

  @override
  String get noteThemeSchool => 'Zaman sekolah';

  @override
  String get noteThemeFestivals => 'Perayaan';

  @override
  String get noteThemeHealth => 'Kesihatan';

  @override
  String get noteThemeGarden => 'Berkebun';

  @override
  String get noteThemeTravel => 'Perjalanan';

  @override
  String get noteThemeFamily => 'Keluarga';

  @override
  String get noteThemeMusic => 'Muzik dan lagu';

  @override
  String get eventMarriage => 'Berkahwin';

  @override
  String get eventBirth => 'Kelahiran dalam keluarga';

  @override
  String get eventMoved => 'Berpindah rumah';

  @override
  String get eventWork => 'Alam pekerjaan';

  @override
  String get eventRetired => 'Bersara';

  @override
  String get eventSchool => 'Persekolahan';

  @override
  String get eventLoss => 'Kehilangan orang tersayang';

  @override
  String get eventFestival => 'Perayaan';

  @override
  String eventYear(int year) {
    return 'Pada tahun $year';
  }

  @override
  String eventAge(int age) {
    return 'Pada umur $age';
  }

  @override
  String eventQuote(String quote) {
    return 'Anda berkata: “$quote”';
  }

  @override
  String get memoryRemember => 'Ingat lebih lagi tentang ini';

  @override
  String get memoryRememberTitle => 'Ingat lebih lagi';

  @override
  String get memoryRevisitReviewHint =>
      'Ini kisah anda bersama apa yang anda ingat. Baca atau dengar, betulkan apa-apa, kemudian kemas kini kisah anda.';

  @override
  String get memoryUpdate => 'Kemas kini kisah saya';

  @override
  String get memoryKeepOld => 'Kekalkan kisah seperti dahulu';

  @override
  String get memorySkip => 'Langkau soalan ini';

  @override
  String get memorySkipSaid => 'Saya mahu langkau soalan ini.';

  @override
  String get chatFamilyIntro =>
      'Tulis kepada keluarga anda di sini. Hanya anda dan orang itu boleh membaca perbualan anda.';

  @override
  String get chatNoFamily =>
      'Belum ada ahli keluarga yang dipautkan. Tunjukkan kod keluarga anda supaya mereka boleh menyertai anda.';

  @override
  String get chatNoMessages => 'Belum ada mesej';

  @override
  String chatUnread(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesej baharu',
      one: '1 mesej baharu',
    );
    return '$_temp0';
  }

  @override
  String chatLastFromMe(String text) {
    return 'Anda: $text';
  }

  @override
  String get chatRemoved => 'Mesej dibuang';

  @override
  String get chatSending => 'Menghantar…';

  @override
  String get chatNotSent => 'Tidak dihantar. Ketik untuk cuba lagi.';

  @override
  String chatMessageSemantics(String who, String when, String text) {
    return '$who, $when. $text';
  }

  @override
  String get chatCantSendBlocked =>
      'Anda tidak boleh menghantar mesej di sini, kerana salah seorang daripada anda telah menyekat yang lain.';

  @override
  String get chatCantSendLink =>
      'Anda tidak lagi dipautkan, jadi anda tidak boleh menghantar mesej di sini. Anda masih boleh membacanya.';

  @override
  String get chatCantSendBanned =>
      'Anda tidak boleh menulis dalam kumpulan lagi, kerana laporan kepada pasukan Babushka. Anda masih boleh membaca.';

  @override
  String chatNoAlerts(String name) {
    return 'Babushka belum boleh menghantar pemberitahuan. $name akan melihat mesej anda apabila membuka aplikasi nanti.';
  }

  @override
  String chatWithName(String name) {
    return 'Berbual dengan $name';
  }

  @override
  String chatWithNameHint(String name) {
    return 'Hantar mesej kepada $name';
  }

  @override
  String get messageOptions => 'Pilihan mesej';

  @override
  String get messageCopy => 'Salin perkataan';

  @override
  String get messageCopied => 'Disalin';

  @override
  String get messageRemove => 'Buang mesej saya';

  @override
  String get messageRemoveTitle => 'Buang mesej ini?';

  @override
  String get messageRemoveBody =>
      'Semua orang akan melihat “Mesej dibuang” sebagai gantinya.';

  @override
  String get messageRemoveAction => 'Buang';

  @override
  String get messageReport => 'Laporkan mesej ini';

  @override
  String blockPerson(String name) {
    return 'Sekat $name';
  }

  @override
  String blockTitle(String name) {
    return 'Sekat $name?';
  }

  @override
  String blockBody(String name) {
    return 'Anda tidak akan melihat mesej mereka, dan mereka tidak boleh menghantar mesej kepada anda. Mereka tidak akan diberitahu. Anda boleh nyahsekat mereka kemudian dalam Orang yang anda sekat.';
  }

  @override
  String get blockAction => 'Sekat';

  @override
  String blockDone(String name) {
    return '$name telah disekat.';
  }

  @override
  String get reportTitle => 'Laporkan mesej ini';

  @override
  String reportIntro(String name) {
    return 'Pasukan Babushka akan membaca laporan anda. $name tidak akan diberitahu siapa yang menghantarnya. Apakah masalahnya?';
  }

  @override
  String get reportScam => 'Meminta wang, kod atau butiran bank';

  @override
  String get reportRude => 'Kasar atau menyakitkan hati';

  @override
  String get reportUnwanted => 'Tidak diingini atau terlalu banyak mesej';

  @override
  String get reportOther => 'Perkara lain';

  @override
  String get reportNote =>
      'Ada apa-apa lagi untuk diberitahu? (boleh dibiarkan kosong)';

  @override
  String get reportSend => 'Hantar laporan';

  @override
  String get reportPick => 'Sila pilih apakah masalahnya.';

  @override
  String get reportSent =>
      'Terima kasih. Laporan anda telah dihantar kepada pasukan Babushka.';

  @override
  String get groupsTitle => 'Kumpulan';

  @override
  String get groupsHint =>
      'Berbual dengan ahli lain tentang perkara yang anda suka';

  @override
  String get groupsIntro =>
      'Kumpulan adalah untuk ahli Babushka berbual tentang perkara yang mereka suka. Semua orang dalam kumpulan boleh membaca apa yang anda tulis.';

  @override
  String get groupsSafety =>
      'Jangan sekali-kali kongsi kod, kata laluan atau butiran bank dalam kumpulan. Jika seseorang meminta, laporkan mesej itu.';

  @override
  String get groupsNone => 'Belum ada kumpulan.';

  @override
  String groupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ahli',
      one: '1 ahli',
      zero: 'Belum ada ahli',
    );
    return '$_temp0';
  }

  @override
  String get groupJoin => 'Sertai kumpulan ini';

  @override
  String get groupJoined => 'Anda dalam kumpulan ini';

  @override
  String get groupLeave => 'Tinggalkan kumpulan ini';

  @override
  String groupLeaveTitle(String name) {
    return 'Tinggalkan $name?';
  }

  @override
  String get groupLeaveBody =>
      'Anda boleh menyertai semula pada bila-bila masa.';

  @override
  String get groupLeaveAction => 'Tinggalkan';

  @override
  String get groupWriteHint => 'Tulis kepada kumpulan';

  @override
  String get blockedPeople => 'Orang yang anda sekat';

  @override
  String get blockedPeopleHint =>
      'Lihat siapa yang anda sekat, atau nyahsekat seseorang';

  @override
  String get blockedNone => 'Anda belum menyekat sesiapa.';

  @override
  String blockedSince(String date) {
    return 'Disekat pada $date';
  }

  @override
  String get unblock => 'Nyahsekat';

  @override
  String unblockDone(String name) {
    return '$name telah dinyahsekat.';
  }

  @override
  String nudgeMessage(String name) {
    return 'Hantar mesej kepada $name';
  }

  @override
  String nudgeDraft(String name) {
    return 'Hai $name, saya teringat kepada awak.';
  }

  @override
  String get storyReply => 'Balas dalam Sembang keluarga';

  @override
  String storyReplyDraft(String title) {
    return 'Tentang kisah anda “$title”: ';
  }

  @override
  String get errChatBlocked =>
      'Mesej ini tidak boleh dihantar, kerana salah seorang daripada anda telah menyekat yang lain, atau anda tidak boleh menulis dalam kumpulan lagi.';

  @override
  String get errTooManyMessages =>
      'Anda telah menghantar banyak mesej dalam satu minit. Sila tunggu sebentar, kemudian cuba lagi.';

  @override
  String get errMessageInvalid =>
      'Mesej boleh mempunyai sehingga 1,000 huruf. Sila pendekkan.';

  @override
  String get errChatNotAllowed =>
      'Anda hanya boleh menghantar mesej kepada keluarga yang dipautkan dengan anda, dan kepada kawan.';

  @override
  String get modEmpty => 'Tiada laporan buat masa ini.';

  @override
  String modOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count laporan menunggu',
      one: '1 laporan menunggu',
      zero: 'Tiada yang menunggu',
    );
    return '$_temp0';
  }

  @override
  String modReportedBy(String name) {
    return 'Dilaporkan oleh $name';
  }

  @override
  String modAbout(String name) {
    return 'Dihantar oleh $name';
  }

  @override
  String modInGroup(String group) {
    return 'Dalam kumpulan $group';
  }

  @override
  String get modInFamily => 'Dalam sembang keluarga';

  @override
  String modTheirWords(String note) {
    return 'Nota pelapor: $note';
  }

  @override
  String get modAlreadyRemoved => 'Mesej ini sudah dibuang.';

  @override
  String get modRemove => 'Buang mesej';

  @override
  String get modBan => 'Buang dan halang mereka menulis dalam kumpulan';

  @override
  String get modDismiss => 'Tolak, tiada masalah';

  @override
  String get modHandledRemoved => 'Selesai: mesej dibuang';

  @override
  String get modHandledBanned =>
      'Selesai: dibuang, dan dihalang menulis dalam kumpulan';

  @override
  String get modHandledDismissed => 'Selesai: ditolak';

  @override
  String get modWaiting => 'Menunggu keputusan';

  @override
  String get groupMissing => 'Kumpulan ini tidak lagi tersedia.';

  @override
  String get groupsSeeAll => 'Lihat semua kumpulan';

  @override
  String get inboxIntro =>
      'Hanya anda dan orang itu boleh membaca sembang anda.';

  @override
  String get inboxFamily => 'Keluarga';

  @override
  String get inboxFriends => 'Kawan';

  @override
  String get inboxNoFriends =>
      'Belum ada kawan. Anda boleh meminta seseorang yang anda kenali dalam kumpulan, atau guna nombor telefon mereka.';

  @override
  String get friendsTitle => 'Kawan & permintaan';

  @override
  String get friendsCardHint => 'Tambah kawan dan jawab permintaan';

  @override
  String friendsAsking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang meminta menjadi kawan anda',
      one: '1 orang meminta menjadi kawan anda',
    );
    return '$_temp0';
  }

  @override
  String friendsIncomingHeader(int count) {
    return 'Meminta menjadi kawan anda ($count)';
  }

  @override
  String get friendsNoIncoming => 'Tiada permintaan buat masa ini.';

  @override
  String friendsListHeader(int count) {
    return 'Kawan anda ($count)';
  }

  @override
  String get friendsNoFriends =>
      'Belum ada kawan. Minta seseorang melalui nombor telefon di bawah, atau daripada kumpulan.';

  @override
  String friendsOutgoingHeader(int count) {
    return 'Menunggu jawapan ($count)';
  }

  @override
  String get friendsNoOutgoing => 'Anda tidak menunggu sebarang jawapan.';

  @override
  String friendsShared(String group) {
    return 'Anda berdua dalam $group';
  }

  @override
  String get friendsSafety =>
      'Terima hanya orang yang anda kenali, atau pernah berbual dalam kumpulan. Jangan sekali-kali menghantar wang atau kod kepada kawan baharu.';

  @override
  String get friendAccept => 'Terima';

  @override
  String get friendDecline => 'Tolak';

  @override
  String friendDeclineTitle(String name) {
    return 'Tolak permintaan $name?';
  }

  @override
  String friendDeclineBody(String name) {
    return '$name tidak akan diberitahu.';
  }

  @override
  String get friendMessage => 'Hantar mesej';

  @override
  String get friendMore => 'Lagi';

  @override
  String get friendRemove => 'Buang kawan';

  @override
  String friendRemoveTitle(String name) {
    return 'Buang $name sebagai kawan?';
  }

  @override
  String get friendRemoveBody =>
      'Anda tidak lagi boleh berbalas mesej. Anda masih boleh membaca sembang lama.';

  @override
  String friendReport(String name) {
    return 'Laporkan $name';
  }

  @override
  String get friendCancel => 'Batalkan permintaan';

  @override
  String get friendAddHeader => 'Tambah kawan';

  @override
  String get friendAddBody =>
      'Taip nombor telefon penuh kawan anda. Anda juga boleh meminta seseorang dalam kumpulan: ketik mesej mereka, kemudian Tambah kawan.';

  @override
  String get friendPhoneLabel => 'Nombor telefon mereka';

  @override
  String get friendSend => 'Hantar permintaan';

  @override
  String get friendPhoneEmpty => 'Taip nombor telefon dahulu.';

  @override
  String friendSentTo(String name) {
    return 'Permintaan dihantar kepada $name. Anda boleh bersembang selepas mereka menerima.';
  }

  @override
  String get friendSentPhone =>
      'Permintaan dihantar. Anda boleh bersembang selepas mereka menerima.';

  @override
  String friendNowFriends(String name) {
    return 'Anda dan $name kini berkawan.';
  }

  @override
  String get friendNowFriendsPhone =>
      'Anda kini berkawan. Anda akan menemui mereka di bawah Kawan anda.';

  @override
  String get friendRefusedPhone =>
      'Kami tidak dapat menghantar permintaan ke nombor ini.';

  @override
  String friendRefused(String name) {
    return 'Kami tidak dapat menghantar permintaan kepada $name.';
  }

  @override
  String get friendWhoHeader =>
      'Siapa boleh menghantar permintaan kawan kepada anda';

  @override
  String get friendWhoPhone =>
      'Orang dalam kumpulan saya dan orang yang ada nombor saya';

  @override
  String get friendWhoGroups => 'Hanya orang dalam kumpulan saya';

  @override
  String get errTooManyFriendRequests =>
      'Anda telah menghantar 10 permintaan kawan hari ini. Sila cuba lagi esok.';

  @override
  String groupAddFriend(String name) {
    return 'Tambah $name sebagai kawan';
  }

  @override
  String groupFriendAsked(String name) {
    return 'Anda telah meminta $name menjadi kawan';
  }

  @override
  String chatTyping(String name) {
    return '$name sedang menaip…';
  }

  @override
  String get chatStatusSent => 'Dihantar';

  @override
  String get chatStatusDelivered => 'Sampai';

  @override
  String chatStatusSeen(String time) {
    return 'Dibaca $time';
  }

  @override
  String get chatCantSendFriend =>
      'Anda tidak lagi berkawan, jadi anda tidak boleh menghantar mesej di sini. Anda masih boleh membacanya.';

  @override
  String get errPaused =>
      'Akaun anda dijeda untuk kumpulan, rakan dan rakan AI. Sembang keluarga, SOS dan ubat anda masih berfungsi.';

  @override
  String get errContentInvalid =>
      'Ada yang melanggar peraturan: bahasa Inggeris diperlukan, sesetengah teks mungkin terlalu panjang, atau soalan tiada jawapan yang betul.';

  @override
  String get errMalayMissing =>
      'Teks Bahasa Melayu tiada, jadi kursus ini tidak boleh diterbitkan. Tambah teks Bahasa Melayu yang disenaraikan, kemudian cuba lagi.';

  @override
  String get errNotOnSelf =>
      'Anda tidak boleh melakukan ini pada akaun anda sendiri. Minta admin lain.';

  @override
  String get errLastAdmin =>
      'Ini admin yang terakhir. Jadikan orang lain admin dahulu.';

  @override
  String get errHasLinks =>
      'Orang ini dipautkan kepada keluarga atau mempunyai rakan, jadi peranannya tidak boleh diubah.';

  @override
  String get errInUse =>
      'Orang ramai telah memulakannya, jadi ia tidak boleh dipadam. Nyahterbitkan sahaja.';

  @override
  String get errReasonInvalid => 'Tulis sebab antara 5 hingga 300 aksara.';

  @override
  String get aiPaused =>
      'Akaun anda dijeda, jadi rakan AI dan penyemak penipuan ditutup buat masa ini. Sembang keluarga, SOS dan ubat anda masih berfungsi.';

  @override
  String get pausedTitle => 'Akaun anda dijeda';

  @override
  String get pausedBody =>
      'Sembang keluarga, SOS, daftar masuk dan ubat anda masih berfungsi. Kumpulan, rakan dan rakan AI ditutup buat masa ini. Tanya pasukan Babushka sebabnya.';

  @override
  String get chatCantSendPaused =>
      'Akaun anda dijeda, jadi anda tidak boleh menulis di sini buat masa ini. Anda masih boleh membaca. Sembang keluarga anda masih berfungsi.';

  @override
  String get chatClosedForNow =>
      'Sembang ini ditutup buat masa ini. Anda masih boleh membacanya.';

  @override
  String get adminAudit => 'Log audit';

  @override
  String get adminDashboardIntro =>
      'Cara Babushka digunakan, daripada rekod sebenar. Jumlah sahaja: tiada sesiapa dinamakan.';

  @override
  String get adminUsersIntro =>
      'Cari akaun, lihat siapa yang dipautkan, dan jeda atau ubah peranannya.';

  @override
  String get adminCoursesIntro =>
      'Tulis dan terjemah kursus, pelajaran dan kuiz, dan terbitkannya.';

  @override
  String get adminModerationIntro =>
      'Mesej yang dilaporkan, dan orang yang dihalang menulis dalam kumpulan. Sembang rakan AI adalah peribadi dan tidak pernah ditunjukkan di sini.';

  @override
  String get adminAuditIntro =>
      'Apa yang telah dilakukan oleh admin dan aplikasi, terbaru dahulu. Tiada sesiapa boleh mengubahnya.';

  @override
  String get adminActionFailed => 'Itu tidak berjaya';

  @override
  String get adminClose => 'Tutup';

  @override
  String get adminReason => 'Sebab';

  @override
  String get adminReasonHelp =>
      '5 hingga 300 aksara. Disimpan dalam log audit.';

  @override
  String adminReasonWas(String reason) {
    return 'Sebab: $reason';
  }

  @override
  String get adminFewerThan5 => 'kurang daripada 5';

  @override
  String get adminFewerThan5People => 'kurang daripada 5 orang';

  @override
  String adminPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang',
      one: '1 orang',
    );
    return '$_temp0';
  }

  @override
  String get adminRoleSenior => 'Warga emas';

  @override
  String get adminRoleCaregiver => 'Ahli keluarga';

  @override
  String get adminRoleAdmin => 'Admin';

  @override
  String get adminRoleSeniors => 'warga emas';

  @override
  String get adminRoleCaregivers => 'ahli keluarga';

  @override
  String get adminRoleAdmins => 'admin';

  @override
  String get adminStatusActive => 'Aktif';

  @override
  String get adminStatusPaused => 'Dijeda';

  @override
  String get adminSomeone => 'seseorang';

  @override
  String get adminNone => 'Tiada';

  @override
  String get adminNever => 'Tidak pernah';

  @override
  String get adminNoName => '(tiada nama)';

  @override
  String get adminOpen => 'Buka';

  @override
  String get adminEdit => 'Sunting';

  @override
  String get adminDelete => 'Padam';

  @override
  String get adminSave => 'Simpan';

  @override
  String get adminSaved => 'Disimpan';

  @override
  String get adminUnsaved => 'Belum disimpan';

  @override
  String get adminDraft => 'Draf';

  @override
  String get adminPublished => 'Diterbitkan';

  @override
  String adminWorkedOut(String time) {
    return 'Dikira pada $time';
  }

  @override
  String get adminRefresh => 'Muat semula';

  @override
  String get adminPeopleTitle => 'Pengguna';

  @override
  String adminPausedCount(String count) {
    return '$count dijeda';
  }

  @override
  String get adminActive7d => 'Aktif dalam 7 hari lalu';

  @override
  String get adminLessons30d => 'Pelajaran selesai dalam 30 hari lalu';

  @override
  String get adminOpenReports => 'Laporan menunggu';

  @override
  String get adminNothingToReview => 'Tiada apa untuk disemak';

  @override
  String get adminSeeModeration => 'Lihat Moderasi';

  @override
  String adminMoreThanLastWeek(int count) {
    return '$count lebih daripada 7 hari sebelumnya';
  }

  @override
  String adminFewerThanLastWeek(int count) {
    return '$count kurang daripada 7 hari sebelumnya';
  }

  @override
  String get adminSameAsLastWeek => 'Sama seperti 7 hari sebelumnya';

  @override
  String adminMoreThanLastMonth(int count) {
    return '$count lebih daripada 30 hari sebelumnya';
  }

  @override
  String adminFewerThanLastMonth(int count) {
    return '$count kurang daripada 30 hari sebelumnya';
  }

  @override
  String get adminSameAsLastMonth => 'Sama seperti 30 hari sebelumnya';

  @override
  String get adminActiveChartTitle => 'Pengguna aktif setiap minggu';

  @override
  String adminWeekReading(String week, String people) {
    return 'Minggu $week: $people';
  }

  @override
  String get adminNoData => 'Belum ada angka';

  @override
  String get adminChartKeyCount => 'Bilangan orang';

  @override
  String get adminChartKeyHidden =>
      '1 hingga 4 orang (bilangan tepat disembunyikan)';

  @override
  String get adminActiveMeaning =>
      'Aktif bermaksud mereka melakukan sesuatu yang direkodkan oleh aplikasi: mengambil ubat, mendaftar masuk, menamatkan pelajaran, menghantar mesej, menggunakan rakan AI atau menekan SOS. Membuka aplikasi tidak direkodkan.';

  @override
  String get adminShowNumbers => 'Tunjukkan angka';

  @override
  String get adminWeekOf => 'Minggu';

  @override
  String get adminPeople => 'Orang';

  @override
  String get adminCoursesTitle => 'Kursus';

  @override
  String get adminNoCourses => 'Belum ada kursus.';

  @override
  String adminStarted(String count) {
    return 'Dimulakan: $count';
  }

  @override
  String adminFinished(String count) {
    return 'Selesai: $count';
  }

  @override
  String adminAverageScore(int score) {
    return 'Purata markah kuiz: $score%';
  }

  @override
  String get adminScoreHidden => 'Purata markah kuiz: perlu 5 keputusan';

  @override
  String get adminCoursesNote =>
      'Dimulakan dan selesai mengira orang. Kursus dengan kurang daripada 5 keputusan kuiz tidak menunjukkan purata.';

  @override
  String get adminSafetyTitle => 'Keselamatan, 30 hari lalu';

  @override
  String get adminSafetySos => 'SOS ditekan';

  @override
  String get adminSafetyCheckins => 'Daftar masuk “Saya OK”';

  @override
  String get adminSafetyDosesTaken => 'Dos ubat diambil';

  @override
  String get adminSafetyDosesMissed => 'Dos ubat tertinggal';

  @override
  String get adminSafetyZoneExits => 'Keluar dari zon selamat';

  @override
  String get adminSafetySupport => 'Amaran sokongan rakan AI';

  @override
  String get adminSafetyNote =>
      'Jumlah sahaja. Siapa orangnya kekal dengan keluarga mereka.';

  @override
  String get adminCommunityTitle => 'Komuniti, 30 hari lalu';

  @override
  String get adminCommunityGroup => 'Mesej dalam kumpulan';

  @override
  String get adminCommunityPrivate => 'Mesej dalam sembang peribadi';

  @override
  String get adminCommunityFriends => 'Persahabatan baharu';

  @override
  String get adminCommunityOpened => 'Laporan dibuat';

  @override
  String get adminCommunityClosed => 'Laporan diselesaikan';

  @override
  String get adminCommunityNote => 'Mesej dikira, tidak pernah dibaca.';

  @override
  String get adminPrivacyNote =>
      'Jumlah dari 1 hingga 4 ditunjukkan sebagai “kurang daripada 5”, supaya nombor kecil tidak menunjuk kepada seorang.';

  @override
  String get adminSearchLabel => 'Nama, e-mel atau telefon';

  @override
  String get adminSearchHelp =>
      'Sebahagian nama atau e-mel, atau sekurang-kurangnya 3 digit nombor telefon';

  @override
  String get adminAllRoles => 'Semua';

  @override
  String get adminPausedOnly => 'Dijeda sahaja';

  @override
  String adminPeopleFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orang ditemui',
      one: '1 orang ditemui',
      zero: 'Tiada sesiapa ditemui',
    );
    return '$_temp0';
  }

  @override
  String get adminFirst200 =>
      'Menunjukkan 200 yang pertama. Cari untuk mengecilkannya.';

  @override
  String adminJoined(String date) {
    return 'Menyertai $date';
  }

  @override
  String get adminPersonTitle => 'Orang';

  @override
  String get adminPausedTitle => 'Dijeda';

  @override
  String get adminPausedBody =>
      'Mereka tidak boleh menulis dalam kumpulan, berkawan atau menggunakan rakan AI. SOS, daftar masuk, ubat dan sembang keluarga masih berfungsi.';

  @override
  String adminPausedSince(String time, String name) {
    return 'Sejak $time, oleh $name.';
  }

  @override
  String get adminDetails => 'Butiran';

  @override
  String get adminPhone => 'Telefon';

  @override
  String get adminEmail => 'E-mel';

  @override
  String get adminLanguage => 'Bahasa';

  @override
  String get adminJoinedLabel => 'Menyertai';

  @override
  String get adminLastSignIn => 'Log masuk terakhir';

  @override
  String get adminActions => 'Apa yang boleh anda lakukan';

  @override
  String get adminThisIsYou =>
      'Ini akaun anda sendiri. Admin lain mesti membuat perubahan ini.';

  @override
  String get adminSuspend => 'Jeda akaun';

  @override
  String get adminLift => 'Tamatkan jeda';

  @override
  String adminSuspendTitle(String name) {
    return 'Jeda akaun $name?';
  }

  @override
  String get adminSuspendBody =>
      'Mereka tidak akan dapat menulis dalam kumpulan, berkawan atau menggunakan rakan AI. SOS, daftar masuk, ubat dan sembang keluarga terus berfungsi. Mereka diberitahu akaun mereka dijeda, tetapi bukan sebab anda.';

  @override
  String adminLiftTitle(String name) {
    return 'Tamatkan jeda akaun $name?';
  }

  @override
  String get adminLiftBody =>
      'Kumpulan, rakan dan rakan AI dibuka semula untuk mereka.';

  @override
  String get adminMakeAdmin => 'Jadikan admin';

  @override
  String adminMakeAdminTitle(String name) {
    return 'Jadikan $name admin?';
  }

  @override
  String get adminMakeAdminBody =>
      'Mereka akan melihat konsol ini: statistik, akaun, kursus, laporan dan log audit. Lakukan ini hanya untuk ahli pasukan Babushka.';

  @override
  String get adminRemoveAdmin => 'Buang admin';

  @override
  String adminRemoveAdminTitle(String name) {
    return 'Buang $name sebagai admin?';
  }

  @override
  String get adminRemoveAdminBody =>
      'Mereka kehilangan konsol dan menjadi akaun ahli keluarga.';

  @override
  String get adminToCaregiver => 'Tukar kepada ahli keluarga';

  @override
  String adminToCaregiverTitle(String name) {
    return 'Tukar $name kepada akaun ahli keluarga?';
  }

  @override
  String get adminToSenior => 'Tukar kepada warga emas';

  @override
  String adminToSeniorTitle(String name) {
    return 'Tukar $name kepada akaun warga emas?';
  }

  @override
  String get adminSwitchBody =>
      'Untuk seseorang yang memilih peranan yang salah semasa mendaftar. Skrin utama mereka berubah apabila mereka membuka aplikasi nanti.';

  @override
  String get adminCantSwitch =>
      'Warga emas dan ahli keluarga hanya boleh ditukar sebelum akaun dipautkan kepada keluarga atau mempunyai rakan.';

  @override
  String get adminLinkedTo => 'Dipautkan kepada';

  @override
  String get adminNoLinks => 'Tidak dipautkan kepada sesiapa.';

  @override
  String adminLinkSince(String role, String date) {
    return '$role · sejak $date';
  }

  @override
  String get adminReportsAbout => 'Laporan tentang mereka';

  @override
  String get adminNoReports => 'Tiada laporan.';

  @override
  String adminReportsMade(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mereka telah membuat $count laporan.',
      one: 'Mereka telah membuat 1 laporan.',
      zero: 'Mereka tidak membuat laporan.',
    );
    return '$_temp0';
  }

  @override
  String get adminGroups => 'Kumpulan';

  @override
  String get adminNotBanned => 'Mereka boleh menulis dalam kumpulan.';

  @override
  String adminBannedSince(String date) {
    return 'Dihalang menulis dalam kumpulan sejak $date';
  }

  @override
  String get adminLiftBan => 'Benarkan menulis dalam kumpulan';

  @override
  String adminLiftBanTitle(String name) {
    return 'Benarkan $name menulis dalam kumpulan semula?';
  }

  @override
  String get adminLiftBanBody =>
      'Mereka boleh menghantar mesej dalam kumpulan mereka semula.';

  @override
  String get adminPersonPrivacy =>
      'Kesihatan, lokasi dan sembang tidak ditunjukkan di sini. Ia milik orang itu dan keluarga yang dipilihnya.';

  @override
  String get adminNewCourse => 'Kursus baharu';

  @override
  String get adminEditCourse => 'Sunting kursus';

  @override
  String adminLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pelajaran',
      one: '1 pelajaran',
      zero: 'Tiada pelajaran',
    );
    return '$_temp0';
  }

  @override
  String adminStartedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dimulakan oleh $count orang',
      one: 'Dimulakan oleh 1 orang',
      zero: 'Belum dimulakan',
    );
    return '$_temp0';
  }

  @override
  String adminNeedsMalay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count teks perlu Bahasa Melayu',
      one: '1 teks perlu Bahasa Melayu',
    );
    return '$_temp0';
  }

  @override
  String get adminCatDevice => 'Asas peranti';

  @override
  String get adminCatSafety => 'Keselamatan';

  @override
  String get adminCatCommunication => 'Berhubung';

  @override
  String get adminCatFinance => 'Wang';

  @override
  String get adminCatDaily => 'Kehidupan harian';

  @override
  String get adminCatHealth => 'Kesihatan';

  @override
  String get adminCourseDetails => 'Butiran kursus';

  @override
  String get adminFieldTitle => 'Tajuk';

  @override
  String get adminFieldSummary => 'Ringkasan';

  @override
  String get adminFieldText => 'Teks pelajaran';

  @override
  String get adminFieldQuestion => 'Soalan';

  @override
  String get adminFieldExplanation => 'Mengapa jawapan itu betul (pilihan)';

  @override
  String adminInEnglish(String field) {
    return '$field (Bahasa Inggeris)';
  }

  @override
  String adminInMalay(String field) {
    return '$field (Bahasa Melayu)';
  }

  @override
  String get adminEnglishNeeded => 'Bahasa Inggeris diperlukan';

  @override
  String get adminMalayBeforePublish => 'Diperlukan sebelum diterbitkan';

  @override
  String get adminCategory => 'Topik';

  @override
  String get adminMinutes => 'Minit untuk seluruh kursus';

  @override
  String get adminMinutesRange => '1 hingga 240 minit';

  @override
  String get adminDifficulty => 'Tahap kesukaran';

  @override
  String get adminEasy => 'Mudah';

  @override
  String get adminMedium => 'Sederhana';

  @override
  String get adminHarder => 'Lebih sukar';

  @override
  String get adminIcon => 'Gambar';

  @override
  String get adminIconPhone => 'Telefon';

  @override
  String get adminIconShield => 'Perisai';

  @override
  String get adminIconChat => 'Sembang';

  @override
  String get adminIconBank => 'Bank';

  @override
  String get adminIconTaxi => 'Teksi';

  @override
  String get adminIconBasket => 'Bakul';

  @override
  String get adminIconWalk => 'Berjalan';

  @override
  String get adminIconStar => 'Bintang';

  @override
  String get adminIconBook => 'Buku';

  @override
  String get adminCreateDraft => 'Cipta draf';

  @override
  String get adminPublishing => 'Penerbitan';

  @override
  String get adminSeniorsSeeIt => 'Warga emas boleh melihat kursus ini.';

  @override
  String get adminSeniorsDontSee => 'Ini draf. Warga emas belum melihatnya.';

  @override
  String get adminNeedsALesson =>
      'Tambah sekurang-kurangnya satu pelajaran sebelum menerbitkan.';

  @override
  String get adminMalayMissingTitle => 'Masih perlu Bahasa Melayu';

  @override
  String get adminMissingCourseTitle => 'Tajuk kursus';

  @override
  String get adminMissingCourseSummary => 'Ringkasan kursus';

  @override
  String adminMissingLessonTitle(int n) {
    return 'Pelajaran $n: tajuk';
  }

  @override
  String adminMissingLessonText(int n) {
    return 'Pelajaran $n: teks';
  }

  @override
  String adminMissingQuestion(int n, int q) {
    return 'Pelajaran $n: soalan $q';
  }

  @override
  String get adminPublish => 'Terbitkan';

  @override
  String get adminUnpublish => 'Nyahterbit';

  @override
  String get adminPublishTitle => 'Terbitkan kursus ini?';

  @override
  String get adminPublishBody =>
      'Warga emas akan melihatnya dalam Belajar dengan segera.';

  @override
  String get adminUnpublishTitle => 'Nyahterbit kursus ini?';

  @override
  String get adminUnpublishBody =>
      'Warga emas tidak akan melihatnya dalam Belajar lagi. Kemajuan dan lencana mereka disimpan.';

  @override
  String get adminLessons => 'Pelajaran';

  @override
  String get adminAddLesson => 'Tambah pelajaran';

  @override
  String get adminNoLessons => 'Belum ada pelajaran.';

  @override
  String adminLessonN(int n, String title) {
    return 'Pelajaran $n: $title';
  }

  @override
  String adminQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count soalan',
      one: '1 soalan',
      zero: 'Tiada kuiz',
    );
    return '$_temp0';
  }

  @override
  String get adminStartedByPeople =>
      'Telah dimulakan, jadi tidak boleh dipadam';

  @override
  String get adminMoveUp => 'Naikkan';

  @override
  String get adminMoveDown => 'Turunkan';

  @override
  String adminDeleteLessonTitle(int n) {
    return 'Padam pelajaran $n?';
  }

  @override
  String get adminDeleteLessonBody =>
      'Pelajaran dan kuiznya dipadam. Pelajaran selepasnya dinaikkan. Ini tidak boleh dibatalkan.';

  @override
  String get adminDeleteCourse => 'Padam kursus';

  @override
  String get adminDeleteCourseHelp =>
      'Hanya untuk kursus yang belum dimulakan sesiapa. Jika tidak, nyahterbitkannya.';

  @override
  String get adminDeleteCourseTitle => 'Padam kursus ini?';

  @override
  String get adminDeleteCourseBody =>
      'Kursus, pelajaran, kuiz dan lencananya dipadam. Ini tidak boleh dibatalkan.';

  @override
  String get adminNewLesson => 'Pelajaran baharu';

  @override
  String adminEditLesson(int n) {
    return 'Sunting pelajaran $n';
  }

  @override
  String get adminLessonText => 'Pelajaran';

  @override
  String get adminFormatHelp =>
      'Tinggalkan baris kosong antara perenggan. Mulakan baris dengan “- ” untuk perkara atau “1. ” untuk langkah. Letak **dua bintang** di sekeliling perkataan untuk menebalkannya.';

  @override
  String get adminPreview => 'Pratonton';

  @override
  String get adminPreviewHelp =>
      'Seperti yang dilihat warga emas, pada teks Besar.';

  @override
  String get adminPreviewEmpty => 'Belum ada yang ditulis';

  @override
  String get adminQuiz => 'Kuiz';

  @override
  String get adminNoQuestions =>
      'Tiada soalan. Pelajaran tanpa kuiz berakhir dengan butang Selesai.';

  @override
  String adminQuestionN(int n) {
    return 'Soalan $n';
  }

  @override
  String get adminRemoveQuestion => 'Buang soalan';

  @override
  String get adminAnswersHelp =>
      '2 hingga 5 jawapan. Pilih yang betul dengan butang bulat.';

  @override
  String adminAnswerN(int n) {
    return 'Jawapan $n';
  }

  @override
  String adminAnswerRight(int n) {
    return 'Jawapan $n (jawapan betul)';
  }

  @override
  String adminRightAnswerN(int n) {
    return 'Jawapan $n ialah jawapan yang betul';
  }

  @override
  String get adminRemoveAnswer => 'Buang jawapan ini';

  @override
  String get adminAddAnswer => 'Tambah jawapan';

  @override
  String get adminAddQuestion => 'Tambah soalan';

  @override
  String get adminSaveLesson => 'Simpan pelajaran';

  @override
  String get adminFixMarked =>
      'Betulkan medan yang ditanda merah, kemudian simpan semula.';

  @override
  String get modShowOpen => 'Menunggu';

  @override
  String get modShowDecided => 'Telah diselesaikan';

  @override
  String get modShowAll => 'Semua';

  @override
  String get modNoneOpen =>
      'Tiada apa yang menunggu. Pilih “Telah diselesaikan” untuk melihat laporan lepas.';

  @override
  String get modOpenPerson => 'Buka halaman mereka';

  @override
  String get modBansTitle => 'Dihalang menulis dalam kumpulan';

  @override
  String get modNoBans => 'Tiada sesiapa dihalang menulis dalam kumpulan.';

  @override
  String modBy(String name) {
    return 'oleh $name';
  }

  @override
  String get auditIntro =>
      'Ubat, SOS dan zon selamat tidak ditunjukkan: ia akan mendedahkan kesihatan dan lokasi seseorang.';

  @override
  String get auditWhat => 'Apa yang berlaku';

  @override
  String get auditAnything => 'Apa-apa sahaja';

  @override
  String get auditWho => 'Siapa yang melakukannya';

  @override
  String get auditAnyone => 'Sesiapa sahaja';

  @override
  String get auditAnyDate => 'Mana-mana tarikh';

  @override
  String auditDates(String from, String to) {
    return '$from hingga $to';
  }

  @override
  String get auditClearDates => 'Mana-mana tarikh';

  @override
  String get auditEmpty => 'Tiada yang sepadan.';

  @override
  String get auditNewer => 'Lebih baharu';

  @override
  String get auditOlder => 'Lebih lama';

  @override
  String get auditSystem => 'Aplikasi';

  @override
  String auditSuspended(String name) {
    return 'Menjeda akaun $name';
  }

  @override
  String auditUnsuspended(String name) {
    return 'Menamatkan jeda akaun $name';
  }

  @override
  String auditRoleChanged(String name, String from, String to) {
    return 'Menukar $name daripada $from kepada $to';
  }

  @override
  String auditBanLifted(String name) {
    return 'Membenarkan $name menulis dalam kumpulan semula';
  }

  @override
  String get auditReportRemoved => 'Menyelesaikan laporan: membuang mesej';

  @override
  String get auditReportBanned =>
      'Menyelesaikan laporan: membuangnya dan menghalang penghantar menulis dalam kumpulan';

  @override
  String get auditReportDismissed => 'Menyelesaikan laporan: tiada tindakan';

  @override
  String get auditMessageRemoved => 'Membuang mesej';

  @override
  String auditCourseCreated(String title) {
    return 'Mencipta kursus $title';
  }

  @override
  String auditCourseChanged(String title) {
    return 'Mengubah kursus $title';
  }

  @override
  String auditCoursePublished(String title) {
    return 'Menerbitkan kursus $title';
  }

  @override
  String auditCourseUnpublished(String title) {
    return 'Menyahterbit kursus $title';
  }

  @override
  String auditCourseDeleted(String title) {
    return 'Memadam kursus $title';
  }

  @override
  String auditLessonCreated(String title, String course) {
    return 'Menambah pelajaran $title kepada $course';
  }

  @override
  String auditLessonChanged(String title, String course) {
    return 'Mengubah pelajaran $title dalam $course';
  }

  @override
  String auditLessonDeleted(String title, String course) {
    return 'Memadam pelajaran $title daripada $course';
  }

  @override
  String auditLessonMoved(String title, String course, String from, String to) {
    return 'Mengalihkan pelajaran $title dalam $course dari $from ke $to';
  }

  @override
  String auditLinked(String name) {
    return 'Dipautkan dengan $name';
  }

  @override
  String auditLinkRemoved(String name) {
    return 'Membuang pautan keluarga dengan $name';
  }

  @override
  String get auditLinkChanged => 'Mengubah apa yang boleh dilihat keluarga';

  @override
  String get auditKindSuspended => 'Akaun dijeda';

  @override
  String get auditKindUnsuspended => 'Jeda ditamatkan';

  @override
  String get auditKindRole => 'Peranan ditukar';

  @override
  String get auditKindBanLifted => 'Larangan kumpulan ditamatkan';

  @override
  String get auditKindReport => 'Laporan diselesaikan';

  @override
  String get auditKindMessage => 'Mesej dibuang';

  @override
  String get auditKindCourseCreated => 'Kursus dicipta';

  @override
  String get auditKindCourseChanged => 'Kursus diubah';

  @override
  String get auditKindCourseDeleted => 'Kursus dipadam';

  @override
  String get auditKindCoursePublished => 'Kursus diterbitkan';

  @override
  String get auditKindCourseUnpublished => 'Kursus dinyahterbit';

  @override
  String get auditKindLessonCreated => 'Pelajaran ditambah';

  @override
  String get auditKindLessonChanged => 'Pelajaran diubah';

  @override
  String get auditKindLessonDeleted => 'Pelajaran dipadam';

  @override
  String get auditKindLessonMoved => 'Pelajaran dialihkan';

  @override
  String get auditKindPairing => 'Keluarga dipautkan';

  @override
  String get auditKindLink => 'Pautan keluarga diubah';

  @override
  String get adminFilterSeniors => 'Warga emas';

  @override
  String get adminFilterCaregivers => 'Ahli keluarga';

  @override
  String get adminFilterAdmins => 'Admin';

  @override
  String get adminStartedByFew => 'Dimulakan oleh kurang daripada 5 orang';
}
