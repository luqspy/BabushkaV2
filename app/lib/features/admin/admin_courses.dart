import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/admin_models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Courses (Sprint 7): every course, drafts included, with what still needs
/// Malay. "Managing courses and lessons" in the proposal.
class AdminCourses extends ConsumerWidget {
  const AdminCourses({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final courses = ref.watch(adminCoursesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: () => context.push('/admin/courses/new'),
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.adminNewCourse),
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        AdminAsync(
          value: courses,
          onRetry: () => ref.invalidate(adminCoursesProvider),
          builder: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (list.isEmpty) Text(l10n.adminNoCourses),
              for (final c in list) ...[
                _CourseRow(course: c),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String categoryText(AppLocalizations l10n, CourseCategory c) => switch (c) {
  CourseCategory.deviceBasics => l10n.adminCatDevice,
  CourseCategory.safety => l10n.adminCatSafety,
  CourseCategory.communication => l10n.adminCatCommunication,
  CourseCategory.finance => l10n.adminCatFinance,
  CourseCategory.dailyLife => l10n.adminCatDaily,
  CourseCategory.health => l10n.adminCatHealth,
};

/// "Published" or "Draft", with an icon.
class PublishedLabel extends StatelessWidget {
  const PublishedLabel({super.key, required this.published});

  final bool published;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    return published
        ? StatusLabel(
            icon: Icons.public_rounded,
            label: l10n.adminPublished,
            color: colors.success,
          )
        : StatusLabel(
            icon: Icons.edit_note_rounded,
            label: l10n.adminDraft,
            color: colors.muted,
          );
  }
}

class _CourseRow extends StatelessWidget {
  const _CourseRow({required this.course});

  final AdminCourse course;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final c = course;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/admin/courses/${c.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.gap),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.title.of('en'), style: text.titleMedium),
                    if (c.title.byLanguage['ms'] case final ms?)
                      Text(
                        ms,
                        style: text.bodyMedium?.copyWith(color: colors.muted),
                      ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PublishedLabel(published: c.published),
                        Text(categoryText(l10n, c.category)),
                        Text(l10n.adminLessonCount(c.lessons)),
                        Text(
                          c.started == null
                              ? l10n.adminStartedByFew
                              : l10n.adminStartedBy(c.started!),
                        ),
                        if (c.missingMalay.isNotEmpty)
                          StatusLabel(
                            icon: Icons.translate_rounded,
                            label: l10n.adminNeedsMalay(c.missingMalay.length),
                            color: Theme.of(context).colorScheme.error,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.adminEdit, style: text.labelLarge),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
