import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/calendar_leaf.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/paused_notice.dart';
import '../../core/widgets/service_tile.dart';
import '../../core/widgets/sos_button.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';
import '../health/health_providers.dart';
import '../location/location_logic.dart';
import '../chat/chat_providers.dart';
import '../chat/unread_status.dart';
import 'senior_nav_bar.dart';

/// Senior home: one short list in order of importance (G1, G4, G8).
///
/// 1. "I'm OK today" — the only filled card, because it is the daily task
///    (G6). It carries today's date on a calendar leaf, the app's signature.
/// 2. Everyday features, one per row, each with a line saying what it does.
/// 3. The scam checker: the only other coloured badge, because it warns.
/// SOS is pinned below the list, away from the screen edge (G7).
class SeniorHomeScreen extends ConsumerWidget {
  const SeniorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    void open(String path) => context.push(path);
    final health = watchMyHealth(ref)?.value;
    final checkIn = health == null ? null : checkInToday(health, today);
    final openSos = health?.openSos;
    // Who can see where the senior is: always on the home screen, so
    // location is never shared without the senior seeing it (skill §10).
    final sharing = sharingWith(ref.watch(linksProvider).value ?? const []);
    // New messages show on Family chat and Groups (Sprint 6).
    final unread = unreadCounts(
      ref.watch(conversationsProvider).value ?? const [],
    );

    final entries = [
      (
        '/senior/medicine',
        Illustration.medicine,
        l10n.tileMedicine,
        l10n.tileMedicineHint,
        Icons.medication_rounded,
        0,
      ),
      (
        '/senior/learn',
        Illustration.learn,
        l10n.tileLearn,
        l10n.tileLearnHint,
        Icons.menu_book_rounded,
        0,
      ),
      (
        '/senior/chat',
        Illustration.familyChat,
        l10n.tileChat,
        l10n.tileChatHint,
        Icons.chat_rounded,
        unread.family,
      ),
      (
        '/senior/companion',
        Illustration.aiFriend,
        l10n.tileCompanion,
        l10n.tileCompanionHint,
        Icons.forum_rounded,
        0,
      ),
    ];
    final checkInHint = checkIn?.state == CheckInState.done
        ? l10n.checkInDoneHint(clockText(context, checkIn!.checkIn!.createdAt))
        : l10n.tileImOkHint;

    return AppPage(
      band: true,
      lead: l10n.seniorGreeting,
      title: l10n.seniorSubtitle,
      actions: [
        (
          icon: Icons.notifications_rounded,
          label: l10n.reminders,
          onPressed: () => open('/senior/reminders'),
        ),
      ],
      bottom: SosButton(onTriggered: () => context.push('/senior/sos')),
      bottomBar: SeniorNavBar(
        onMedicine: () => open('/senior/medicine'),
        onAiFriend: () => open('/senior/companion'),
      ),
      children: [
        const PausedNotice(),
        if (openSos != null) ...[
          ActionCard(
            icon: Icons.emergency_rounded,
            fillColor: Theme.of(context).colorScheme.error,
            title: l10n.sosOpenTitle,
            description: l10n.sosOpenHint,
            onTap: () => open('/senior/sos'),
          ),
          const SizedBox(height: AppTokens.gap),
        ],
        ActionCard(
          icon: checkIn?.state == CheckInState.done
              ? Icons.check_circle_rounded
              : Icons.check_circle_outline_rounded,
          leading: CalendarLeaf(date: today),
          // The leaf shows the date; the line above the title names the day.
          topLine: DateFormat.EEEE(locale).format(today),
          semanticLabel: [
            DateFormat('EEEE, d MMMM', locale).format(today),
            l10n.tileImOk,
            checkInHint,
          ].join('. '),
          title: l10n.tileImOk,
          description: checkInHint,
          fillColor: BabushkaColors.of(context).success,
          onTap: () => open('/senior/check-in'),
        ),
        const SizedBox(height: AppTokens.gap),
        // Grab-style service tiles: 2 per row, 1 per row (as wide cards)
        // when the user's text size would squeeze them.
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final twoColumns = constraints.maxWidth / scale >= 300;
            if (!twoColumns) {
              return Column(
                children: [
                  for (final (path, art, title, hint, icon, count)
                      in entries) ...[
                    ActionCard(
                      icon: icon,
                      leading: IllustrationTile(art),
                      title: title,
                      description: hint,
                      status: count > 0 ? UnreadStatus(count) : null,
                      semanticLabel: count > 0
                          ? [title, l10n.chatUnread(count), hint].join('. ')
                          : null,
                      onTap: () => open(path),
                    ),
                    const SizedBox(height: AppTokens.gap),
                  ],
                ],
              );
            }
            return Column(
              children: [
                for (var i = 0; i < entries.length; i += 2) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final j in [i, i + 1]) ...[
                          if (j > i) const SizedBox(width: AppTokens.gap),
                          Expanded(
                            child: ServiceTile(
                              illustration: entries[j].$2,
                              title: entries[j].$3,
                              description: entries[j].$4,
                              status: entries[j].$6 > 0
                                  ? UnreadStatus(entries[j].$6)
                                  : null,
                              statusText: entries[j].$6 > 0
                                  ? l10n.chatUnread(entries[j].$6)
                                  : null,
                              onTap: () => open(entries[j].$1),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.gap),
                ],
              ],
            );
          },
        ),
        ActionCard(
          icon: Icons.groups_rounded,
          tone: BadgeTone.sky,
          title: l10n.groupsTitle,
          description: l10n.groupsHint,
          status: unread.groups > 0 ? UnreadStatus(unread.groups) : null,
          semanticLabel: [
            l10n.groupsTitle,
            if (unread.groups > 0) l10n.chatUnread(unread.groups),
            l10n.groupsHint,
          ].join('. '),
          onTap: () => open('/senior/groups'),
        ),
        const SizedBox(height: AppTokens.gap),
        ActionCard(
          icon: Icons.diversity_1_rounded,
          title: l10n.myFamily,
          description: l10n.myFamilyHint,
          onTap: () => context.push('/senior/family'),
        ),
        const SizedBox(height: AppTokens.gap),
        ActionCard(
          icon: Icons.auto_stories_rounded,
          tone: BadgeTone.lilac,
          title: l10n.memoryBook,
          description: l10n.memoryBookHint,
          onTap: () => open('/senior/memories'),
        ),
        const SizedBox(height: AppTokens.gap),
        ActionCard(
          icon: sharing.isEmpty
              ? Icons.location_off_rounded
              : Icons.location_on_rounded,
          title: l10n.myLocation,
          description: sharing.isEmpty
              ? l10n.onlyYouSeeLocation
              : l10n.familySeesLocation(
                  sharing.map((l) => l.otherName).join(', '),
                ),
          onTap: () => open('/senior/location'),
        ),
        const SizedBox(height: AppTokens.gap),
        // A wider gap: the scam checker is a different kind of task.
        const SizedBox(height: AppTokens.gap * 0.5),
        ActionCard(
          icon: Icons.report_problem_rounded,
          leading: const IllustrationTile(
            Illustration.scamCheck,
            tone: BadgeTone.amber,
          ),
          title: l10n.tileScamCheck,
          description: l10n.tileScamCheckHint,
          onTap: () => open('/senior/scam-check'),
        ),
      ],
    );
  }
}
