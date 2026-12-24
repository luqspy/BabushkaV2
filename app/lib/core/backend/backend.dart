import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_role.dart';
import 'admin_models.dart';
import 'ai_models.dart';
import 'chat_models.dart';
import 'health_models.dart';
import 'learning_models.dart';
import 'location_models.dart';
import 'models.dart';

/// Everything the app asks of the server. Screens and the router depend on
/// this interface only: [SupabaseBackend] talks to Supabase, and the tests use
/// an in-memory fake, so every flow can be tested without a network.
abstract interface class Backend {
  /// The signed-in user's id, then every change (sign-in, sign-out).
  Stream<String?> userIdChanges();

  String? get currentUserId;

  /// True when SMS is not connected and only the demo numbers work.
  bool get smsIsDemo;

  /// Sends a 6-digit code by SMS. With [signUp] a new account is created when
  /// the code is confirmed; without it the number must already have one.
  Future<void> sendPhoneCode(String phone, {SignUpDetails? signUp});

  Future<void> verifyPhoneCode(String phone, String code);

  Future<void> signUpWithEmail(
    String email,
    String password,
    SignUpDetails details,
  );

  Future<void> signInWithEmail(String email, String password);

  Future<void> signOut();

  Future<Profile> fetchProfile();

  /// Whether the latest answer to the terms and privacy notice is "agree".
  Future<bool> hasAcceptedTerms();

  /// Appends to the consent history (it is never overwritten).
  Future<void> recordConsent(ConsentType type, {required bool granted});

  /// Senior only. Replaces any code that has not been used yet.
  Future<PairingCode> createPairingCode();

  /// Caregiver only. Returns the linked senior's name.
  Future<String> redeemPairingCode(String code, {String? relationship});

  /// For a senior, their caregivers; for a caregiver, their seniors.
  Future<List<Link>> fetchLinks();

  /// Senior only: what this caregiver may see.
  Future<void> updatePermissions(Link link);

  /// Either side may remove a link.
  Future<void> removeLink(Link link);

  /// Fires whenever one of the current user's links is added, changed or
  /// removed (Supabase Realtime), so screens refresh without polling.
  Stream<void> linkChanges();

  // ---------------------------------------------------------- Sprint 2 --
  // Health and safety. Who may read or change what is decided by row-level
  // security (`can_access_senior`), so a caregiver only gets what the senior
  // shares with them.

  /// Medicines, recent doses and check-ins, the check-in time and any open
  /// SOS for [seniorId], in one go.
  Future<SeniorHealth> fetchSeniorHealth(
    String seniorId, {
    required DateTime since,
  });

  /// Adds a medicine, or changes one when [MedicineDraft.id] is set.
  Future<void> saveMedicine(MedicineDraft draft);

  /// Stops reminders for a medicine; its dose history is kept.
  Future<void> stopMedicine(String medicineId);

  /// Senior only: "I took it".
  Future<void> logDose(String timeId, DateTime scheduledFor);

  /// Senior only: the Undo button after "I took it".
  Future<void> undoDose(String timeId, DateTime scheduledFor);

  /// Senior only: "I'm OK today" for the senior's local [date].
  Future<void> checkIn(DateTime date);

  /// Senior only: the optional mood and note after checking in.
  Future<void> updateCheckIn(DateTime date, {int? mood, String? note});

  /// The time (minutes after midnight) by which [seniorId] should check in.
  Future<void> setCheckInDueBy(String seniorId, int minutes);

  /// Senior only. Returns the open SOS (an existing one if already open).
  /// [at] is the phone's position, when the phone already allows location.
  Future<String> raiseSos({LocationFix? at});

  /// Ends an open SOS: the senior is safe, or a caregiver has dealt with it.
  Future<void> resolveSos(String sosId);

  /// Fires when anything in [fetchSeniorHealth] changes for [seniorId].
  Stream<void> healthChanges(String seniorId);

  // ---------------------------------------------------------- Sprint 3 --
  // Location and safe zones. Caregivers only get these when the senior has
  // turned Location on for them (row-level security: 'location').

  /// The last position, the safe zones, which zones the senior is in now and
  /// the zone events since [since].
  Future<SeniorLocation> fetchSeniorLocation(
    String seniorId, {
    required DateTime since,
  });

  /// Senior only: sends the phone's position. Refused by the server unless
  /// at least one family member may see it.
  Future<void> reportLocation(LocationFix fix, {int? batteryPct});

  /// Adds a safe zone, or changes one when [ZoneDraft.id] is set.
  Future<void> saveZone(ZoneDraft draft);

  Future<void> deleteZone(String zoneId);

  /// Fires when anything in [fetchSeniorLocation] changes for [seniorId].
  Stream<void> locationChanges(String seniorId);

  // ---------------------------------------------------------- Sprint 4 --
  // Learning. Progress and badges are the senior's own: only they (and
  // admins, for statistics) can read them, and only `complete_lesson()` can
  // write them.

  /// Published courses with their lessons and quizzes, plus the signed-in
  /// senior's finished lessons, finished courses and badges.
  Future<Learning> fetchLearning();

  /// Senior only. Records a finished lesson. [firstAnswers] is the option
  /// picked first for each question, in order (empty when it has none); the
  /// server grades them, finishes the course if this was the last lesson and
  /// awards any badges now earned.
  Future<LessonResult> completeLesson(String lessonId, List<int> firstAnswers);

  // ---------------------------------------------------------- Sprint 5 --
  // AI. Requests go to the `ai` Edge Function, which holds the key, checks
  // consent and the rate limit and applies the guardrails. Failures are
  // [AiException]s.

  /// Whether the signed-in user's latest answer to [type] was yes.
  Future<bool> hasConsent(ConsentType type);

  /// Senior only. The current companion chat, oldest message first.
  Future<List<ChatMessage>> fetchCompanionChat();

  /// Senior only. Sends [text] to the companion; the server saves both sides.
  Future<AiReply> sendToCompanion(String text, {required String language});

  /// Senior only. Deletes the companion chat.
  Future<void> clearCompanionChat();

  /// Senior only. Asks whether a message they received looks like a scam.
  /// Nothing is saved.
  Future<ScamResult> checkScam(String text, {required String language});

  /// Senior only. A question about a lesson; [history] gives the earlier
  /// questions on this screen. Nothing is saved.
  Future<AiReply> askCourseHelper(
    String lessonId,
    String question, {
    required List<HelperTurn> history,
    required String language,
  });

  /// Caregiver with alerts access: they have checked on the senior.
  Future<void> resolveSupportAlert(String alertId);

  // -------------------------------------------------------- Sprint 5.5 --
  // Memory book. The conversation stays on the phone; only stories she
  // saves are stored, private until she shares one with chosen family.

  /// Senior only. The AI friend's next gentle question about [topic]. With an
  /// empty [history] and [text], it begins the conversation.
  Future<AiReply> memoryAsk(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String text,
    required String language,
    MemoryStart start = const MemoryStart(),
  });

  /// Senior only. Writes a short story from the conversation, in her words.
  /// Fails with [AiProblem.tooShort] when she has not told enough yet.
  Future<StoryDraft> memoryWrite(
    MemoryTopic topic, {
    required List<MemoryTurn> history,
    required String language,
    MemoryStart start = const MemoryStart(),
  });

  /// Senior only. Her memory book, newest first.
  Future<List<MemoryStory>> fetchMemoryStories();

  /// Senior only. Saves a new story ([id] null) or her changes; returns its id.
  Future<String> saveMemoryStory({
    String? id,
    required MemoryTopic topic,
    required String title,
    required String body,
  });

  /// Senior only.
  Future<void> deleteMemoryStory(String id);

  /// Senior only. Exactly these linked family members may read the story.
  Future<void> setStorySharing(String storyId, Set<String> caregiverIds);

  /// Family member: stories shared with them, newest first; only from
  /// [seniorId] when given.
  Future<List<SharedStory>> fetchSharedStories({String? seniorId});

  /// Family member: they opened a story shared with them.
  Future<void> markStorySeen(String storyId);

  /// Family member: a heart on a story shared with them, or taking it back.
  Future<void> setStoryHeart(String storyId, {required bool hearted});

  /// Fires when stories are shared, unshared or get a heart.
  Stream<void> storyChanges();

  // -------------------------------------------------------- Sprint 5.6 --
  // Memory notes: what she often talks about, found by fixed rules on the
  // server. Kept only while she has said yes (ConsentType.memoryNotes);
  // saying no deletes them all.

  /// Senior only. Her topic and life-event notes.
  Future<MemoryNotes> fetchMemoryNotes();

  /// Senior only. Deletes one note; it is not noted again.
  Future<void> removeTopicNote(int id);

  /// Senior only. Deletes one life event note; it is not noted again.
  Future<void> removeEventNote(int id);

  /// Fires when a note is added or changes.
  Stream<void> noteChanges();

  // ---------------------------------------------------------- Sprint 6 --
  // Messaging: family chat between a linked senior and caregiver, and
  // interest channels for seniors. Who may read, send, join or report is
  // decided in the database (`can_post`, row-level security); refusals come
  // back as [BackendError.blocked], [BackendError.notAllowed],
  // [BackendError.tooManyMessages] or [BackendError.messageInvalid].

  /// Her family chats and joined channels, newest first, with unread counts.
  Future<List<ConversationSummary>> fetchConversations();

  /// Opens (or starts) the family chat with linked family member [otherId].
  Future<String> openFamilyChat(String otherId);

  /// The newest [limit] messages in a chat she belongs to, oldest first.
  /// Messages from people she blocked are left out.
  Future<List<Message>> fetchMessages(String conversationId, {int limit = 100});

  /// The people in a chat she belongs to (names only).
  Future<List<ChatPerson>> fetchPeople(String conversationId);

  /// Sends [text]; the server trims it and checks it has 1 to 1,000
  /// characters.
  Future<void> sendMessage(String conversationId, String text);

  /// She has seen everything in the chat up to now.
  Future<void> markRead(String conversationId);

  /// Fires when a message she may see arrives or is removed, or when she
  /// joins, leaves or reads a chat.
  Stream<void> chatChanges();

  /// Every public channel, with whether she has joined.
  Future<List<Channel>> fetchChannels();

  /// Senior only.
  Future<void> joinChannel(String channelId);

  Future<void> leaveChannel(String channelId);

  /// Her own message, or any message in a channel she moderates.
  Future<void> removeMessage(String messageId);

  /// Sends a report to the admin about a message or a person.
  Future<void> report({
    String? messageId,
    String? userId,
    String? conversationId,
    required ReportCategory category,
    String? note,
  });

  Future<void> block(String userId);

  Future<void> unblock(String userId);

  /// The people she blocked, newest first.
  Future<List<BlockedPerson>> fetchBlocked();

  /// Admin only: reports, open ones first.
  Future<List<ModerationItem>> fetchModerationQueue();

  // -------------------------------------------------------- Sprint 6.1 --
  // Friends between older people, and live details in one-to-one chats.
  // A private chat needs linked family or an accepted friendship; the
  // database checks it on every call (`may_message`).

  /// Her friends, requests to her, and requests she sent.
  Future<List<Friend>> fetchFriends();

  /// Asks someone she shares a group with.
  Future<FriendRequestResult> requestFriend(String userId);

  /// Asks the person with this full phone number. Every refusal, including
  /// a number nobody uses, comes back as [FriendRequestResult.refused].
  Future<FriendRequestResult> requestFriendByPhone(String phone);

  /// Accepts or declines a request to her. Declining tells them nothing.
  Future<void> answerFriendRequest(String userId, {required bool accept});

  /// Cancels a request she sent that is still waiting.
  Future<void> cancelFriendRequest(String userId);

  /// Ends a friendship. Their chat stays readable but closed.
  Future<void> removeFriend(String userId);

  /// "Who can send me friend requests": true also allows people with her
  /// phone number, false only people in her groups.
  Future<bool> fetchFriendRequestsByPhone();

  Future<void> setFriendRequestsByPhone(bool allow);

  /// Her app has received what was sent to her (Delivered).
  Future<void> markDelivered();

  /// The other person's marks in a one-to-one chat; null in a group or a
  /// closed chat.
  Future<ChatMarks?> fetchMarks(String conversationId);

  /// Signals from the other person in a one-to-one chat while it is open.
  Stream<ChatSignal> chatSignals(String conversationId);

  /// Tells the other person she is typing. The app sends it at most once
  /// every 2 seconds.
  Future<void> sendTyping(String conversationId);

  /// Admin only.
  Future<void> moderate(String reportId, ModerationAction action);

  // ---------------------------------------------------------- Sprint 7 --
  // The admin console. Every call is checked by an admin-only database
  // function; changes to people need a reason of 5 to 300 characters and
  // are written to the audit log. Nothing here reads anyone's health,
  // places or private chats.

  /// Platform figures, totals only (1 to 4 comes back as null).
  Future<AdminStats> fetchAdminStats();

  /// Accounts whose name, email or phone contains [query].
  Future<List<AdminUser>> findUsers({
    String query = '',
    UserRole? role,
    bool? suspended,
  });

  Future<AdminUserDetails> fetchUserDetails(String userId);

  Future<void> setSuspended(
    String userId, {
    required bool suspended,
    required String reason,
  });

  Future<void> setRole(String userId, UserRole role, {required String reason});

  /// People stopped from writing in groups, newest first.
  Future<List<ChannelBan>> fetchChannelBans();

  Future<void> liftChannelBan(String userId, {required String reason});

  /// 50 entries a page, newest first.
  Future<AuditPage> fetchAuditLog(AuditQuery query);

  Future<AuditFilters> fetchAuditFilters();

  /// Every course, drafts included.
  Future<List<AdminCourse>> fetchAdminCourses();

  Future<EditableCourse> fetchCourseForEditing(String courseId);

  /// Creates (no id) or changes a course; returns its id.
  Future<String> saveCourse(CourseDraft draft);

  Future<void> setCoursePublished(String courseId, {required bool published});

  /// Only when nobody has started it.
  Future<void> deleteCourse(String courseId);

  /// Creates (no id) or changes a lesson and replaces its quiz.
  Future<String> saveLesson(LessonDraft draft);

  Future<void> moveLesson(String lessonId, {required bool up});

  /// Only when nobody has started it; the lessons after it move up.
  Future<void> deleteLesson(String lessonId);
}

/// Null in preview builds without server details (see `Env.hasBackend`);
/// `main()` overrides it with [SupabaseBackend].
final backendProvider = Provider<Backend?>((ref) => null);

/// The signed-in user's id, or null when signed out or in preview.
final authUserIdProvider = StreamProvider<String?>((ref) {
  final backend = ref.watch(backendProvider);
  if (backend == null) return Stream.value(null);
  return backend.userIdChanges();
});

final profileProvider = FutureProvider<Profile?>((ref) async {
  final id = await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (id == null || backend == null) return null;
  return backend.fetchProfile();
});

/// Whether [userId] has agreed to the privacy notice. Carries the user id so
/// the router never acts on the previous user's answer while this reloads.
typedef TermsAnswer = ({String userId, bool accepted});

final termsAcceptedProvider = FutureProvider<TermsAnswer?>((ref) async {
  final id = await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (id == null || backend == null) return null;
  return (userId: id, accepted: await backend.hasAcceptedTerms());
});

/// The current user's links. Reloads by itself when a link changes on the
/// server (e.g. a caregiver redeems the senior's code on another phone).
final linksProvider = FutureProvider<List<Link>>((ref) async {
  final id = await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (id == null || backend == null) return const [];
  final changes = backend.linkChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return backend.fetchLinks();
});
