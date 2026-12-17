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

  /// The best recognition language for each app language, most preferred
  /// first. Malaysian English understands local names and words best.
  static const _preferred = {
    'en': ['en_MY', 'en_GB', 'en_US', 'en'],
    'ms': ['ms_MY', 'ms'],
  };

  void _finish() {
    final done = _onDone;
    _onDone = null;
    done?.call(_problem);
  }

  void _onError(SpeechRecognitionError e) {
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

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus) _finish();
  }

  /// The phone's locale id for [languageCode], or null when it has none.
  Future<String?> _localeFor(String languageCode) async {
    final have = [
      for (final l in await _speech.locales())
        l.localeId.replaceAll('-', '_').toLowerCase(),
    ];
    for (final want in _preferred[languageCode] ?? [languageCode]) {
      final w = want.toLowerCase();
      for (final id in have) {
        if (id == w || id.startsWith('${w}_')) return id;
      }
    }
    return null;
  }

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
      final locale = await _localeFor(languageCode);
      if (locale == null) {
        onDone(ListenProblem.unavailable);
        return;
      }
      _onDone = onDone;
      await _speech.listen(
        onResult: (SpeechRecognitionResult r) => onWords(r.recognizedWords),
        listenOptions: SpeechListenOptions(
          localeId: locale,
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: true,
          // Older people often pause to think: wait a while before stopping.
          pauseFor: const Duration(seconds: 6),
          listenFor: const Duration(minutes: 2),
        ),
      );
    } catch (_) {
      _onDone = null;
      onDone(ListenProblem.failed);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _speech.stop();
    } finally {
      // Some engines do not report "done" after a stop; end it here as well.
      _finish();
    }
  }
}
