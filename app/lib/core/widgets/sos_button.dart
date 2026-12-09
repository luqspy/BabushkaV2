import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_theme.dart';

/// Full-width SOS button that triggers after a [holdDuration] press.
///
/// Holding (rather than tapping) prevents pocket and accidental alerts. While
/// held, a darker fill grows across the button so the senior can see that it
/// is working; letting go early cancels. A short tap leaves a hint on screen
/// explaining what to do. Screen-reader users trigger it with the long-press
/// action (double-tap and hold in TalkBack).
class SosButton extends StatefulWidget {
  const SosButton({
    super.key,
    required this.onTriggered,
    this.holdDuration = const Duration(seconds: 2),
  });

  final VoidCallback onTriggered;
  final Duration holdDuration;

  @override
  State<SosButton> createState() => _SosButtonState();
}

class _SosButtonState extends State<SosButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: widget.holdDuration,
  )..addStatusListener(_onHoldStatus);

  bool _showTapHint = false;
  bool _pressed = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _onHoldStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _trigger();
  }

  void _trigger() {
    // Sound and vibration together, never vibration alone (G22, G24).
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    _pressed = false;
    _hold.value = 0;
    setState(() => _showTapHint = false);
    widget.onTriggered();
  }

  void _startHold(PointerDownEvent _) {
    HapticFeedback.selectionClick();
    _pressed = true;
    _hold.forward(from: 0);
  }

  void _endHold(PointerEvent _) {
    if (!_pressed) return; // already triggered
    _pressed = false;
    _hold
      ..stop()
      ..value = 0;
    setState(() => _showTapHint = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onError;

    return Semantics(
      button: true,
      label: '${l10n.sosButton}. ${l10n.sosTapHint}',
      excludeSemantics: true,
      onLongPress: _trigger,
      onTap: () => setState(() => _showTapHint = true),
      child: Listener(
        onPointerDown: _startHold,
        onPointerUp: _endHold,
        onPointerCancel: _endHold,
        child: AnimatedBuilder(
          animation: _hold,
          builder: (context, _) {
            final holding = _hold.value > 0;
            return Material(
              color: theme.colorScheme.error,
              borderRadius: BorderRadius.circular(AppTokens.radius),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: _hold.value,
                        heightFactor: 1,
                        child: const ColoredBox(color: Color(0x66000000)),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppTokens.minTouchTarget * 1.5,
                      minWidth: double.infinity,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTokens.gap),
                      child: Row(
                        children: [
                          Icon(
                            Icons.emergency_rounded,
                            size: 44,
                            color: onColor,
                          ),
                          const SizedBox(width: AppTokens.gap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  holding
                                      ? l10n.sosKeepHolding
                                      : l10n.sosButton,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(color: onColor),
                                ),
                                Text(
                                  _showTapHint ? l10n.sosTapHint : l10n.sosHint,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: onColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
