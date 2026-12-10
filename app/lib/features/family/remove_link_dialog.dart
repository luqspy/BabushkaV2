import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Removing a link is a big step, so it asks first and says what happens.
Future<bool> confirmRemoveLink(
  BuildContext context, {
  required String title,
  required String body,
}) async {
  final l10n = AppLocalizations.of(context);
  final danger = Theme.of(context).colorScheme.error;
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.remove),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// A red-outlined button for removing a link, kept apart from the rest.
class RemoveLinkButton extends StatelessWidget {
  const RemoveLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final danger = Theme.of(context).colorScheme.error;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: danger,
        side: BorderSide(color: danger, width: 2),
      ),
      onPressed: onPressed,
      icon: const Icon(Icons.link_off_rounded),
      label: Text(label),
    );
  }
}
