import 'package:flutter/foundation.dart';

import 'ai_models.dart';
import 'location_models.dart';

/// Pill colours a senior can pick to recognise a medicine. Stored by [name]
/// in `medications.colour`; the screens always show the word as well as the
/// dot, so colour is never the only clue.
enum PillColour {
  white,
  yellow,
  orange,
  pink,
  red,
  blue,
  green,
  brown,
  purple;

  static PillColour? fromName(String? name) {
    for (final c in values) {
      if (c.name == name) return c;
    }
    return null;
  }
}

/// The pictures a senior can pick from to say what their pill looks like
/// ("Which looks most like your pill?"). Generic, AI-generated pills, not
/// real products: cut from docs/design/pills/pill_sheet.jpg by
/// tool/slice_pills.py into `assets/pills/<name>.png`. Stored by [key] in
/// `medications.pill_look`; the main colour also goes to `colour`, so the
/// words "White pill" keep working everywhere.
enum PillLook {
  whiteLong('white_long', PillColour.white),
  whiteRound('white_round', PillColour.white),
  whiteOval('white_oval', PillColour.white),
  whiteHexagon('white_hexagon', PillColour.white),
  yellowRound('yellow_round', PillColour.yellow),
  yellowOval('yellow_oval', PillColour.yellow),
  pinkRound('pink_round', PillColour.pink),
  redRound('red_round', PillColour.red),
  orangeRound('orange_round', PillColour.orange),
  blueLong('blue_long', PillColour.blue),
  greenLong('green_long', PillColour.green),
  purpleOval('purple_oval', PillColour.purple),
  brownRound('brown_round', PillColour.brown),
  redYellowCapsule('red_yellow_capsule', PillColour.red);

  const PillLook(this.key, this.colour);

  /// Stored name and file name.
  final String key;
  final PillColour colour;

  String get asset => 'assets/pills/$key.png';

  static PillLook? fromKey(String? key) {
    for (final l in values) {
      if (l.key == key) return l;
    }
    return null;
  }
}

/// ISO weekdays, as stored in `medication_schedules.days_of_week`.
const everyDay = {1, 2, 3, 4, 5, 6, 7};

/// One time of day a medicine is taken (`medication_schedules`).
@immutable
class MedicineTime {
  const MedicineTime({
    required this.id,
    required this.minutes,
    this.days = everyDay,
    this.createdAt,
  });

  final String id;

  /// Minutes after midnight, e.g. 8:30 am = 510.
  final int minutes;

  /// 1 = Monday … 7 = Sunday.
  final Set<int> days;

  /// Doses before this day are not counted as missed.
  final DateTime? createdAt;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  bool takesOn(DateTime day) => days.contains(day.weekday);
}

@immutable
class Medicine {
  const Medicine({
    required this.id,
    required this.seniorId,
    required this.name,
    required this.times,
    this.dosage,
    this.instructions,
    this.colour,
    this.look,
    this.isActive = true,
  });

  final String id;
  final String seniorId;
  final String name;
  final String? dosage;
  final String? instructions;
  final PillColour? colour;

  /// The picture the senior picked, if any.
  final PillLook? look;
  final bool isActive;
  final List<MedicineTime> times;

  /// "Metformin 500 mg"
  String get label => dosage == null ? name : '$name $dosage';
}

/// What the add / edit form sends (`save_medicine`). The same [days] apply to
/// every time, which keeps the form to one question.
@immutable
class MedicineDraft {
  const MedicineDraft({
    required this.seniorId,
    required this.name,
    required this.timesInMinutes,
    this.id,
    this.dosage,
    this.instructions,
    this.colour,
    this.look,
    this.days = everyDay,
  });

  /// Null for a new medicine.
  final String? id;
  final String seniorId;
  final String name;
  final String? dosage;
  final String? instructions;
  final PillColour? colour;
  final PillLook? look;
  final List<int> timesInMinutes;
  final Set<int> days;
}

/// Mirrors `public.dose_status`. Only "taken" is recorded by the app; a dose
/// with no record after its time is shown as late, then missed.
enum DoseStatus { taken, skipped, missed }

@immutable
class DoseLog {
  const DoseLog({
    required this.timeId,
    required this.scheduledFor,
    required this.loggedAt,
    this.status = DoseStatus.taken,
  });

  final String timeId;
  final DateTime scheduledFor;
  final DateTime loggedAt;
  final DoseStatus status;
}

/// One "I'm OK" (`checkins`). [date] is the senior's local date.
@immutable
class CheckIn {
  const CheckIn({
    required this.date,
    required this.createdAt,
    this.mood,
    this.note,
  });

  final DateTime date;
  final DateTime createdAt;

  /// 1 (bad) … 5 (very good), optional.
  final int? mood;
  final String? note;
}

/// Mirrors `public.sos_status`.
enum SosStatus { active, cancelled, resolved }

@immutable
class SosEvent {
  const SosEvent({
    required this.id,
    required this.seniorId,
    required this.createdAt,
    this.status = SosStatus.active,
    this.resolvedAt,
    this.location,
  });

  final String id;
  final String seniorId;
  final DateTime createdAt;
  final SosStatus status;
  final DateTime? resolvedAt;

  /// Where the phone was, when it already allowed location (Sprint 3).
  final GeoPoint? location;

  bool get isOpen => status == SosStatus.active;
}

/// Everything the health screens show for one senior, loaded together.
/// What a caregiver gets depends on what the senior shares: without health
/// access [medicines] and [doseLogs] come back empty; without alerts access
/// [checkIns] and [openSos] do.
@immutable
class SeniorHealth {
  const SeniorHealth({
    required this.medicines,
    required this.doseLogs,
    required this.checkIns,
    required this.checkInDueBy,
    this.openSos,
    this.openSupport,
  });

  final List<Medicine> medicines;

  /// The last 8 days, enough for "this week".
  final List<DoseLog> doseLogs;

  /// The last 8 days.
  final List<CheckIn> checkIns;

  /// Minutes after midnight by which "I'm OK" is expected (default 11:00).
  final int checkInDueBy;

  final SosEvent? openSos;

  /// Sprint 5: the companion chat sounded like a crisis and no caregiver has
  /// said they checked on her yet.
  final SupportAlert? openSupport;

  static const defaultDueBy = 11 * 60;
}
