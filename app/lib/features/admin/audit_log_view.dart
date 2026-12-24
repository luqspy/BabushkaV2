import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backend/admin_models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// What an audit entry says happened, in plain words.
String auditText(AppLocalizations l10n, AuditEntry e) {
  final name = e.name ?? e.targetName ?? l10n.adminSomeone;
  final title = e.title ?? e.targetName ?? '';
  final course = e.targetName ?? '';
  String role(String? r) => switch (r) {
    'senior' => l10n.adminRoleSenior,
    'caregiver' => l10n.adminRoleCaregiver,
    'admin' => l10n.adminRoleAdmin,
    _ => r ?? '',
  };
  return switch (e.action) {
    'user.suspended' => l10n.auditSuspended(name),
    'user.unsuspended' => l10n.auditUnsuspended(name),
    'user.role_changed' => l10n.auditRoleChanged(
      name,
      role(e.from),
      role(e.to),
    ),
    'channel_ban.lifted' => l10n.auditBanLifted(name),
    'moderate_report' => switch (e.detailAction) {
      'remove' => l10n.auditReportRemoved,
      'ban' => l10n.auditReportBanned,
      _ => l10n.auditReportDismissed,
    },
    'remove_message' => l10n.auditMessageRemoved,
    'course.created' => l10n.auditCourseCreated(title),
    'course.changed' => l10n.auditCourseChanged(title),
    'course.published' => l10n.auditCoursePublished(title),
    'course.unpublished' => l10n.auditCourseUnpublished(title),
    'course.deleted' => l10n.auditCourseDeleted(title),
    'lesson.created' => l10n.auditLessonCreated(e.title ?? '', course),
    'lesson.changed' => l10n.auditLessonChanged(e.title ?? '', course),
    'lesson.deleted' => l10n.auditLessonDeleted(e.title ?? '', course),
    'lesson.moved' => l10n.auditLessonMoved(
      e.title ?? '',
      course,
      e.from ?? '',
      e.to ?? '',
    ),
    'pairing.redeemed' => l10n.auditLinked(e.targetName ?? l10n.adminSomeone),
    'link.removed' => l10n.auditLinkRemoved(e.targetName ?? l10n.adminSomeone),
    'link.permissions_changed' => l10n.auditLinkChanged,
    _ => e.action,
  };
}

/// Audit log (Sprint 7): read-only, newest first, 50 a page. Entries about
/// medicines, SOS and safe zones are left out by the database.
class AuditLogView extends ConsumerStatefulWidget {
  const AuditLogView({super.key});

  @override
  ConsumerState<AuditLogView> createState() => _AuditLogViewState();
}

class _AuditLogViewState extends ConsumerState<AuditLogView> {
  var _query = const AuditQuery();

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: now,
      initialDateRange: _query.from == null || _query.to == null
          ? null
          : DateTimeRange(start: _query.from!, end: _query.to!),
    );
    if (range == null) return;
    setState(
      () => _query = _query.copyWith(
        offset: 0,
        from: () => range.start,
        to: () => range.end,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final filters = ref.watch(auditFiltersProvider).value;
    final page = ref.watch(auditPageProvider(_query));
    final actorIds = {for (final a in filters?.actors ?? const []) a.id};
    final actions = filters?.actions ?? const <String>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.auditIntro, style: text.bodyLarge),
        const SizedBox(height: AppTokens.gap),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 320,
              child: DropdownButtonFormField<String?>(
                initialValue: actions.contains(_query.action)
                    ? _query.action
                    : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.auditWhat),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(l10n.auditAnything),
                  ),
                  for (final a in actions)
                    DropdownMenuItem(
                      value: a,
                      child: Text(
                        auditActionName(l10n, a),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (a) => setState(
                  () => _query = _query.copyWith(offset: 0, action: () => a),
                ),
              ),
            ),
            SizedBox(
              width: 280,
              child: DropdownButtonFormField<String?>(
                initialValue: actorIds.contains(_query.actorId)
                    ? _query.actorId
                    : null,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.auditWho),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.auditAnyone)),
                  for (final a in filters?.actors ?? const [])
                    DropdownMenuItem(
                      value: a.id,
                      child: Text(
                        '${a.name} (${roleText(l10n, a.role)})',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (id) => setState(
                  () => _query = _query.copyWith(offset: 0, actorId: () => id),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _pickDates,
              icon: const Icon(Icons.date_range_rounded),
              label: Text(
                _query.from == null
                    ? l10n.auditAnyDate
                    : l10n.auditDates(
                        adminDate(context, _query.from!),
                        adminDate(context, _query.to!),
                      ),
              ),
            ),
            if (_query.from != null)
              TextButton(
                onPressed: () => setState(
                  () => _query = _query.copyWith(
                    offset: 0,
                    from: () => null,
                    to: () => null,
                  ),
                ),
                child: Text(l10n.auditClearDates),
              ),
          ],
        ),
        const SizedBox(height: AppTokens.gap),
        AdminAsync(
          value: page,
          onRetry: () => ref.invalidate(auditPageProvider(_query)),
          builder: (p) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p.entries.isEmpty)
                Text(l10n.auditEmpty, style: text.bodyLarge),
              for (final e in p.entries) _Entry(entry: e),
              const SizedBox(height: AppTokens.gap),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  OutlinedButton.icon(
                    onPressed: _query.offset == 0
                        ? null
                        : () => setState(
                            () => _query = _query.copyWith(
                              offset: (_query.offset - 50).clamp(0, 1 << 30),
                            ),
                          ),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(l10n.auditNewer),
                  ),
                  OutlinedButton.icon(
                    onPressed: !p.hasOlder
                        ? null
                        : () => setState(
                            () => _query = _query.copyWith(
                              offset: _query.offset + 50,
                            ),
                          ),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.auditOlder),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The filter's name for an action.
String auditActionName(AppLocalizations l10n, String action) =>
    switch (action) {
      'user.suspended' => l10n.auditKindSuspended,
      'user.unsuspended' => l10n.auditKindUnsuspended,
      'user.role_changed' => l10n.auditKindRole,
      'channel_ban.lifted' => l10n.auditKindBanLifted,
      'moderate_report' => l10n.auditKindReport,
      'remove_message' => l10n.auditKindMessage,
      'course.created' => l10n.auditKindCourseCreated,
      'course.changed' => l10n.auditKindCourseChanged,
      'course.deleted' => l10n.auditKindCourseDeleted,
      'course.published' => l10n.auditKindCoursePublished,
      'course.unpublished' => l10n.auditKindCourseUnpublished,
      'lesson.created' => l10n.auditKindLessonCreated,
      'lesson.changed' => l10n.auditKindLessonChanged,
      'lesson.deleted' => l10n.auditKindLessonDeleted,
      'lesson.moved' => l10n.auditKindLessonMoved,
      'pairing.redeemed' => l10n.auditKindPairing,
      'link.removed' || 'link.permissions_changed' => l10n.auditKindLink,
      _ => action,
    };

class _Entry extends StatelessWidget {
  const _Entry({required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final e = entry;
    final who = e.actorName == null
        ? l10n.auditSystem
        : '${e.actorName} (${e.actorRole == null ? '' : roleText(l10n, e.actorRole!)})';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.divider)),
      ),
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(auditText(l10n, e), style: text.titleMedium),
            const SizedBox(height: 2),
            Text(
              '${adminDateTime(context, e.at)} · $who',
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            if (e.reason != null) ...[
              const SizedBox(height: 2),
              Text(l10n.adminReasonWas(e.reason!), style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}
