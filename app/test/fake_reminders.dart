import 'dart:async';

import 'package:babushka/core/reminders/reminders.dart';

/// Records what would be scheduled on the phone, and lets tests tap a
/// notification.
class FakeReminders implements Reminders {
  FakeReminders({this.isSupported = true, this.permission = false});

  @override
  final bool isSupported;

  bool permission;

  /// What the system prompt answers.
  bool grantOnRequest = true;

  List<ReminderSlot> scheduled = const [];
  final shown = <({String title, String body, bool urgent})>[];
  final snoozed = <ReminderTap>[];
  final _taps = StreamController<ReminderTap>.broadcast();

  void tap(ReminderTap tap) => _taps.add(tap);

  @override
  Future<void> start(ReminderLabels labels) async {}

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<bool> requestPermission() async => permission = grantOnRequest;

  @override
  Future<void> schedule(List<ReminderSlot> slots, ReminderLabels labels) async {
    scheduled = slots;
  }

  @override
  Future<void> snooze(
    ReminderTap tap,
    ReminderLabels labels,
    Duration after,
  ) async => snoozed.add(tap);

  @override
  Future<void> showNow({
    required String title,
    required String body,
    required Map<String, dynamic> payload,
    required ReminderLabels labels,
    bool urgent = false,
  }) async => shown.add((title: title, body: body, urgent: urgent));

  @override
  Stream<ReminderTap> get taps => _taps.stream;
}
