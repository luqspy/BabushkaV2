import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Why listening could not start or stopped early, in terms the screen can
/// explain.
enum ListenProblem {
  /// The senior refused the microphone (or it is turned off for the app).
  noPermission,

  /// The phone has no speech recognition, or none for this language.
  unavailable,

  /// Nothing was heard.
  noSpeech,

  /// Anything else (no network for the recognition service, a busy engine).
  failed,
}

/// Turns speech into text with the phone's own speech recognition (Android's
/// recognition service, Apple's speech recognition, the browser's Web Speech
/// API). The words appear in the message box; nothing is sent until the
/// senior taps Send. Behind an interface so tests use a fake.
abstract interface class SpeechListener {
  /// Starts listening in [languageCode] ('en' or 'ms'). [onWords] gets the
  /// words heard so far each time they change; [onDone] is called once, when
  /// listening ends (after [stop], a long pause, or a problem).
  Future<void> start({
    required String languageCode,
    required void Function(String words) onWords,
    required void Function(ListenProblem? problem) onDone,
  });

  Future<void> stop();
}

final speechListenerProvider = Provider<SpeechListener>(
  (ref) => PhoneSpeechListener(),
);

class PhoneSpeechListener implements SpeechListener {
  final _speech = SpeechToText();
  bool _ready = false;
  void Function(ListenProblem?)? _onDone;
  ListenProblem? _problem;

  /// Set while listening with a named language: if the phone then says that
  /// language is unavailable, listening starts again in the phone's default
  /// language instead of giving up.
  Future<void> Function()? _tryDefault;
  bool _switching = false;

  /// The best recognition language for each app language, most preferred
  /// first. Malaysian English understands local names and words best.
  static const _preferred = {
    'en': ['en_MY', 'en_GB', 'en_US', 'en'],
    'ms': ['ms_MY', 'ms'],
  };

  void _finish() {
    _tryDefault = null;
    final done = _onDone;
    _onDone = null;
    done?.call(_problem);
  }

  void _onError(SpeechRecognitionError e) {
    final retry = _tryDefault;
    if (retry != null && _languageErrors.contains(e.errorMsg)) {
      _tryDefault = null;
      _switching = true;
      retry().whenComplete(() => _switching = false);
      return;
    }
    _problem = switch (e.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => ListenProblem.noSpeech,
      'error_permission' ||
      'error_insufficient_permissions' => ListenProblem.noPermission,
      'error_language_not_supported' ||
      'error_language_unavailable' => ListenProblem.unavailable,
      _ => ListenProblem.failed,
    };
    if (e.permanent) _finish();
  }

  static const _languageErrors = {
    'error_language_not_supported',
    'error_language_unavailable',
  };

  void _onStatus(String status) {
    // The first attempt ending is not the end while the default is starting.
    if (status == SpeechToText.doneStatus && !_switching) _finish();
  }

  /// The phone's own id for [languageCode] (exactly as the phone wrote it,
  /// e.g. `ms_MY` or `ms-MY`), or null when its list does not show one.
  ///
  /// Many phones (Android 13 and later, emulators, desktops) give an empty or
  /// partial list even though they can recognise the language, so null does
  /// not mean "cannot": see [listenLocales] (Sprint 5.6).
  Future<String?> _localeFor(String languageCode) async {
    List<LocaleName> have;
    try {
      have = await _speech.locales();
    } catch (_) {
      return null;
    }
    return pickLocale(languageCode, [for (final l in have) l.localeId]);
  }

  /// The best of [available] for [languageCode], keeping the phone's own
  /// spelling of the id. Visible for tests.
  static String? pickLocale(String languageCode, List<String> available) {
    String key(String id) => id.replaceAll('-', '_').toLowerCase();
    for (final want in _preferred[languageCode] ?? [languageCode]) {
      final w = key(want);
      for (final id in available) {
        final k = key(id);
        if (k == w || k.startsWith('${w}_')) return id;
      }
    }
    return null;
  }

  /// The ids to try, in order: the one the phone listed; otherwise the usual
  /// id for the language, then the phone's default language (null).
  static List<String?> listenLocales(String languageCode, String? listed) => [
    if (listed != null) listed else _preferred[languageCode]!.first,
    null,
  ];

  @override
  Future<void> start({
    required String languageCode,
    required void Function(String words) onWords,
    required void Function(ListenProblem? problem) onDone,
  }) async {
    _problem = null;
    try {
      if (!_ready) {
        // Asks for the microphone the first time.
        _ready = await _speech.initialize(
          onError: _onError,
          onStatus: _onStatus,
        );
        if (!_ready) {
          final denied = !await _speech.hasPermission;
          onDone(
            denied ? ListenProblem.noPermission : ListenProblem.unavailable,
          );
          return;
        }
      }
      final listed = await _localeFor(languageCode);
      _onDone = onDone;
      final tries = listenLocales(languageCode, listed);
      for (final (i, locale) in tries.indexed) {
        try {
          _tryDefault = locale == null
              ? null
              : () => _listen(null, onWords).catchError((Object _) {
                  _problem = ListenProblem.unavailable;
                  _finish();
                });
          await _listen(locale, onWords);
          return;
        } catch (_) {
          // This id was refused: try the next (finally the phone's default).
          if (i == tries.length - 1) break;
        }
      }
      _tryDefault = null;
      _onDone = null;
      onDone(ListenProblem.unavailable);
    } catch (_) {
      _onDone = null;
      onDone(ListenProblem.failed);
    }
  }

  Future<void> _listen(String? locale, void Function(String) onWords) =>
      _speech.listen(
        onResult: (SpeechRecognitionResult r) => onWords(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          localeId: locale,
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          // Older people often pause to think: wait before stopping.
          pauseFor: const Duration(seconds: 6),
          listenFor: const Duration(minutes: 2),
        ),
      );

  @override
  Future<void> stop() async {
    _tryDefault = null;
    try {
      await _speech.stop();
    } finally {
      // Some engines do not report "done" after a stop; end it here as well.
      _finish();
    }
  }
}
