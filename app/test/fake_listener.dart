import 'package:babushka/core/speech/listener.dart';

/// Stands in for the phone's speech recognition. [say] delivers words as if
/// heard; [finish] ends listening. [problem] makes the next start fail.
class FakeListener implements SpeechListener {
  ListenProblem? problem;
  final languages = <String>[];
  void Function(String)? _onWords;
  void Function(ListenProblem?)? _onDone;

  bool get listening => _onDone != null;

  void say(String words) => _onWords?.call(words);

  void finish([ListenProblem? problem]) {
    final done = _onDone;
    _onDone = null;
    _onWords = null;
    done?.call(problem);
  }

  @override
  Future<void> start({
    required String languageCode,
    required void Function(String words) onWords,
    required void Function(ListenProblem? problem) onDone,
  }) async {
    languages.add(languageCode);
    if (problem case final p?) {
      problem = null;
      onDone(p);
      return;
    }
    _onWords = onWords;
    _onDone = onDone;
  }

  @override
  Future<void> stop() async => finish();
}
