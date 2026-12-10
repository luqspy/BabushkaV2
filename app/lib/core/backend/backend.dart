import 'package:flutter_riverpod/flutter_riverpod.dart';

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
