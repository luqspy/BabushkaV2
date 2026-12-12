import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/health_models.dart';
import '../../core/backend/models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/reveal_problem.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';

/// Add a medicine, or change or stop one ([medicineId] set). Used by the
/// senior and by caregivers with health access. One question per block,
/// every field labelled, and the save button says what it does (G15, G16).
class MedicineFormScreen extends ConsumerStatefulWidget {
  const MedicineFormScreen({
    super.key,
    required this.seniorId,
    this.medicineId,
  });

  final String seniorId;
  final String? medicineId;

  @override
  ConsumerState<MedicineFormScreen> createState() => _MedicineFormScreenState();
}

class _MedicineFormScreenState extends ConsumerState<MedicineFormScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _nameKey = GlobalKey();
  final _problemKey = GlobalKey();
  final _saveKey = GlobalKey();
  final _dosage = TextEditingController();
  final _instructions = TextEditingController();
  PillColour? _colour;
  PillLook? _look;
  final _times = <int>[];
  var _days = {...everyDay};
  bool _someDays = false;
  bool _loaded = false;
  bool _busy = false;
  bool _stopping = false;
  bool _tried = false;
  BackendError? _error;

  bool get _isNew => widget.medicineId == null;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    _dosage.dispose();
    _instructions.dispose();
    super.dispose();
  }

  void _load(Medicine? m) {
    if (_loaded) return;
    _loaded = true;
    if (m == null) {
      _times.add(8 * 60);
      return;
    }
    _name.text = m.name;
    _dosage.text = m.dosage ?? '';
    _instructions.text = m.instructions ?? '';
    _colour = m.colour;
    _look = m.look;
    _times.addAll(m.times.map((t) => t.minutes));
    if (m.times.isNotEmpty) _days = {...m.times.first.days};
    _someDays = _days.length < 7;
  }

  Future<void> _pickTime({int? index}) async {
    final start = index == null ? 8 * 60 : _times[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
      initialEntryMode: TimePickerEntryMode.dial,
    );
    if (picked == null) return;
    final minutes = picked.hour * 60 + picked.minute;
    setState(() {
      if (index == null) {
        if (!_times.contains(minutes)) _times.add(minutes);
      } else {
        _times[index] = minutes;
      }
      _times.sort();
    });
  }

  String? get _problem {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) return l10n.medicineNameRequired;
    if (_times.isEmpty) return l10n.medicineTimeRequired;
    if (_days.isEmpty) return l10n.medicineDaysRequired;
    return null;
  }

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_problem != null) {
      final noName = _name.text.trim().isEmpty;
      revealProblem(
        target: noName ? _nameKey : _problemKey,
        anchor: _saveKey,
        focus: noName ? _nameFocus : null,
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(backendProvider)!
          .saveMedicine(
            MedicineDraft(
              id: widget.medicineId,
              seniorId: widget.seniorId,
              name: _name.text.trim(),
              dosage: _dosage.text.trim(),
              instructions: _instructions.text.trim(),
              // A picked picture sets the colour too; with "None of these"
              // an older medicine keeps the colour it had.
              colour: _look?.colour ?? _colour,
              look: _look,
              timesInMinutes: _times.toSet().toList(),
              days: _someDays ? _days : everyDay,
            ),
          );
      ref.invalidate(seniorHealthProvider(widget.seniorId));
      if (mounted) context.pop();
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop(Medicine medicine) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.stopMedicineTitle(medicine.name)),
        content: Text(l10n.stopMedicineBody),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.keepMedicine),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.stopMedicine),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _stopping = true;
      _error = null;
    });
    try {
      await ref.read(backendProvider)!.stopMedicine(medicine.id);
      ref.invalidate(seniorHealthProvider(widget.seniorId));
      if (mounted) context.pop();
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _stopping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final health = ref.watch(seniorHealthProvider(widget.seniorId));
    final title = _isNew ? l10n.addMedicine : l10n.changeMedicine;

    if (!health.hasValue) {
      return AppPage(
        title: title,
        children: [
          if (health.hasError) ...[
            ErrorPanel(errorText(l10n, health.error)),
            const SizedBox(height: AppTokens.gap),
            FilledButton(
              onPressed: () =>
                  ref.invalidate(seniorHealthProvider(widget.seniorId)),
              child: Text(l10n.tryAgain),
            ),
          ] else
            const Center(child: CircularProgressIndicator()),
        ],
      );
    }

    final medicine = _isNew
        ? null
        : health.requireValue.medicines
              .where((m) => m.id == widget.medicineId)
              .firstOrNull;
    if (!_isNew && medicine == null && !_loaded) {
      return AppPage(
        title: title,
        children: [ErrorPanel(l10n.medicineNotFound)],
      );
    }
    _load(medicine);

    Widget heading(String label, {String? hint}) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(label, style: text.titleLarge)),
          if (hint != null)
            Text(hint, style: text.bodyLarge?.copyWith(color: colors.muted)),
        ],
      ),
    );

    final problem = _tried ? _problem : null;

    return AppPage(
      title: title,
      children: [
        TextField(
          key: _nameKey,
          controller: _name,
          focusNode: _nameFocus,
          maxLength: 120,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.medicineNameLabel,
            hintText: l10n.medicineNameHint,
            errorText: _tried && _name.text.trim().isEmpty
                ? l10n.medicineNameRequired
                : null,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _dosage,
          maxLength: 120,
          decoration: InputDecoration(
            labelText: l10n.medicineDoseLabel,
            hintText: l10n.medicineDoseHint,
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        heading(l10n.pillLookLabel, hint: l10n.pillLookHint),
        _PillLookGrid(
          selected: _look,
          onSelected: (look) => setState(() => _look = look),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        heading(l10n.medicineTimesLabel, hint: l10n.medicineTimesHint),
        for (var i = 0; i < _times.length; i++) ...[
          _TimeRow(
            time: minutesText(context, _times[i]),
            onChange: () => _pickTime(index: i),
            onRemove: _times.length > 1
                ? () => setState(() => _times.removeAt(i))
                : null,
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton.icon(
          onPressed: _pickTime,
          icon: const Icon(Icons.add_alarm_rounded),
          label: Text(l10n.addTime),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        heading(l10n.medicineDaysLabel),
        ChoiceCard(
          label: l10n.everyDay,
          selected: !_someDays,
          onTap: () => setState(() => _someDays = false),
        ),
        const SizedBox(height: 12),
        ChoiceCard(
          label: l10n.onlySomeDays,
          selected: _someDays,
          onTap: () => setState(() {
            _someDays = true;
            if (_days.length == 7) _days = {};
          }),
        ),
        if (_someDays) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  selected: _days.contains(d),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: Text(weekdayName(context, d)),
                  onSelected: (on) => setState(() {
                    on ? _days.add(d) : _days.remove(d);
                  }),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppTokens.gap * 1.5),
        TextField(
          controller: _instructions,
          maxLength: 500,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(
            labelText: l10n.medicineNotesLabel,
            hintText: l10n.medicineNotesHint,
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        if (problem != null) ...[
          ErrorPanel(problem, key: _problemKey),
          const SizedBox(height: AppTokens.gap),
        ],
        if (_error != null) ...[
          ErrorPanel(backendErrorText(l10n, _error!)),
          const SizedBox(height: AppTokens.gap),
        ],
        BusyButton(
          key: _saveKey,
          label: _isNew ? l10n.addMedicine : l10n.saveChanges,
          busyLabel: l10n.saving,
          busy: _busy,
          icon: Icons.check_rounded,
          onPressed: _save,
        ),
        if (medicine != null) ...[
          const SizedBox(height: AppTokens.gap * 2),
          InfoPanel(
            icon: Icons.info_outline_rounded,
            tone: BadgeTone.neutral,
            body: l10n.stopMedicineHint,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: _stopping ? () {} : () => _stop(medicine),
            icon: const Icon(Icons.block_rounded),
            label: Text(_stopping ? l10n.saving : l10n.stopMedicine),
          ),
        ],
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({required this.time, required this.onChange, this.onRemove});

  final String time;
  final VoidCallback onChange;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          label: l10n.timeLabel(time),
          excludeSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 120),
            child: Text(time, style: text.headlineSmall),
          ),
        ),
        OutlinedButton(onPressed: onChange, child: Text(l10n.changeTime(time))),
        if (onRemove != null)
          TextButton(onPressed: onRemove, child: Text(l10n.removeTime(time))),
      ],
    );
  }
}

/// "Which looks most like your pill?": one choice, as large picture tiles
/// with their name written under each (two per row, one per row at large
/// text). The last tile is "None of these".
class _PillLookGrid extends StatelessWidget {
  const _PillLookGrid({required this.selected, required this.onSelected});

  final PillLook? selected;
  final ValueChanged<PillLook?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = constraints.maxWidth / scale >= 300 ? 2 : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final look in [...PillLook.values, null])
              SizedBox(
                width: width,
                child: _PillLookTile(
                  look: look,
                  label: look == null
                      ? l10n.pillLookNone
                      : pillLookName(l10n, look),
                  selected: selected == look,
                  onTap: () => onSelected(look),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PillLookTile extends StatelessWidget {
  const _PillLookTile({
    required this.look,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final PillLook? look;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return TappableCard(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: look == null
                ? const SizedBox(
                    height: 104,
                    child: Icon(Icons.help_outline_rounded, size: 48),
                  )
                : PillPicture(look!, 104),
          ),
          const SizedBox(height: 8),
          Text(label, style: text.titleMedium, textAlign: TextAlign.center),
          if (selected) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_rounded, color: scheme.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.chosen,
                    style: text.titleMedium?.copyWith(color: scheme.primary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
