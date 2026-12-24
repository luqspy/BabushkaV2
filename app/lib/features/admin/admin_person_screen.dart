import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/admin_models.dart';
import '../../core/backend/backend.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../chat/report_sheet.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// A person's page (Sprint 7): who they are, who they are linked to, reports
/// about them and any group ban, plus Suspend and role changes. Never their
/// health, places or chats.
class AdminPersonScreen extends ConsumerStatefulWidget {
  const AdminPersonScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<AdminPersonScreen> createState() => _AdminPersonScreenState();
}

class _AdminPersonScreenState extends ConsumerState<AdminPersonScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      invalidatePeople(ref);
    } catch (e) {
      // Not awaited, so the busy spinner stops while the message shows.
      if (mounted) showAdminError(context, e).ignore();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _suspend(AdminUserDetails d, {required bool suspend}) async {
    final l10n = AppLocalizations.of(context);
    final name = d.user.name;
    final reason = await askReason(
      context,
      title: suspend ? l10n.adminSuspendTitle(name) : l10n.adminLiftTitle(name),
      body: suspend ? l10n.adminSuspendBody : l10n.adminLiftBody,
      action: suspend ? l10n.adminSuspend : l10n.adminLift,
    );
    if (reason == null) return;
    await _run(
      () => ref
          .read(backendProvider)!
          .setSuspended(d.user.id, suspended: suspend, reason: reason),
    );
  }

  Future<void> _setRole(
    AdminUserDetails d,
    UserRole role, {
    required String title,
    required String body,
    required String action,
  }) async {
    final reason = await askReason(
      context,
      title: title,
      body: body,
      action: action,
    );
    if (reason == null) return;
    await _run(
      () => ref.read(backendProvider)!.setRole(d.user.id, role, reason: reason),
    );
  }

  Future<void> _liftBan(AdminUserDetails d) async {
    final l10n = AppLocalizations.of(context);
    final reason = await askReason(
      context,
      title: l10n.adminLiftBanTitle(d.user.name),
      body: l10n.adminLiftBanBody,
      action: l10n.adminLiftBan,
    );
    if (reason == null) return;
    await _run(
      () =>
          ref.read(backendProvider)!.liftChannelBan(d.user.id, reason: reason),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(userDetailsProvider(widget.userId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          details.value?.user.name ?? l10n.adminPersonTitle,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTokens.pagePadding * 1.5),
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: AdminAsync(
                value: details,
                onRetry: () =>
                    ref.invalidate(userDetailsProvider(widget.userId)),
                builder: (d) => _body(context, d),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, AdminUserDetails d) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final u = d.user;
    final enabled = !_busy && !d.isMe;
    final gap = const SizedBox(height: AppTokens.gap);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              header: true,
              child: Text(
                u.name.isEmpty ? l10n.adminNoName : u.name,
                style: text.headlineSmall,
              ),
            ),
            Text(roleText(l10n, u.role), style: text.titleMedium),
            AccountStatus(suspended: u.suspended),
          ],
        ),
        gap,
        if (u.suspended) ...[
          InfoPanel(
            icon: Icons.pause_circle_rounded,
            tone: BadgeTone.amber,
            title: l10n.adminPausedTitle,
            body: [
              l10n.adminPausedBody,
              if (d.suspension case final s?) ...[
                l10n.adminPausedSince(
                  adminDateTime(context, s.at),
                  s.by ?? l10n.adminSomeone,
                ),
                if (s.reason != null) l10n.adminReasonWas(s.reason!),
              ],
            ].join('\n'),
          ),
          gap,
        ],
        AdminCard(
          title: l10n.adminDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(l10n.adminPhone, u.phone ?? l10n.adminNone),
              FactRow(l10n.adminEmail, u.email ?? l10n.adminNone),
              FactRow(
                l10n.adminLanguage,
                d.language == 'ms' ? 'Bahasa Melayu' : 'English',
              ),
              FactRow(l10n.adminJoinedLabel, adminDate(context, u.joinedAt)),
              FactRow(
                l10n.adminLastSignIn,
                u.lastActive == null
                    ? l10n.adminNever
                    : adminDateTime(context, u.lastActive!),
              ),
            ],
          ),
        ),
        gap,
        AdminCard(
          title: l10n.adminActions,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.isMe) ...[
                Text(l10n.adminThisIsYou, style: text.bodyLarge),
                const SizedBox(height: 12),
              ],
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (u.suspended)
                    FilledButton.icon(
                      onPressed: enabled
                          ? () => _suspend(d, suspend: false)
                          : null,
                      icon: const Icon(Icons.play_circle_rounded),
                      label: Text(l10n.adminLift),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: enabled
                          ? () => _suspend(d, suspend: true)
                          : null,
                      icon: const Icon(Icons.pause_circle_rounded),
                      label: Text(l10n.adminSuspend),
                    ),
                  if (u.role == UserRole.admin)
                    OutlinedButton.icon(
                      onPressed: enabled
                          ? () => _setRole(
                              d,
                              UserRole.caregiver,
                              title: l10n.adminRemoveAdminTitle(u.name),
                              body: l10n.adminRemoveAdminBody,
                              action: l10n.adminRemoveAdmin,
                            )
                          : null,
                      icon: const Icon(Icons.remove_moderator_rounded),
                      label: Text(l10n.adminRemoveAdmin),
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: enabled
                          ? () => _setRole(
                              d,
                              UserRole.admin,
                              title: l10n.adminMakeAdminTitle(u.name),
                              body: l10n.adminMakeAdminBody,
                              action: l10n.adminMakeAdmin,
                            )
                          : null,
                      icon: const Icon(Icons.add_moderator_rounded),
                      label: Text(l10n.adminMakeAdmin),
                    ),
                  if (u.role == UserRole.senior && d.canSwitchSeniorCaregiver)
                    OutlinedButton.icon(
                      onPressed: enabled
                          ? () => _setRole(
                              d,
                              UserRole.caregiver,
                              title: l10n.adminToCaregiverTitle(u.name),
                              body: l10n.adminSwitchBody,
                              action: l10n.adminToCaregiver,
                            )
                          : null,
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: Text(l10n.adminToCaregiver),
                    ),
                  if (u.role == UserRole.caregiver &&
                      d.canSwitchSeniorCaregiver)
                    OutlinedButton.icon(
                      onPressed: enabled
                          ? () => _setRole(
                              d,
                              UserRole.senior,
                              title: l10n.adminToSeniorTitle(u.name),
                              body: l10n.adminSwitchBody,
                              action: l10n.adminToSenior,
                            )
                          : null,
                      icon: const Icon(Icons.swap_horiz_rounded),
                      label: Text(l10n.adminToSenior),
                    ),
                ],
              ),
              if (u.role != UserRole.admin && !d.canSwitchSeniorCaregiver) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.adminCantSwitch,
                  style: text.bodyMedium?.copyWith(color: colors.muted),
                ),
              ],
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
        gap,
        AdminCard(
          title: l10n.adminLinkedTo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.links.isEmpty)
                Text(l10n.adminNoLinks, style: text.bodyLarge),
              for (final l in d.links)
                FactRow(
                  [
                    l.name,
                    if (l.relationship != null) l.relationship!,
                  ].join(' · '),
                  l10n.adminLinkSince(
                    roleText(l10n, l.role),
                    adminDate(context, l.since),
                  ),
                ),
            ],
          ),
        ),
        gap,
        AdminCard(
          title: l10n.adminReportsAbout,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.reports.isEmpty)
                Text(l10n.adminNoReports, style: text.bodyLarge),
              for (final r in d.reports)
                FactRow(
                  adminDate(context, r.createdAt),
                  '${reportCategoryText(l10n, r.category)} · '
                  '${switch (r.action) {
                    'removed' => l10n.modHandledRemoved,
                    'banned' => l10n.modHandledBanned,
                    'dismissed' => l10n.modHandledDismissed,
                    _ => l10n.modWaiting,
                  }}',
                ),
              const SizedBox(height: 8),
              Text(
                l10n.adminReportsMade(d.reportsMade),
                style: text.bodyMedium?.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        gap,
        AdminCard(
          title: l10n.adminGroups,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (d.channelBan case final ban?) ...[
                StatusLabel(
                  icon: Icons.block_rounded,
                  label: l10n.adminBannedSince(adminDate(context, ban.at)),
                  color: Theme.of(context).colorScheme.error,
                ),
                if (ban.reason != null) ...[
                  const SizedBox(height: 4),
                  Text(l10n.adminReasonWas(ban.reason!)),
                ],
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _liftBan(d),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(l10n.adminLiftBan),
                  ),
                ),
              ] else
                Text(l10n.adminNotBanned, style: text.bodyLarge),
            ],
          ),
        ),
        gap,
        InfoPanel(icon: Icons.lock_rounded, body: l10n.adminPersonPrivacy),
      ],
    );
  }
}
