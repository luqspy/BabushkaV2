import '../../core/backend/health_models.dart';

/// Where one dose stands right now.
enum DoseState {
  /// Before its window ([doseWindow]) opens: it can't be marked yet.
  upcoming,

  /// Inside its window: "I took it" is allowed.
  due,

  /// Not marked by the end of its window. It can no longer be marked.
  missed,

  taken,
}

/// How long before and after its time a dose can usually be marked as taken.
/// Two hours either side follows ISMP's guideline for once- or twice-daily
/// medicines. The database applies the same rule (migration
/// 20261210000007), so it holds even if the phone's clock is wrong.
const takeWindow = Duration(hours: 2);

/// The window for one time of [medicine]: [takeWindow], or half the gap to
/// the nearest other time of the same medicine if that is shorter, so two
/// doses' windows never overlap (8 am and 11 am → 1½ hours each).
Duration doseWindow(Medicine medicine, MedicineTime time) {
  var window = takeWindow;
  for (final other in medicine.times) {
    if (other.id == time.id) continue;
    final diff = (other.minutes - time.minutes).abs();
    final gap = diff < 720 ? diff : 1440 - diff;
    final half = Duration(seconds: gap * 30);
    if (half < window) window = half;
  }
  return window;
}

/// Whether a dose due [at] can be marked as taken [now].
bool canMarkDose(DateTime at, DateTime now, [Duration window = takeWindow]) =>
    !now.isBefore(at.subtract(window)) && !now.isAfter(at.add(window));

/// One dose on one day: a medicine, one of its times, and what happened.
class PlannedDose {
  const PlannedDose({
    required this.medicine,
    required this.time,
    required this.at,
    required this.state,
    required this.window,
    this.log,
  });

  final Medicine medicine;
  final MedicineTime time;

  /// Local date and time it is due.
  final DateTime at;
  final DoseState state;

  /// How long before and after [at] it can be marked.
  final Duration window;
  final DoseLog? log;

  DateTime get opensAt => at.subtract(window);
  DateTime get closesAt => at.add(window);
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameInstant(DateTime a, DateTime b) =>
    a.toUtc().millisecondsSinceEpoch == b.toUtc().millisecondsSinceEpoch;

/// Every dose due on [day], ordered by time. Times added after their slot
/// (e.g. a 8 am time added at 10 am) don't count for that day.
List<PlannedDose> dosesOn(DateTime day, SeniorHealth health, DateTime now) {
  final doses = <PlannedDose>[];
  for (final medicine in health.medicines) {
    for (final time in medicine.times) {
      if (!time.takesOn(day)) continue;
      final at = DateTime(day.year, day.month, day.day, time.hour, time.minute);
      final log = health.doseLogs
          .where((l) => l.timeId == time.id && sameInstant(l.scheduledFor, at))
          .firstOrNull;
      final created = time.createdAt;
      if (log == null && created != null && at.isBefore(created)) continue;
      final window = doseWindow(medicine, time);
      final state = log?.status == DoseStatus.taken
          ? DoseState.taken
          : now.isBefore(at.subtract(window))
          ? DoseState.upcoming
          : canMarkDose(at, now, window)
          ? DoseState.due
          : DoseState.missed;
      doses.add(
        PlannedDose(
          medicine: medicine,
          time: time,
          at: at,
          state: state,
          window: window,
          log: log,
        ),
      );
    }
  }
  doses.sort((a, b) {
    final byTime = a.at.compareTo(b.at);
    return byTime != 0 ? byTime : a.medicine.name.compareTo(b.medicine.name);
  });
  return doses;
}

/// The senior's "today" list: today's doses, plus any from yesterday or
/// tomorrow that can be marked right now (an 11:30 pm dose at 1:00 am, or a
/// 12:30 am dose at 11:00 pm).
List<PlannedDose> dosesForNow(SeniorHealth health, DateTime now) {
  final today = dateOnly(now);
  bool open(PlannedDose d) => d.state == DoseState.due;
  return [
    ...dosesOn(
      today.subtract(const Duration(days: 1)),
      health,
      now,
    ).where(open),
    ...dosesOn(today, health, now),
    ...dosesOn(today.add(const Duration(days: 1)), health, now).where(open),
  ];
}

/// The dose time a reminder for [minutes] past midnight refers to: the one
/// on yesterday, today or tomorrow closest to [now].
DateTime nearestDoseTime(int minutes, DateTime now) {
  final today = dateOnly(now);
  final candidates = [-1, 0, 1].map(
    (d) => DateTime(
      today.year,
      today.month,
      today.day + d,
      minutes ~/ 60,
      minutes % 60,
    ),
  );
  return candidates.reduce(
    (a, b) => a.difference(now).abs() <= b.difference(now).abs() ? a : b,
  );
}

/// Doses taken out of doses decided (taken or missed) over the last 7 days,
/// today included. Doses still upcoming or "not taken yet" are left out, so
/// the number never counts something the senior can still do.
({int taken, int counted}) weekAdherence(SeniorHealth health, DateTime now) {
  var taken = 0;
  var counted = 0;
  final today = dateOnly(now);
  for (var i = 0; i < 7; i++) {
    final day = today.subtract(Duration(days: i));
    for (final dose in dosesOn(day, health, now)) {
      if (dose.state == DoseState.taken) {
        taken++;
        counted++;
      } else if (dose.state == DoseState.missed) {
        counted++;
      }
    }
  }
  return (taken: taken, counted: counted);
}

enum CheckInState {
  done,

  /// Not yet, and the check-in time has not passed.
  waiting,

  /// Not yet, and the check-in time has passed.
  missed,
}

({CheckInState state, CheckIn? checkIn}) checkInToday(
  SeniorHealth health,
  DateTime now,
) {
  final today = dateOnly(now);
  final checkIn = health.checkIns
      .where((c) => dateOnly(c.date) == today)
      .firstOrNull;
  if (checkIn != null) return (state: CheckInState.done, checkIn: checkIn);
  final minutes = now.hour * 60 + now.minute;
  return (
    state: minutes >= health.checkInDueBy
        ? CheckInState.missed
        : CheckInState.waiting,
    checkIn: null,
  );
}
