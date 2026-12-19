import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/speech/listener.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/mascot.dart';
import '../../l10n/gen/app_localizations.dart';
import '../learn/learning_format.dart';

/// "Speak": the phone turns what she says into words in [controller], after
/// anything already typed. Tap to start, tap again to stop (no press and
/// hold, which is hard with a tremor). Nothing is sent: she checks the words
/// and taps Send herself. While listening, Kuro shows the listening pose
/// beside the words "Listening…" (Sprint 5.7).
class SpeakButton extends ConsumerStatefulWidget {
  const SpeakButton({super.key, required this.controller, this.enabled = true});

  final TextEditingController controller;
  final bool enabled;

  @override
  ConsumerState<SpeakButton> createState() => _SpeakButtonState();
}

class _SpeakButtonState extends ConsumerState<SpeakButton> {
  late final SpeechListener _listener = ref.read(speechListenerProvider);
  bool _listening = false;
  bool _disposed = false;
  ListenProblem? _problem;

  /// What was in the box before she started speaking.
  String _before = '';

  @override
  void dispose() {
    // Set first: stopping reports "done", which must not rebuild this.
    _disposed = true;
    if (_listening) _listener.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_listening) {
      await _listener.stop();
      return;
    }
    _before = widget.controller.text.trimRight();
    setState(() {
      _listening = true;
      _problem = null;
    });
    await _listener.start(
      languageCode: languageOf(context),
      onWords: (words) {
        if (_disposed || !mounted || words.isEmpty) return;
        final text = _before.isEmpty ? words : '$_before $words';
        widget.controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      onDone: (problem) {
        if (_disposed || !mounted) return;
        setState(() {
          _listening = false;
          _problem = problem;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final problem = switch (_problem) {
      ListenProblem.noPermission => l10n.speakNoPermission,
      ListenProblem.unavailable => l10n.speakUnavailable,
      ListenProblem.noSpeech => l10n.speakNoSpeech,
      ListenProblem.failed => l10n.speakFailed,
      null => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: widget.enabled || _listening ? _toggle : null,
          icon: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded),
          label: Text(_listening ? l10n.speakStop : l10n.speak),
        ),
        if (_listening) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const Mascot(MascotPose.listening, size: Mascot.inlineSize),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(l10n.speakListening, style: text.bodyLarge),
                ),
              ],
            ),
          ),
        ],
        if (problem != null) ...[
          const SizedBox(height: 8),
          InfoPanel(
            icon: Icons.mic_off_rounded,
            body: problem,
            tone: BadgeTone.amber,
          ),
        ],
      ],
    );
  }
}
