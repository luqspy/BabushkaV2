import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/speech/speaker.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import 'learning_format.dart';

/// "Read it to me": reads [parts] aloud one after another, and tells the page
/// which part is being read ([onReading]) so it can show it. Tapping again
/// stops. Leaving the page stops too.
///
/// When the phone has no voice for the app's language, it says so (and where
/// to add one) instead of showing a button that does nothing.
class ReadAloudButton extends ConsumerStatefulWidget {
  const ReadAloudButton({
    super.key,
    required this.parts,
    this.onReading,
    this.explainMissing = true,
  });

  final List<String> parts;

  /// Whether to say there is no voice. The lesson page says it; the
  /// questions after it stay quiet instead of repeating it on every one.
  final bool explainMissing;

  /// The index of the part being read, or null when reading stops.
  final ValueChanged<int?>? onReading;

  @override
  ConsumerState<ReadAloudButton> createState() => _ReadAloudButtonState();
}

class _ReadAloudButtonState extends ConsumerState<ReadAloudButton> {
  late final Speaker _speaker = ref.read(speakerProvider);
  bool? _available;
  bool _reading = false;

  /// Bumped on every start and stop, so an old reading loop knows to quit.
  int _run = 0;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = languageOf(context);
    if (language == _language) return;
    _language = language;
    _available = null;
    _speaker.canSpeak(language).then((ok) {
      if (mounted && _language == language) setState(() => _available = ok);
    });
  }

  @override
  void dispose() {
    if (_reading) _speaker.stop();
    super.dispose();
  }

  void _setReading(int? index) {
    if (!mounted) return;
    setState(() => _reading = index != null);
    widget.onReading?.call(index);
  }

  Future<void> _toggle() async {
    final run = ++_run;
    if (_reading) {
      _setReading(null);
      await _speaker.stop();
      return;
    }
    for (var i = 0; i < widget.parts.length; i++) {
      _setReading(i);
      await _speaker.speak(widget.parts[i], languageCode: _language!);
      if (run != _run || !mounted) return;
    }
    _setReading(null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (_available) {
      null => const SizedBox(height: AppTokens.minTouchTarget),
      false when !widget.explainMissing => const SizedBox.shrink(),
      false => InfoPanel(
        icon: Icons.volume_off_rounded,
        body: l10n.noVoice,
        tone: BadgeTone.neutral,
      ),
      true => OutlinedButton.icon(
        onPressed: _toggle,
        icon: Icon(_reading ? Icons.stop_rounded : Icons.volume_up_rounded),
        label: Text(_reading ? l10n.stopReading : l10n.readAloud),
      ),
    };
  }
}
