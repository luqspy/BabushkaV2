import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/location_models.dart';
import '../../core/backend/models.dart';
import '../../core/location/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/error_panel.dart';
import '../../core/widgets/info_panel.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';
import '../health/health_providers.dart';

/// Malaysia's emergency number (police, ambulance, fire).
const emergencyNumber = '999';

enum _Phase { checking, countdown, sending, active, failed, ended }

/// Senior: what happens after holding SOS (screen-patterns §2).
///
/// 1. A full red screen counts down from 10 with one huge Cancel button, so
///    a mistaken press alerts no one.
/// 2. The alert is saved; caregivers who receive alerts see it in their app.
/// 3. Large Call buttons for each of them and for 999, and "I'm safe now"
///    (confirmed) to end it.
/// If an SOS is already open (the app was closed meanwhile), it skips
/// straight to step 3.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  static const countdownSeconds = 10;

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  _Phase _phase = _Phase.checking;
  int _left = SosScreen.countdownSeconds;
  Timer? _timer;
  String? _sosId;
  DateTime? _sentAt;
  BackendError? _error;
  bool _ending = false;

  /// The phone's position, found during the countdown. Only when the phone
  /// already allows location: an emergency is no time for a permission
  /// prompt.
  Future<LocationFix?>? _fix;

  /// Whether the open SOS carries a position (said on screen, never assumed).
  bool _located = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final backend = ref.read(backendProvider)!;
    try {
      final health = await ref.read(
        seniorHealthProvider(backend.currentUserId!).future,
      );
      final open = health.openSos;
      if (!mounted) return;
      if (open != null) {
        setState(() {
          _sosId = open.id;
          _sentAt = open.createdAt;
          _located = open.location != null;
          _phase = _Phase.active;
        });
        return;
      }
    } catch (_) {
      // Can't tell whether one is open: count down anyway; raise_sos returns
      // the open one if there is.
    }
    if (!mounted) return;
    _fix = _locate();
    setState(() => _phase = _Phase.countdown);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left <= 1) {
        t.cancel();
        _send();
      } else {
        setState(() => _left--);
      }
    });
  }

  void _cancel() {
    _timer?.cancel();
    HapticFeedback.selectionClick();
    context.go('/senior');
  }

  Future<LocationFix?> _locate() async {
    final service = ref.read(locationServiceProvider);
    try {
      if (await service.access() != LocationAccess.allowed) return null;
      return await service.current(timeLimit: const Duration(seconds: 9));
    } on Object {
      return null;
    }
  }

  Future<void> _send() async {
    setState(() {
      _phase = _Phase.sending;
      _error = null;
    });
    final backend = ref.read(backendProvider)!;
    LocationFix? fix;
    try {
      // Never hold up the alert for the position: at most 2 more seconds.
      fix = await _fix?.timeout(
        const Duration(seconds: 2),
        onTimeout: () => null,
      );
    } on Object {
      fix = null;
    }
    try {
      final id = await backend.raiseSos(at: fix);
      HapticFeedback.heavyImpact();
      ref.invalidate(seniorHealthProvider(backend.currentUserId!));
      if (!mounted) return;
      setState(() {
        _sosId = id;
        _sentAt = DateTime.now();
        _located = fix != null;
        _phase = _Phase.active;
      });
    } on BackendException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.error;
          _phase = _Phase.failed;
        });
      }
    }
  }

  Future<void> _imSafe() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.sosEndTitle),
        content: Text(l10n.sosEndBody),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.sosKeepOn),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.sosImSafe),
          ),
        ],
      ),
    );
    if (confirmed != true || _sosId == null) return;
    setState(() {
      _ending = true;
      _error = null;
    });
    final backend = ref.read(backendProvider)!;
    try {
      await backend.resolveSos(_sosId!);
      ref.invalidate(seniorHealthProvider(backend.currentUserId!));
      if (mounted) setState(() => _phase = _Phase.ended);
    } on BackendException catch (e) {
      if (mounted) setState(() => _error = e.error);
    } finally {
      if (mounted) setState(() => _ending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alerted = [
      for (final link in ref.watch(linksProvider).value ?? const <Link>[])
        if (link.canReceiveAlerts) link,
    ];
    final names = alerted.map((l) => l.otherName).join(', ');

    return switch (_phase) {
      _Phase.checking => AppPage(
        title: l10n.sosButton,
        children: const [Center(child: CircularProgressIndicator())],
      ),
      _Phase.countdown || _Phase.sending => _RedCountdown(
        seconds: _left,
        sending: _phase == _Phase.sending,
        message: alerted.isEmpty
            ? l10n.sosCountdownNoFamily(_left)
            : l10n.sosCountdown(names, _left),
        onCancel: _cancel,
      ),
      _Phase.failed => AppPage(
        title: l10n.sosButton,
        children: [
          ErrorPanel(l10n.sosFailed),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(backendErrorText(l10n, _error!)),
          ],
          const SizedBox(height: AppTokens.gap),
          FilledButton(onPressed: _send, child: Text(l10n.tryAgain)),
          const SizedBox(height: AppTokens.gap),
          _CallButton(name: emergencyNumber, phone: emergencyNumber),
        ],
      ),
      _Phase.active => AppPage(
        title: l10n.sosActiveTitle,
        showSettings: false,
        children: [
          Semantics(
            liveRegion: true,
            child: InfoPanel(
              icon: Icons.emergency_rounded,
              tone: BadgeTone.amber,
              title: alerted.isEmpty
                  ? l10n.sosSentNoFamily
                  : l10n.sosSentTo(names),
              body: [
                if (_sentAt != null)
                  l10n.sosSentAt(clockText(context, _sentAt!)),
                alerted.isEmpty ? l10n.sosNoFamilyBody : l10n.sosSeenInApp,
                if (alerted.isNotEmpty)
                  _located ? l10n.sosLocationSent : l10n.sosLocationNotSent,
              ].join('\n'),
            ),
          ),
          const SizedBox(height: AppTokens.gap * 1.5),
          for (final link in alerted)
            if (link.otherPhone != null) ...[
              _CallButton(name: link.otherName, phone: link.otherPhone!),
              const SizedBox(height: AppTokens.gap),
            ],
          _CallButton(name: emergencyNumber, phone: emergencyNumber),
          const SizedBox(height: AppTokens.gap * 2),
          if (_error != null) ...[
            ErrorPanel(backendErrorText(l10n, _error!)),
            const SizedBox(height: AppTokens.gap),
          ],
          OutlinedButton.icon(
            onPressed: _ending ? () {} : _imSafe,
            icon: const Icon(Icons.check_circle_rounded),
            label: Text(_ending ? l10n.saving : l10n.sosImSafe),
          ),
        ],
      ),
      _Phase.ended => AppPage(
        title: l10n.sosEndedTitle,
        children: [
          Semantics(
            liveRegion: true,
            child: InfoPanel(
              icon: Icons.check_circle_rounded,
              tone: BadgeTone.teal,
              body: alerted.isEmpty
                  ? l10n.sosEndedBodyNoFamily
                  : l10n.sosEndedBody(names),
            ),
          ),
          const SizedBox(height: AppTokens.gap),
          FilledButton.icon(
            onPressed: () => context.go('/senior'),
            icon: const Icon(Icons.home_rounded),
            label: Text(l10n.backToHome),
          ),
        ],
      ),
    };
  }
}

/// Full red screen: the countdown in very large type and one huge white
/// Cancel button. No alarm sound on the senior's phone (it causes panic).
class _RedCountdown extends StatelessWidget {
  const _RedCountdown({
    required this.seconds,
    required this.sending,
    required this.message,
    required this.onCancel,
  });

  final int seconds;
  final bool sending;
  final String message;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final on = scheme.onError;
    return Scaffold(
      backgroundColor: scheme.error,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppTokens.pagePadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppTokens.pagePadding * 2,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(Icons.emergency_rounded, color: on, size: 64),
                      const SizedBox(height: AppTokens.gap),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          sending ? l10n.sosSending : message,
                          textAlign: TextAlign.center,
                          style: text.headlineMedium?.copyWith(color: on),
                        ),
                      ),
                      if (!sending) ...[
                        const SizedBox(height: AppTokens.gap),
                        ExcludeSemantics(
                          child: Text(
                            '$seconds',
                            textAlign: TextAlign.center,
                            style: text.displayLarge?.copyWith(
                              color: on,
                              fontSize: 96,
                            ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: AppTokens.gap),
                        Center(child: CircularProgressIndicator(color: on)),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppTokens.gap * 2),
                  if (!sending)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTokens.surface,
                        foregroundColor: AppTokens.ink,
                        minimumSize: const Size.fromHeight(
                          AppTokens.minTouchTarget * 1.5,
                        ),
                        textStyle: text.headlineSmall,
                      ),
                      onPressed: onCancel,
                      icon: const Icon(Icons.close_rounded, size: 36),
                      label: Text(l10n.sosCancel),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A large Call button that opens the phone's dialler.
class _CallButton extends StatelessWidget {
  const _CallButton({required this.name, required this.phone});

  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEmergency = phone == emergencyNumber;
    return FilledButton.icon(
      style: isEmergency
          ? FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            )
          : null,
      onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
      icon: const Icon(Icons.call_rounded),
      label: Text(isEmergency ? l10n.callEmergency : l10n.callPerson(name)),
    );
  }
}
