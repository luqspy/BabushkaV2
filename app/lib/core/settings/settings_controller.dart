import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Text-size steps offered to seniors. Applied on top of the OS setting.
enum TextSize {
  normal(1.0),
  large(1.2),
  extraLarge(1.4);

  const TextSize(this.scale);
  final double scale;
}

@immutable
class AppSettings {
  const AppSettings({
    this.locale = const Locale('en'),
    this.textSize = TextSize.normal,
    this.highContrast = false,
    this.readRepliesAloud = false,
  });

  final Locale locale;
  final TextSize textSize;
  final bool highContrast;

  /// The AI friend reads each new reply aloud by itself (Sprint 5.5), so a
  /// whole conversation can be spoken.
  final bool readRepliesAloud;

  AppSettings copyWith({
    Locale? locale,
    TextSize? textSize,
    bool? highContrast,
    bool? readRepliesAloud,
  }) => AppSettings(
    locale: locale ?? this.locale,
    textSize: textSize ?? this.textSize,
    highContrast: highContrast ?? this.highContrast,
    readRepliesAloud: readRepliesAloud ?? this.readRepliesAloud,
  );
}

/// Overridden in `main()` with a real instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  static const _kLocale = 'settings.locale';
  static const _kTextSize = 'settings.textSize';
  static const _kHighContrast = 'settings.highContrast';
  static const _kReadRepliesAloud = 'settings.readRepliesAloud';

  static const supportedLocales = [Locale('en'), Locale('ms')];

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final code = _prefs.getString(_kLocale);
    final sizeName = _prefs.getString(_kTextSize);
    return AppSettings(
      locale: supportedLocales.firstWhere(
        (l) => l.languageCode == code,
        orElse: () => supportedLocales.first,
      ),
      textSize: TextSize.values.firstWhere(
        (t) => t.name == sizeName,
        orElse: () => TextSize.normal,
      ),
      highContrast: _prefs.getBool(_kHighContrast) ?? false,
      readRepliesAloud: _prefs.getBool(_kReadRepliesAloud) ?? false,
    );
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _prefs.setString(_kLocale, locale.languageCode);
  }

  Future<void> setTextSize(TextSize size) async {
    state = state.copyWith(textSize: size);
    await _prefs.setString(_kTextSize, size.name);
  }

  Future<void> setHighContrast(bool value) async {
    state = state.copyWith(highContrast: value);
    await _prefs.setBool(_kHighContrast, value);
  }

  Future<void> setReadRepliesAloud(bool value) async {
    state = state.copyWith(readRepliesAloud: value);
    await _prefs.setBool(_kReadRepliesAloud, value);
  }
}
