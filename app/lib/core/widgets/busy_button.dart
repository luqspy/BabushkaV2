import 'package:flutter/material.dart';

/// A main button that shows a spinner and says what is happening while it
/// works ("Sending…"), and ignores further taps meanwhile (G23).
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.busyLabel,
    required this.busy,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final String busyLabel;
  final bool busy;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return Semantics(
      liveRegion: busy,
      child: FilledButton(
        onPressed: busy ? () {} : onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: onPrimary,
                ),
              )
            else if (icon != null)
              Icon(icon),
            if (busy || icon != null) const SizedBox(width: 12),
            Flexible(child: Text(busy ? busyLabel : label)),
          ],
        ),
      ),
    );
  }
}
