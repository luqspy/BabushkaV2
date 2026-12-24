import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/backend/admin_models.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'admin_providers.dart';
import 'admin_widgets.dart';

/// Dashboard (Sprint 7): real figures from `admin_stats()`, totals only.
/// "Utilize the dashboard for statistics" in the proposal.
class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(adminStatsProvider);
    return AdminAsync(
      value: stats,
      onRetry: () => ref.invalidate(adminStatsProvider),
      builder: (s) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Text(
                l10n.adminWorkedOut(adminDateTime(context, s.generatedAt)),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              OutlinedButton.icon(
                onPressed: stats.isLoading
                    ? null
                    : () => ref.invalidate(adminStatsProvider),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.adminRefresh),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.gap),
          _TopRow(stats: s),
          const SizedBox(height: AppTokens.gap),
          AdminCard(
            title: l10n.adminActiveChartTitle,
            child: WeeklyActiveChart(weeks: s.weeklyActive),
          ),
          const SizedBox(height: AppTokens.gap),
          _CoursesCard(courses: s.courses),
          const SizedBox(height: AppTokens.gap),
          LayoutBuilder(
            builder: (context, box) {
              final safety = _ListCard(
                title: l10n.adminSafetyTitle,
                rows: [
                  (l10n.adminSafetySos, s.safety.sos),
                  (l10n.adminSafetyCheckins, s.safety.checkins),
                  (l10n.adminSafetyDosesTaken, s.safety.dosesTaken),
                  (l10n.adminSafetyDosesMissed, s.safety.dosesMissed),
                  (l10n.adminSafetyZoneExits, s.safety.zoneExits),
                  (l10n.adminSafetySupport, s.safety.supportAlerts),
                ],
                note: l10n.adminSafetyNote,
              );
              final community = _ListCard(
                title: l10n.adminCommunityTitle,
                rows: [
                  (l10n.adminCommunityGroup, s.community.groupMessages),
                  (l10n.adminCommunityPrivate, s.community.privateMessages),
                  (l10n.adminCommunityFriends, s.community.newFriendships),
                  (l10n.adminCommunityOpened, s.community.reportsOpened),
                  (l10n.adminCommunityClosed, s.community.reportsClosed),
                ],
                note: l10n.adminCommunityNote,
              );
              if (box.maxWidth < 760) {
                return Column(
                  children: [
                    safety,
                    const SizedBox(height: AppTokens.gap),
                    community,
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: safety),
                    const SizedBox(width: AppTokens.gap),
                    Expanded(child: community),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppTokens.gap),
          Text(
            l10n.adminPrivacyNote,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: BabushkaColors.of(context).muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// "+3 vs previous 7 days", "3 fewer …", "Same as …", or nothing when either
/// number is hidden.
String? changeText(
  AppLocalizations l10n,
  int? now,
  int? before,
  String Function(int) more,
  String Function(int) fewer,
  String same,
) {
  if (now == null || before == null) return null;
  final d = now - before;
  if (d == 0) return same;
  return d > 0 ? more(d) : fewer(-d);
}

class _TopRow extends StatelessWidget {
  const _TopRow({required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final s = stats;
    final tiles = [
      _StatTile(
        label: l10n.adminPeopleTitle,
        value: countText(context, s.seniors),
        unit: l10n.adminRoleSeniors,
        lines: [
          '${countText(context, s.caregivers)} ${l10n.adminRoleCaregivers}',
          '${countText(context, s.admins)} ${l10n.adminRoleAdmins}',
          l10n.adminPausedCount(countText(context, s.suspended)),
        ],
      ),
      _StatTile(
        label: l10n.adminActive7d,
        value: countText(context, s.active7d),
        lines: [
          ?changeText(
            l10n,
            s.active7d,
            s.activePrev7d,
            l10n.adminMoreThanLastWeek,
            l10n.adminFewerThanLastWeek,
            l10n.adminSameAsLastWeek,
          ),
        ],
      ),
      _StatTile(
        label: l10n.adminLessons30d,
        value: countText(context, s.lessons30d),
        lines: [
          ?changeText(
            l10n,
            s.lessons30d,
            s.lessonsPrev30d,
            l10n.adminMoreThanLastMonth,
            l10n.adminFewerThanLastMonth,
            l10n.adminSameAsLastMonth,
          ),
        ],
      ),
      _StatTile(
        label: l10n.adminOpenReports,
        value: countText(context, s.openReports),
        lines: [
          s.openReports == 0
              ? l10n.adminNothingToReview
              : l10n.adminSeeModeration,
        ],
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final perRow = box.maxWidth >= 1000
            ? 4
            : box.maxWidth >= 520
            ? 2
            : 1;
        final width = (box.maxWidth - AppTokens.gap * (perRow - 1)) / perRow;
        return Wrap(
          spacing: AppTokens.gap,
          runSpacing: AppTokens.gap,
          children: [for (final t in tiles) SizedBox(width: width, child: t)],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    this.unit,
    this.lines = const [],
  });

  final String label;
  final String value;
  final String? unit;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return Semantics(
      container: true,
      child: AdminCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.bodyLarge?.copyWith(color: colors.muted)),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: text.headlineMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (unit != null)
                    TextSpan(text: ' $unit', style: text.bodyLarge),
                ],
              ),
            ),
            for (final line in lines) ...[
              const SizedBox(height: 4),
              Text(line, style: text.bodyMedium?.copyWith(color: colors.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.title, required this.rows, this.note});

  final String title;
  final List<(String, int?)> rows;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return AdminCard(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, n) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(flex: 3, child: Text(label, style: text.bodyLarge)),
                  const SizedBox(width: 12),
                  // "fewer than 5" wraps rather than overflowing.
                  Flexible(
                    flex: 2,
                    child: Text(
                      countText(context, n),
                      textAlign: TextAlign.end,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (note != null) ...[
            const SizedBox(height: 8),
            Text(note!, style: text.bodyMedium?.copyWith(color: colors.muted)),
          ],
        ],
      ),
    );
  }
}

class _CoursesCard extends StatelessWidget {
  const _CoursesCard({required this.courses});

  final List<CourseStat> courses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    return AdminCard(
      title: l10n.adminCoursesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (courses.isEmpty) Text(l10n.adminNoCourses, style: text.bodyLarge),
          for (final c in courses)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.divider)),
              ),
              child: Wrap(
                spacing: 24,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 320,
                    child: Text(c.title.of(lang), style: text.titleMedium),
                  ),
                  if (!c.published)
                    StatusLabel(
                      icon: Icons.edit_note_rounded,
                      label: l10n.adminDraft,
                      color: colors.muted,
                    ),
                  Text(l10n.adminStarted(countText(context, c.started))),
                  Text(l10n.adminFinished(countText(context, c.finished))),
                  Text(
                    c.averageScore == null
                        ? l10n.adminScoreHidden
                        : l10n.adminAverageScore(c.averageScore!),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.adminCoursesNote,
            style: text.bodyMedium?.copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}

/// People active each week, as a line. A week with 1 to 4 people (hidden)
/// is a hollow dot on its own, not joined to the line. Hover or tap a week
/// to read it; "Show the numbers" gives the same as a table.
class WeeklyActiveChart extends StatefulWidget {
  const WeeklyActiveChart({super.key, required this.weeks});

  final List<WeekCount> weeks;

  @override
  State<WeeklyActiveChart> createState() => _WeeklyActiveChartState();
}

class _WeeklyActiveChartState extends State<WeeklyActiveChart> {
  int? _selected;

  int _indexAt(double x, double width) {
    final n = widget.weeks.length;
    if (n <= 1) return 0;
    final step = (width - _ChartPainter.left - _ChartPainter.right) / (n - 1);
    return ((x - _ChartPainter.left) / step).round().clamp(0, n - 1);
  }

  String _weekLabel(BuildContext context, DateTime d) => DateFormat.MMMd(
    Localizations.localeOf(context).toLanguageTag(),
  ).format(d);

  String _reading(BuildContext context, WeekCount w) {
    final l10n = AppLocalizations.of(context);
    return l10n.adminWeekReading(
      _weekLabel(context, w.weekStart),
      w.people == null
          ? l10n.adminFewerThan5People
          : l10n.adminPeopleCount(w.people!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final weeks = widget.weeks;
    final selected = _selected;
    final summary = [
      l10n.adminActiveChartTitle,
      for (final w in weeks) _reading(context, w),
    ].join('. ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The reading of the week under the pointer, or the latest week.
        Text(
          weeks.isEmpty
              ? l10n.adminNoData
              : _reading(context, weeks[selected ?? weeks.length - 1]),
          style: text.titleMedium,
        ),
        const SizedBox(height: 8),
        Semantics(
          label: summary,
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, box) => MouseRegion(
              onHover: (e) => setState(
                () => _selected = _indexAt(e.localPosition.dx, box.maxWidth),
              ),
              onExit: (_) => setState(() => _selected = null),
              child: GestureDetector(
                onTapDown: (e) => setState(
                  () => _selected = _indexAt(e.localPosition.dx, box.maxWidth),
                ),
                child: CustomPaint(
                  size: Size(box.maxWidth, 240),
                  painter: _ChartPainter(
                    weeks: weeks,
                    selected: selected,
                    line: scheme.primary,
                    surface: scheme.surface,
                    grid: colors.divider,
                    ink: colors.muted,
                    labelStyle: text.bodySmall!.copyWith(color: colors.muted),
                    weekLabel: (d) => _weekLabel(context, d),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Key(filled: true, label: l10n.adminChartKeyCount),
            _Key(filled: false, label: l10n.adminChartKeyHidden),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.adminActiveMeaning,
          style: text.bodyMedium?.copyWith(color: colors.muted),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.adminShowNumbers),
          children: [
            Table(
              columnWidths: const {
                0: IntrinsicColumnWidth(),
                1: FlexColumnWidth(),
              },
              children: [
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 4, 24, 4),
                      child: Text(l10n.adminWeekOf, style: text.titleSmall),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(l10n.adminPeople, style: text.titleSmall),
                    ),
                  ],
                ),
                for (final w in weeks)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 4, 24, 4),
                        child: Text(_weekLabel(context, w.weekStart)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(countText(context, w.people)),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.filled, required this.label});

  final bool filled;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : null,
            border: Border.all(color: color, width: 2),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.weeks,
    required this.selected,
    required this.line,
    required this.surface,
    required this.grid,
    required this.ink,
    required this.labelStyle,
    required this.weekLabel,
  });

  static const left = 44.0;
  static const right = 16.0;
  static const top = 12.0;
  static const bottom = 28.0;

  /// Where a hidden week (1 to 4) is drawn: the middle of that range.
  static const hiddenValue = 2.5;

  final List<WeekCount> weeks;
  final int? selected;
  final Color line;
  final Color surface;
  final Color grid;
  final Color ink;
  final TextStyle labelStyle;
  final String Function(DateTime) weekLabel;

  void _label(Canvas canvas, String s, Offset at, {bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, right ? at - Offset(tp.width, tp.height / 2) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (weeks.isEmpty) return;
    final known = [for (final w in weeks) ?w.people];
    // A round top: 5, 10, 20, 50, 100, ...
    final peak = math.max(5, known.fold<int>(0, math.max));
    var top = 5;
    for (final step in [5, 10, 20, 25, 50]) {
      top = step;
      if (step >= peak) break;
    }
    while (top < peak) {
      top *= 2;
    }
    final plotW = size.width - left - right;
    final plotH = size.height - _ChartPainter.top - bottom;
    double x(int i) =>
        left + (weeks.length == 1 ? plotW / 2 : plotW * i / (weeks.length - 1));
    double y(double v) => _ChartPainter.top + plotH * (1 - v / top);

    // Recessive grid: 0, half, top.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final v in [0, top ~/ 2, top]) {
      canvas.drawLine(
        Offset(left, y(v.toDouble())),
        Offset(size.width - right, y(v.toDouble())),
        gridPaint,
      );
      _label(canvas, '$v', Offset(left - 8, y(v.toDouble())), right: true);
    }
    // Every other week along the bottom, and always the last.
    for (var i = 0; i < weeks.length; i++) {
      if (i.isOdd && i != weeks.length - 1) continue;
      if (i == weeks.length - 2) continue;
      _label(
        canvas,
        weekLabel(weeks[i].weekStart),
        Offset(x(i) - 18, size.height - bottom + 8),
      );
    }

    if (selected case final s?) {
      canvas.drawLine(
        Offset(x(s), _ChartPainter.top),
        Offset(x(s), size.height - bottom),
        Paint()
          ..color = ink
          ..strokeWidth = 1,
      );
    }

    // The line joins neighbouring weeks whose numbers are known.
    final linePaint = Paint()
      ..color = line
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (var i = 1; i < weeks.length; i++) {
      final a = weeks[i - 1].people;
      final b = weeks[i].people;
      if (a == null || b == null) continue;
      canvas.drawLine(
        Offset(x(i - 1), y(a.toDouble())),
        Offset(x(i), y(b.toDouble())),
        linePaint,
      );
    }
    for (var i = 0; i < weeks.length; i++) {
      final p = weeks[i].people;
      final at = Offset(x(i), y(p?.toDouble() ?? hiddenValue));
      final r = i == selected ? 6.0 : 4.5;
      // A surface ring keeps the dot clear of the line.
      canvas.drawCircle(at, r + 2, Paint()..color = surface);
      canvas.drawCircle(
        at,
        r,
        Paint()
          ..color = line
          ..style = p == null ? PaintingStyle.stroke : PaintingStyle.fill
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.weeks != weeks || old.selected != selected || old.line != line;
}
