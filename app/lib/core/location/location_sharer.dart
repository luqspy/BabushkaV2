import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/location/location_logic.dart';
import '../../features/location/location_providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../backend/backend.dart';
import '../backend/location_models.dart';
import '../backend/models.dart';
import '../clock.dart';
import '../models/user_role.dart';
import '../settings/settings_controller.dart';
import 'location_service.dart';

/// Sends the senior's position while (and only while) at least one family
/// member may see it and the phone allows it. Runs above every screen, like
/// the reminders, so it works whichever screen is open.
///
/// - A new position is sent when the senior has moved about 50 m, and at
///   least every 15 minutes while standing still, so "last seen" stays fresh.
/// - On Android, sharing in the background shows a notification that cannot
///   be swiped away ("Babushka is sharing your location"); on iPhones the
///   blue location indicator. In a browser, only while the page is open.
/// - Turning Location off for everyone stops it at once; the server also
///   refuses positions then.
class LocationSharer extends ConsumerStatefulWidget {
  const LocationSharer({super.key, required this.child});

  final Widget child;

  static const minMove = 50.0;
  static const minGap = Duration(minutes: 5);
  static const heartbeat = Duration(minutes: 15);

  @override
  ConsumerState<LocationSharer> createState() => _LocationSharerState();
}

class _LocationSharerState extends ConsumerState<LocationSharer> {
  late final AppLifecycleListener _life;
  StreamSubscription<LocationFix>? _positions;
  Timer? _heartbeat;

  /// What is running now (user, language and names), or null when stopped.
  String? _running;
  LocationFix? _lastSent;
  DateTime? _lastSentAt;

  @override
  void initState() {
    super.initState();
    // Coming back from the phone's settings may have changed the permission.
    _life = AppLifecycleListener(
      onResume: () => ref.invalidate(locationAccessProvider),
    );
  }

  @override
  void dispose() {
    _life.dispose();
    _stop();
    super.dispose();
  }

  void _stop() {
    _positions?.cancel();
    _positions = null;
    _heartbeat?.cancel();
    _heartbeat = null;
    _running = null;
  }

  void _start(String key, SharingNotice notice) {
    _stop();
    _running = key;
    final service = ref.read(locationServiceProvider);
    _positions = service.watch(notice).listen(_send, onError: (_) {});
    _heartbeat = Timer.periodic(LocationSharer.heartbeat, (_) async {
      final fix = await service.current();
      if (fix != null) await _send(fix, force: true);
    });
    unawaited(
      service.current().then((fix) {
        if (fix != null) _send(fix, force: true);
      }),
    );
  }

  Future<void> _send(LocationFix fix, {bool force = false}) async {
    if (_running == null) return;
    final now = ref.read(clockProvider)();
    final last = _lastSent;
    if (!force &&
        last != null &&
        distanceM(last.point, fix.point) < LocationSharer.minMove &&
        now.difference(_lastSentAt!) < LocationSharer.minGap) {
      return;
    }
    final backend = ref.read(backendProvider);
    if (backend == null) return;
    try {
      final battery = await ref.read(locationServiceProvider).batteryPercent();
      await backend.reportLocation(fix, batteryPct: battery);
      _lastSent = fix;
      _lastSentAt = now;
    } on BackendException {
      // Offline or no longer shared: the next reading tries again.
    }
  }

  void _sync() {
    final id = ref.watch(authUserIdProvider).value;
    final role = ref.watch(profileProvider).value?.role;
    final backend = ref.watch(backendProvider);
    if (backend == null || id == null || role != UserRole.senior) {
      if (_running != null) scheduleMicrotask(_stop);
      return;
    }
    final names = sharingWith(
      ref.watch(linksProvider).value ?? const [],
    ).map((l) => l.otherName).toList();
    final allowed =
        names.isNotEmpty &&
        ref.watch(locationAccessProvider).value == LocationAccess.allowed;
    if (!allowed) {
      if (_running != null) scheduleMicrotask(_stop);
      return;
    }
    final locale = ref.watch(settingsProvider).locale;
    final key = '$id|${locale.languageCode}|${names.join(',')}';
    if (key == _running) return;
    final l10n = lookupAppLocalizations(locale);
    final notice = SharingNotice(
      title: l10n.sharingNoticeTitle,
      body: l10n.sharingNoticeBody(names.join(', ')),
    );
    scheduleMicrotask(() => _start(key, notice));
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    return widget.child;
  }
}
