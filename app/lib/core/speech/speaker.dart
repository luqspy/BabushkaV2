import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud with the phone's own voices (Android and iOS text to
/// speech, the browser's speech synthesis on the web). Nothing is sent to a
/// server and nothing costs money. Behind an interface so tests use a fake.
abstract interface class Speaker {
  /// Whether this phone has a voice for [languageCode] ('en' or 'ms').
  /// Many phones have no Bahasa Melayu voice, so the app asks first and
  /// says so instead of reading Malay text with an English voice.
  Future<bool> canSpeak(String languageCode);

  /// Reads [text] in [languageCode]. Completes when it has been read.
  /// After [stop] it may never complete, so callers must not wait on it to
  /// clean up.
  Future<void> speak(String text, {required String languageCode});

  Future<void> stop();
}

final speakerProvider = Provider<Speaker>((ref) => TtsSpeaker());

class TtsSpeaker implements Speaker {
  final _tts = FlutterTts();
  String? _language;
  bool _ready = false;

  /// The best voice for each app language, most preferred first.
  static const _preferred = {
    'en': ['en-GB', 'en-US', 'en'],
    'ms': ['ms-MY', 'ms'],
  };

  Future<void> _setUp() async {
    if (_ready) return;
    _ready = true;
    await _tts.awaitSpeakCompletion(true);
    // A little slower than normal (G18). The scales differ: 0.5 is normal on
    // Android and iOS, 1.0 in browsers.
    await _tts.setSpeechRate(kIsWeb ? 0.85 : 0.42);
  }

  /// The phone's language tag to use for [languageCode], or null.
  Future<String?> _voiceFor(String languageCode) async {
    var available = await _languages();
    // Browsers load their voices a moment after the page opens; asking too
    // early finds none. Wait up to about two seconds before saying so.
    for (var i = 0; kIsWeb && available.isEmpty && i < 8; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      available = await _languages();
    }
    for (final want in _preferred[languageCode] ?? [languageCode]) {
      final w = want.toLowerCase();
      for (final have in available) {
        if (have == w || have.startsWith('$w-')) return have;
      }
    }
    return null;
  }

  Future<List<String>> _languages() async => [
    for (final l in (await _tts.getLanguages) as List? ?? const [])
      l.toString().replaceAll('_', '-').toLowerCase(),
  ];

  @override
  Future<bool> canSpeak(String languageCode) async {
    try {
      await _setUp();
      return await _voiceFor(languageCode) != null;
    } catch (_) {
      // No speech engine at all (some browsers, phones without one).
      return false;
    }
  }

  @override
  Future<void> speak(String text, {required String languageCode}) async {
    await _setUp();
    if (_language != languageCode) {
      final voice = await _voiceFor(languageCode);
      if (voice == null) return;
      await _tts.setLanguage(voice);
      _language = languageCode;
    }
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}
