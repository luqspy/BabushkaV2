/// The admin console (Sprint 7). Everything here comes from admin-only
/// database functions in `20261221000015_admin.sql`. Counts that would point
/// to one person (1 to 4) arrive as null and are shown as "fewer than 5".
library;

import 'package:flutter/foundation.dart';

import '../models/user_role.dart';
import 'chat_models.dart';
import 'learning_models.dart';

/// The platform's figures. Every count is `int?`: null means 1 to 4.
@immutable
class AdminStats {
  const AdminStats({
    required this.generatedAt,
    required this.seniors,
    required this.caregivers,
    required this.admins,
    required this.suspended,
    required this.active7d,
    required this.activePrev7d,
    required this.lessons30d,
    required this.lessonsPrev30d,
    required this.openReports,
    required this.weeklyActive,
    required this.courses,
    required this.safety,
    required this.community,
  });

  final DateTime generatedAt;
  final int? seniors;
  final int? caregivers;
  final int? admins;
  final int? suspended;

  /// People who did something the app records in the last 7 days, and in
  /// the 7 days before.
  final int? active7d;
  final int? activePrev7d;

  /// Lessons finished in the last 30 days, and in the 30 days before.
  final int? lessons30d;
  final int? lessonsPrev30d;

  /// Never hidden: it is the admin's own work list.
  final int openReports;

  /// The last 12 weeks, oldest first.
  final List<WeekCount> weeklyActive;
  final List<CourseStat> courses;

  /// Last 30 days, in this order: SOS, check-ins, doses taken, doses missed,
  /// safe-zone exits, AI support alerts.
  final SafetyStats safety;
  final CommunityStats community;
}

@immutable
class WeekCount {
  const WeekCount(this.weekStart, this.people);

  final DateTime weekStart;
  final int? people;
}

@immutable
class CourseStat {
  const CourseStat({
    required this.id,
    required this.title,
    required this.published,
    this.started,
    this.finished,
    this.averageScore,
  });

  final String id;
  final LocalText title;
  final bool published;
  final int? started;
  final int? finished;

  /// 0–100, only when at least 5 quiz results exist.
  final int? averageScore;
}

@immutable
class SafetyStats {
  const SafetyStats({
    this.sos,
    this.checkins,
    this.dosesTaken,
    this.dosesMissed,
    this.zoneExits,
    this.supportAlerts,
  });

  final int? sos;
  final int? checkins;
  final int? dosesTaken;
  final int? dosesMissed;
  final int? zoneExits;
  final int? supportAlerts;
}

@immutable
class CommunityStats {
  const CommunityStats({
    this.groupMessages,
    this.privateMessages,
    this.newFriendships,
    this.reportsOpened,
    this.reportsClosed,
  });

  final int? groupMessages;
  final int? privateMessages;
  final int? newFriendships;
  final int? reportsOpened;
  final int? reportsClosed;
}

/// One account in the Users list.
@immutable
class AdminUser {
  const AdminUser({
    required this.id,
    required this.name,
    required this.role,
    required this.joinedAt,
    this.phone,
    this.email,
    this.lastActive,
    this.suspended = false,
  });

  final String id;
  final String name;
  final UserRole role;
  final String? phone;
  final String? email;
  final DateTime joinedAt;

  /// Last sign-in.
  final DateTime? lastActive;
  final bool suspended;
}

/// A person's page: who they are, who they are linked to, reports about
/// them and any group ban. Never their health, places or chats.
@immutable
class AdminUserDetails {
  const AdminUserDetails({
    required this.user,
    required this.language,
    required this.isMe,
    required this.links,
    required this.hasFriends,
    required this.reports,
    required this.reportsMade,
    this.suspension,
    this.channelBan,
  });

  final AdminUser user;

  /// 'en' or 'ms'.
  final String language;

  /// The signed-in admin's own account.
  final bool isMe;
  final AdminNote? suspension;
  final List<AdminLink> links;
  final bool hasFriends;
  final List<AdminReport> reports;
  final int reportsMade;
  final AdminNote? channelBan;

  /// Senior <-> caregiver is only for a wrong choice at sign-up, before
  /// anyone depends on the role.
  bool get canSwitchSeniorCaregiver =>
      user.role != UserRole.admin && links.isEmpty && !hasFriends;
}

/// Why and when (and by whom) something was done to an account.
@immutable
class AdminNote {
  const AdminNote({required this.at, this.reason, this.by});

  final DateTime at;
  final String? reason;
  final String? by;
}

@immutable
class AdminLink {
  const AdminLink({
    required this.id,
    required this.name,
    required this.role,
    required this.since,
    this.relationship,
  });

  final String id;
  final String name;
  final UserRole role;
  final String? relationship;
  final DateTime since;
}

@immutable
class AdminReport {
  const AdminReport({
    required this.id,
    required this.category,
    required this.open,
    required this.createdAt,
    this.action,
  });

  final String id;
  final ReportCategory category;
  final bool open;

  /// 'removed', 'banned' or 'dismissed' once handled.
  final String? action;
  final DateTime createdAt;
}

/// Someone stopped from writing in groups.
@immutable
class ChannelBan {
  const ChannelBan({
    required this.userId,
    required this.name,
    required this.at,
    this.reason,
    this.bannedBy,
  });

  final String userId;
  final String name;
  final String? reason;
  final String? bannedBy;
  final DateTime at;
}

/// One audit log entry, as the console shows it.
@immutable
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.at,
    required this.action,
    this.actorId,
    this.actorName,
    this.actorRole,
    this.targetName,
    this.reason,
    this.name,
    this.title,
    this.position,
    this.from,
    this.to,
    this.detailAction,
  });

  final int id;
  final DateTime at;
  final String action;
  final String? actorId;
  final String? actorName;
  final UserRole? actorRole;

  /// The person or course it was about, when there is one.
  final String? targetName;
  final String? reason;

  /// Details recorded with some actions.
  final String? name;
  final String? title;
  final int? position;
  final String? from;
  final String? to;

  /// For a moderated report: 'remove', 'ban' or 'dismiss'.
  final String? detailAction;
}

/// One page of the audit log. [hasOlder] when another page follows.
@immutable
class AuditPage {
  const AuditPage(this.entries, {required this.hasOlder});

  final List<AuditEntry> entries;
  final bool hasOlder;
}

/// What the audit log can be filtered by.
@immutable
class AuditFilters {
  const AuditFilters({required this.actions, required this.actors});

  final List<String> actions;
  final List<({String id, String name, UserRole role})> actors;
}

@immutable
class AuditQuery {
  const AuditQuery({
    this.offset = 0,
    this.action,
    this.actorId,
    this.from,
    this.to,
  });

  final int offset;
  final String? action;
  final String? actorId;

  /// Whole days, Malaysian time, both included.
  final DateTime? from;
  final DateTime? to;

  AuditQuery copyWith({
    int? offset,
    String? Function()? action,
    String? Function()? actorId,
    DateTime? Function()? from,
    DateTime? Function()? to,
  }) => AuditQuery(
    offset: offset ?? this.offset,
    action: action == null ? this.action : action(),
    actorId: actorId == null ? this.actorId : actorId(),
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
  );

  @override
  bool operator ==(Object other) =>
      other is AuditQuery &&
      other.offset == offset &&
      other.action == action &&
      other.actorId == actorId &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(offset, action, actorId, from, to);
}

/// Course categories (`public.course_category`).
enum CourseCategory {
  deviceBasics('device_basics'),
  safety('safety'),
  communication('communication'),
  finance('finance'),
  dailyLife('daily_life'),
  health('health');

  const CourseCategory(this.dbName);

  final String dbName;

  static CourseCategory fromName(String? name) => values.firstWhere(
    (c) => c.dbName == name,
    orElse: () => CourseCategory.dailyLife,
  );
}

/// The icons a course may use (also known to `learningIcon`).
const courseIcons = [
  'smartphone',
  'shield',
  'chat',
  'account_balance',
  'local_taxi',
  'shopping_basket',
  'directions_walk',
  'star',
  'menu_book',
];

/// One row of the course editor's list.
@immutable
class AdminCourse {
  const AdminCourse({
    required this.id,
    required this.title,
    required this.category,
    required this.published,
    required this.lessons,
    required this.started,
    required this.missingMalay,
  });

  final String id;
  final LocalText title;
  final CourseCategory category;
  final bool published;
  final int lessons;

  /// People who started it (null for 1 to 4, which is hidden). It can't be
  /// deleted once anyone has.
  final int? started;

  /// What still needs Malay, e.g. ['course title', 'lesson 2 text'].
  final List<String> missingMalay;
}

/// A course as the editor loads it, drafts included.
@immutable
class EditableCourse {
  const EditableCourse({
    required this.draft,
    required this.published,
    required this.lessons,
    required this.startedLessons,
  });

  final CourseDraft draft;
  final bool published;
  final List<Lesson> lessons;

  /// Lessons someone has started (they can't be deleted).
  final Set<String> startedLessons;
}

/// A course's own details. [id] is null for a new course.
@immutable
class CourseDraft {
  const CourseDraft({
    this.id,
    required this.title,
    required this.summary,
    required this.category,
    this.difficulty = 1,
    this.minutes = 15,
    this.icon = 'menu_book',
  });

  final String? id;
  final LocalText title;
  final LocalText summary;
  final CourseCategory category;

  /// 1 easy, 2, 3 harder.
  final int difficulty;
  final int minutes;
  final String icon;
}

/// A lesson and its whole quiz. [id] is null for a new lesson.
@immutable
class LessonDraft {
  const LessonDraft({
    this.id,
    required this.courseId,
    required this.title,
    required this.body,
    this.questions = const [],
  });

  final String? id;
  final String courseId;
  final LocalText title;
  final LocalText body;
  final List<QuestionDraft> questions;
}

@immutable
class QuestionDraft {
  const QuestionDraft({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  final LocalText prompt;
  final List<LocalText> options;
  final int correctIndex;
  final LocalText? explanation;
}

/// The same limits the database checks.
abstract final class CourseLimits {
  static const title = 120;
  static const summary = 500;
  static const body = 20000;
  static const question = 300;
  static const answer = 200;
  static const explanation = 500;
  static const minAnswers = 2;
  static const maxAnswers = 5;
  static const maxQuestions = 10;
  static const reasonMin = 5;
  static const reasonMax = 300;
}
