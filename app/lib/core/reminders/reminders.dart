import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// One reminder to ring at [minutes] after midnight, every day or only on
/// [days] (1 = Monday). [title] and [body] are already in the senior's
/// language: "Metformin 500 mg" / "White pill. Take with food".
@immutable
class ReminderSlot {
  const ReminderSlot({
    required this.timeId,
    required this.minutes,
    required this.days,
    required this.title,
    required this.body,
  });

  final String timeId;
  final int minutes;
  final Set<int> days;
  final String title;
  final String body;
}

/// The words on the reminder's buttons, in the senior's language.
@immutable
class ReminderLabels {
  const ReminderLabels({
    required this.channelName,
    required this.alertChannelName,
    required this.taken,
    required this.snooze,
  });

  final String channelName;
  final String alertChannelName;
  final String taken;
  final String snooze;
}

/// What the person tapped on a notification.
enum ReminderAction { open, taken, snooze }

@immutable
class ReminderTap {
  const ReminderTap({required this.action, required this.payload});

  final ReminderAction action;

  /// For a dose: `{"kind": "dose", "timeId", "minutes", "title", "body"}`.
  /// For an SOS alert on a caregiver's phone: `{"kind": "sos", "seniorId"}`.
  final Map<String, dynamic> payload;

  String? get kind => payload['kind'] as String?;
}

/// Medicine reminders and on-phone alerts. On Android and iOS they ring even
/// when Babushka is closed ([LocalReminders]); the web build cannot schedule
/// them, and says so ([isSupported] is false).
abstract interface class Reminders {
  bool get isSupported;

  /// Gets ready and starts listening for taps, including the tap that
  /// opened the app. Called once when the app starts.
  Future<void> start(ReminderLabels labels);

  Future<bool> hasPermission();

  /// Shows the system "Allow notifications?" prompt. Call it only after a
  /// screen has explained why (just-in-time, see screen-patterns §6).
  Future<bool> requestPermission();

  /// Replaces every medicine reminder with [slots].
  Future<void> schedule(List<ReminderSlot> slots, ReminderLabels labels);

  /// Rings once in [after] (the "Remind me in 10 min" button).
  Future<void> snooze(ReminderTap tap, ReminderLabels labels, Duration after);

  /// Shows a notification now: a test reminder, or an SOS alert.
  Future<void> showNow({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required ReminderLabels labels,
    bool urgent = false,
  });

  /// Taps on notifications, including the one that opened the app.
  Stream<ReminderTap> get taps;
}

final remindersProvider = Provider<Reminders>((ref) {
  final reminders = kIsWeb ? const UnsupportedReminders() : LocalReminders();
  return reminders;
});

/// The web build: nothing can ring, and the screens say so.
class UnsupportedReminders implements Reminders {
  const UnsupportedReminders();

  @override
  bool get isSupported => false;

  @override
  Future<void> start(ReminderLabels labels) async {}

  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<void> schedule(
    List<ReminderSlot> slots,
    ReminderLabels labels,
  ) async {}

  @override
  Future<void> snooze(
    ReminderTap tap,
    ReminderLabels labels,
    Duration after,
  ) async {}

  @override
  Future<void> showNow({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required ReminderLabels labels,
    bool urgent = false,
  }) async {}

  @override
  Stream<ReminderTap> get taps => const Stream.empty();
}

/// Android and iOS, with flutter_local_notifications.
class LocalReminders implements Reminders {
  LocalReminders([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<ReminderTap>.broadcast();
  Future<void>? _ready;
  ReminderLabels? _iosLabels;

  static const _doseChannel = 'medicine';
  static const _alertChannel = 'alerts';
  static const _doseCategory = 'dose';
  static const _snoozeId = 900000;
  static const _nowId = 950000;

  @override
  bool get isSupported => true;

  @override
  Stream<ReminderTap> get taps => _taps.stream;

  Future<void> _init(ReminderLabels labels) {
    _iosLabels ??= labels;
    return _ready ??= () async {
      tz_data.initializeTimeZones();
      try {
        final zone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(zone.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));
      }
      final ios = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: [
          DarwinNotificationCategory(
            _doseCategory,
            actions: [
              DarwinNotificationAction.plain(
                ReminderAction.taken.name,
                _iosLabels!.taken,
                options: {DarwinNotificationActionOption.foreground},
              ),
              DarwinNotificationAction.plain(
                ReminderAction.snooze.name,
                _iosLabels!.snooze,
                options: {DarwinNotificationActionOption.foreground},
              ),
            ],
          ),
        ],
      );
      await _plugin.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: ios,
        ),
        onDidReceiveNotificationResponse: _onResponse,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp ?? false) {
        if (response != null) scheduleMicrotask(() => _onResponse(response));
      }
    }();
  }

  @override
  Future<void> start(ReminderLabels labels) => _init(labels);

  void _onResponse(NotificationResponse response) {
    final raw = response.payload;
    if (raw == null) return;
    final payload = jsonDecode(raw) as Map<String, dynamic>;
    final action =
        ReminderAction.values
            .where((a) => a.name == response.actionId)
            .firstOrNull ??
        ReminderAction.open;
    _taps.add(ReminderTap(action: action, payload: payload));
  }

  NotificationDetails _doseDetails(ReminderLabels labels) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _doseChannel,
          labels.channelName,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          actions: [
            AndroidNotificationAction(
              ReminderAction.taken.name,
              labels.taken,
              showsUserInterface: true,
            ),
            AndroidNotificationAction(
              ReminderAction.snooze.name,
              labels.snooze,
              showsUserInterface: true,
            ),
          ],
        ),
        iOS: const DarwinNotificationDetails(
          categoryIdentifier: _doseCategory,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      );

  Future<AndroidScheduleMode> _mode() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return AndroidScheduleMode.exactAllowWhileIdle;
    final exact = await android.canScheduleExactNotifications() ?? false;
    // Without the exact-alarm permission Android may ring a few minutes late.
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  @override
  Future<bool> hasPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.areNotificationsEnabled() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final options = await ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission() ?? false;
      if (granted && !(await android.canScheduleExactNotifications() ?? true)) {
        await android.requestExactAlarmsPermission();
      }
      return granted;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> schedule(List<ReminderSlot> slots, ReminderLabels labels) async {
    await _init(labels);
    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (p.id < _snoozeId) await _plugin.cancel(id: p.id);
    }
    final mode = await _mode();
    final details = _doseDetails(labels);
    final now = tz.TZDateTime.now(tz.local);
    var id = 1;
    for (final slot in slots) {
      final daily = slot.days.length == 7;
      for (final weekday in daily ? [0] : (slot.days.toList()..sort())) {
        var at = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          slot.minutes ~/ 60,
          slot.minutes % 60,
        );
        if (!daily) {
          while (at.weekday != weekday) {
            at = at.add(const Duration(days: 1));
          }
        }
        if (!at.isAfter(now)) {
          at = at.add(Duration(days: daily ? 1 : 7));
        }
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: mode,
          title: slot.title,
          body: slot.body,
          payload: jsonEncode({
            'kind': 'dose',
            'timeId': slot.timeId,
            'minutes': slot.minutes,
            'title': slot.title,
            'body': slot.body,
          }),
          matchDateTimeComponents: daily
              ? DateTimeComponents.time
              : DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  @override
  Future<void> snooze(
    ReminderTap tap,
    ReminderLabels labels,
    Duration after,
  ) async {
    await _init(labels);
    await _plugin.zonedSchedule(
      id: _snoozeId + (tap.payload['minutes'] as int? ?? 0),
      scheduledDate: tz.TZDateTime.now(tz.local).add(after),
      notificationDetails: _doseDetails(labels),
      androidScheduleMode: await _mode(),
      title: tap.payload['title'] as String?,
      body: tap.payload['body'] as String?,
      payload: jsonEncode(tap.payload),
    );
  }

  @override
  Future<void> showNow({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required ReminderLabels labels,
    bool urgent = false,
  }) async {
    await _init(labels);
    await _plugin.show(
      id: _nowId + DateTime.now().millisecondsSinceEpoch % 10000,
      title: title,
      body: body,
      payload: jsonEncode(payload),
      notificationDetails: urgent
          ? NotificationDetails(
              android: AndroidNotificationDetails(
                _alertChannel,
                labels.alertChannelName,
                importance: Importance.max,
                priority: Priority.max,
                category: AndroidNotificationCategory.alarm,
              ),
              iOS: const DarwinNotificationDetails(
                interruptionLevel: InterruptionLevel.timeSensitive,
              ),
            )
          : _doseDetails(labels),
    );
  }
}
