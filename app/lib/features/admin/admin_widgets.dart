import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/backend/admin_models.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/error_panel.dart';
import '../../l10n/gen/app_localizations.dart';

/// Pieces shared by the admin console's sections (Sprint 7). The console is
/// a laptop surface, so it is denser than the senior screens, but it keeps
/// labelled buttons, icon-and-word status and both languages.

/// A count, or "fewer than 5" when the server hid it (1 to 4).
String countText(BuildContext context, int? n) {
  final l10n = AppLocalizations.of(context);
  if (n == null) return l10n.adminFewerThan5;
  return NumberFormat.decimalPattern(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(n);
}

String roleText(AppLocalizations l10n, UserRole role) => switch (role) {
  UserRole.senior => l10n.adminRoleSenior,
  UserRole.caregiver => l10n.adminRoleCaregiver,
  UserRole.admin => l10n.adminRoleAdmin,
};

String adminDate(BuildContext context, DateTime at) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(at);

String adminDateTime(BuildContext context, DateTime at) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).add_jm().format(at);

/// A white card with a hairline border and an optional heading.
class AdminCard extends StatelessWidget {
  const AdminCard({super.key, this.title, this.trailing, required this.child});

  final String? title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = BabushkaColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// An icon and a word, never colour alone.
class StatusLabel extends StatelessWidget {
  const StatusLabel({
    super.key,
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: text?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

/// "Paused" or "Active", for an account.
class AccountStatus extends StatelessWidget {
  const AccountStatus({super.key, required this.suspended});

  final bool suspended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    return suspended
        ? StatusLabel(
            icon: Icons.pause_circle_rounded,
            label: l10n.adminStatusPaused,
            color: Theme.of(context).colorScheme.error,
          )
        : StatusLabel(
            icon: Icons.check_circle_rounded,
            label: l10n.adminStatusActive,
            color: colors.success,
          );
  }
}

/// A label and a value on one line, or two when it doesn't fit.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 12,
        children: [
          SizedBox(
            width: 180,
            child: Text(
              label,
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
          ),
          Text(value, style: text.bodyLarge),
        ],
      ),
    );
  }
}

/// Shows a failed admin action in a dialog that stays until closed.
Future<void> showAdminError(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.error_outline_rounded),
      title: Text(l10n.adminActionFailed),
      content: Text(errorText(l10n, error)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.adminClose),
        ),
      ],
    ),
  );
}

/// Asks first, and for a reason of 5 to 300 characters (stored in the audit
/// log). Returns the reason, or null when cancelled.
Future<String?> askReason(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) => showDialog<String>(
  context: context,
  builder: (_) => _ReasonDialog(title: title, body: body, action: action),
);

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog({
    required this.title,
    required this.body,
    required this.action,
  });

  final String title;
  final String body;
  final String action;

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _valid {
    final n = _reason.text.trim().length;
    return n >= CourseLimits.reasonMin && n <= CourseLimits.reasonMax;
  }

  void _submit() {
    if (!_valid) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(_reason.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.body),
              const SizedBox(height: AppTokens.gap),
              TextField(
                controller: _reason,
                autofocus: true,
                maxLength: CourseLimits.reasonMax,
                minLines: 2,
                maxLines: 4,
                onChanged: (_) {
                  if (_tried) setState(() {});
                },
                decoration: InputDecoration(
                  labelText: l10n.adminReason,
                  helperText: l10n.adminReasonHelp,
                  errorText: _tried && !_valid ? l10n.errReasonInvalid : null,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}

/// A yes/no question before something that can't be undone.
Future<bool> confirmAdmin(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(width: 480, child: Text(body)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return yes ?? false;
}

/// Loading, error with Try again, or the data.
class AdminAsync<T> extends StatelessWidget {
  const AdminAsync({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErrorPanel(errorText(l10n, value.error)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.tryAgain),
          ),
        ],
      );
    }
    return const Padding(
      padding: EdgeInsets.all(AppTokens.gap),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
