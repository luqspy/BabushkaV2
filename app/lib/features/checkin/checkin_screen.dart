import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/models.dart';
import '../../core/clock.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../core/widgets/tappable_card.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_logic.dart';
import '../health/health_providers.dart';

/// Senior: the daily "I'm OK". One large button on its own screen; mood and
/// a note are optional and only offered afterwards (screen-patterns §4).
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  bool _busy = false;
  BackendError? _error;
  int? _mood;
  final _note = TextEditingController();
  bool _moodTouched = false;
  bool _saving = false;
  bool _saved = false;
  BackendError? _saveError;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _checkIn() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final backend = ref.read(backendProvider)!;
      await backend.checkIn(ref.read(clockProvider)());
      HapticFeedback.mediumImpact();
      ref.invalidate(seniorHealthProvider(backend.currentUserId!));
    } on BackendException catch (e) {
      setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveMood() async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final backend = ref.read(backendProvider)!;
      final note = _note.text.trim();
      await backend.updateCheckIn(
        ref.read(clockProvider)(),
        mood: _mood,
        note: note.isEmpty ? null : note,
      );
      ref.invalidate(seniorHealthProvider(backend.currentUserId!));
      setState(() => _saved = true);
    } on BackendException catch (e) {
      setState(() => _saveError = e.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = BabushkaColors.of(context);
    final now = ref.watch(clockProvider)();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final health = watchMyHealth(ref);
    final family = [
      for (final link in ref.watch(linksProvider).value ?? const <Link>[])
        if (link.canReceiveAlerts) link.otherName,
    ];
    final names = family.join(', ');
    final firstName = ref.watch(profileProvider).value?.fullName ?? '';

    final dateLine = DateFormat('EEEE, d MMMM', locale).format(now);

    if (health == null || health.isLoading && !health.hasValue) {
      return AppPage(
        lead: dateLine,
        title: l10n.tileImOk,
        children: const [Center(child: CircularProgressIndicator())],
      );
    }
    if (health.hasError && !health.hasValue) {
      return AppPage(
        lead: dateLine,
        title: l10n.tileImOk,
        children: [
          ErrorPanel(errorText(l10n, health.error)),
          const SizedBox(height: AppTokens.gap),
          FilledButton(
            onPressed: () => ref.invalidate(seniorHealthProvider),
            child: Text(l10n.tryAgain),
          ),
        ],
      );
    }

    final today = checkInToday(health.requireValue, now);
    if (today.state != CheckInState.done) {
      return AppPage(
        lead: dateLine,
        title: l10n.tileImOk,
        children: [
          Text(
            family.isEmpty ? l10n.checkInAskNoFamily : l10n.checkInAsk(names),
            style: text.bodyLarge,
          ),
          const SizedBox(height: AppTokens.gap * 1.5),
          _BigOkButton(busy: _busy, onPressed: _checkIn),
          if (_error != null) ...[
            const SizedBox(height: AppTokens.gap),
            ErrorPanel(backendErrorText(l10n, _error!)),
          ],
        ],
      );
    }

    final checkIn = today.checkIn!;
    _mood ??= _moodTouched ? null : checkIn.mood;
    if (!_moodTouched && _note.text.isEmpty && checkIn.note != null) {
      _note.text = checkIn.note!;
    }
    final moods = [
      (5, l10n.moodVeryGood),
      (4, l10n.moodGood),
      (3, l10n.moodOkay),
      (2, l10n.moodNotGood),
      (1, l10n.moodBad),
    ];

    return AppPage(
      lead: dateLine,
      title: l10n.tileImOk,
      children: [
        Semantics(
          liveRegion: true,
          child: InfoPanel(
            icon: Icons.check_circle_rounded,
            tone: BadgeTone.teal,
            title: firstName.isEmpty
                ? l10n.checkInThanksPlain
                : l10n.checkInThanks(firstName),
            body: [
              family.isEmpty
                  ? l10n.checkInDoneNoFamily
                  : l10n.checkInDoneFamily(names),
              l10n.checkedInAt(clockText(context, checkIn.createdAt)),
            ].join('\n'),
          ),
        ),
        const SizedBox(height: AppTokens.gap * 1.5),
        Semantics(
          header: true,
          child: Text(l10n.moodQuestion, style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.optional,
          style: text.bodyLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppTokens.gap),
        for (final (value, label) in moods) ...[
          ChoiceCard(
            label: label,
            selected: _mood == value,
            onTap: () => setState(() {
              _moodTouched = true;
              _saved = false;
              _mood = _mood == value ? null : value;
            }),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: AppTokens.gap * 0.5),
        TextField(
          controller: _note,
          maxLength: 500,
          minLines: 2,
          maxLines: 5,
          onChanged: (_) => setState(() {
            _moodTouched = true;
            _saved = false;
          }),
          decoration: InputDecoration(
            labelText: l10n.checkInNoteLabel,
            hintText: l10n.checkInNoteHint,
          ),
        ),
        const SizedBox(height: AppTokens.gap),
        BusyButton(
          label: l10n.save,
          busyLabel: l10n.saving,
          busy: _saving,
          icon: Icons.check_rounded,
          onPressed: _saveMood,
        ),
        if (_saveError != null) ...[
          const SizedBox(height: AppTokens.gap),
          ErrorPanel(backendErrorText(l10n, _saveError!)),
        ],
        if (_saved) ...[
          const SizedBox(height: AppTokens.gap),
          Semantics(
            liveRegion: true,
            child: InfoPanel(
              icon: Icons.check_rounded,
              tone: BadgeTone.teal,
              body: family.isEmpty ? l10n.saved : l10n.savedFamilySees(names),
            ),
          ),
        ],
        const SizedBox(height: AppTokens.gap),
        OutlinedButton.icon(
          onPressed: () => context.go('/senior'),
          icon: const Icon(Icons.home_rounded),
          label: Text(l10n.backToHome),
        ),
      ],
    );
  }
}

/// The one big green button: 96dp tall, the whole width.
class _BigOkButton extends StatelessWidget {
  const _BigOkButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = BabushkaColors.of(context);
    final onColor = Theme.of(context).colorScheme.onPrimary;
    return Semantics(
      liveRegion: busy,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: colors.success,
          minimumSize: const Size.fromHeight(AppTokens.minTouchTarget * 1.5),
          textStyle: Theme.of(context).textTheme.headlineSmall,
        ),
        onPressed: busy ? () {} : onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              SizedBox.square(
                dimension: 32,
                child: CircularProgressIndicator(color: onColor),
              )
            else
              const Icon(Icons.check_circle_rounded, size: 40),
            const SizedBox(width: AppTokens.gap),
            Flexible(child: Text(busy ? l10n.sending : l10n.tileImOk)),
          ],
        ),
      ),
    );
  }
}
