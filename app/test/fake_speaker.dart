import 'dart:async';

import 'package:babushka/core/speech/speaker.dart';

/// Records what would be read aloud. With [hold], each part waits until
/// [finishPart] is called, so a test can look at the screen mid-reading.
class FakeSpeaker implements Speaker {
  FakeSpeaker({this.languages = const {'en', 'ms'}, this.hold = false});

  final Set<String> languages;
  final bool hold;
  final spoken = <String>[];
  var stops = 0;
  Completer<void>? _part;

  void finishPart() => _part?.complete();

  @override
  Future<bool> canSpeak(String languageCode) async =>
      languages.contains(languageCode);

  @override
  Future<void> speak(String text, {required String languageCode}) {
    spoken.add(text);
    if (!hold) return Future.value();
    return (_part = Completer<void>()).future;
  }

  @override
  Future<void> stop() async => stops++;
}
