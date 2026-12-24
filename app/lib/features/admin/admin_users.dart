import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/admin_models.dart';
import '../../core/models/user_role.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Users (Sprint 7): find an account by name, email or phone, filter by role
/// or paused, and open a person's page.
class AdminUsers extends ConsumerStatefulWidget {
  const AdminUsers({super.key});

  @override
  ConsumerState<AdminUsers> createState() => _AdminUsersState();
}

class _AdminUsersState extends ConsumerState<AdminUsers> {
  final _query = TextEditingController();
  Timer? _debounce;
  UserSearch _search = (query: '', role: null, suspended: null);

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(
        () => _search = (
          query: value.trim(),
          role: _search.role,
          suspended: _search.suspended,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final results = ref.watch(userSearchProvider(_search));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _query,
          onChanged: _typed,
          onSubmitted: (v) {
            _debounce?.cancel();
            setState(
              () => _search = (
                query: v.trim(),
                role: _search.role,
                suspended: _search.suspended,
              ),
            );
          },
          decoration: InputDecoration(
            labelText: l10n.adminSearchLabel,
            helperText: l10n.adminSearchHelp,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (role, label) in [
              (null, l10n.adminAllRoles),
              (UserRole.senior, l10n.adminFilterSeniors),
              (UserRole.caregiver, l10n.adminFilterCaregivers),
              (UserRole.admin, l10n.adminFilterAdmins),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _search.role == role,
                onSelected: (_) => setState(
                  () => _search = (
                    query: _search.query,
                    role: role,
                    suspended: _search.suspended,
                  ),
                ),
              ),
            FilterChip(
              label: Text(l10n.adminPausedOnly),
              selected: _search.suspended == true,
              onSelected: (on) => setState(
                () => _search = (
                  query: _search.query,
                  role: _search.role,
                  suspended: on ? true : null,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTokens.gap),
        AdminAsync(
          value: results,
          onRetry: () => ref.invalidate(userSearchProvider(_search)),
          builder: (users) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                users.length >= 200
                    ? l10n.adminFirst200
                    : l10n.adminPeopleFound(users.length),
                style: text.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final u in users) ...[
                _UserRow(user: u),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final contact = [?user.phone, ?user.email].join(' · ');
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/admin/users/${user.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.gap),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isEmpty ? l10n.adminNoName : user.name,
                      style: text.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(roleText(l10n, user.role), style: text.bodyMedium),
                        AccountStatus(suspended: user.suspended),
                        if (contact.isNotEmpty)
                          Text(
                            contact,
                            style: text.bodyMedium?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        Text(
                          l10n.adminJoined(adminDate(context, user.joinedAt)),
                          style: text.bodyMedium?.copyWith(color: colors.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.adminOpen, style: text.labelLarge),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
