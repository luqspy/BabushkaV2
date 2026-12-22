import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/backend/backend.dart';
import '../../core/backend/chat_models.dart';
import '../../core/backend/models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../health/health_format.dart';

// Messaging (Sprint 6). Every list reloads by itself when a message arrives
// or is removed, or a chat is joined, left or read (Supabase Realtime), so
// nothing needs a refresh button.

Backend _backend(Ref ref) {
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  final changes = backend.chatChanges().listen((_) => ref.invalidateSelf());
  ref.onDispose(changes.cancel);
  return backend;
}

/// Her family chats and joined groups, newest first. Empty in preview
/// builds without a server, so the home screen still shows (no counts).
final conversationsProvider = FutureProvider<List<ConversationSummary>>((
  ref,
) async {
  final id = await ref.watch(authUserIdProvider.future);
  if (ref.watch(backendProvider) == null || id == null) return const [];
  return _backend(ref).fetchConversations();
});

/// The messages in one chat, oldest first.
final messagesProvider = FutureProvider.family<List<Message>, String>((
  ref,
  conversationId,
) async {
  await ref.watch(authUserIdProvider.future);
  return _backend(ref).fetchMessages(conversationId);
});

/// The people in one chat (names only).
final chatPeopleProvider = FutureProvider.family<List<ChatPerson>, String>((
  ref,
  conversationId,
) async {
  await ref.watch(authUserIdProvider.future);
  return _backend(ref).fetchPeople(conversationId);
});

/// The family chat with [otherId] (started when first opened).
final familyChatIdProvider = FutureProvider.family<String, String>((
  ref,
  otherId,
) async {
  await ref.watch(authUserIdProvider.future);
  final backend = ref.watch(backendProvider);
  if (backend == null) {
    throw const BackendException(BackendError.unknown, 'No server');
  }
  return backend.openFamilyChat(otherId);
});

/// Every group, with whether she joined.
final channelsProvider = FutureProvider<List<Channel>>((ref) async {
  await ref.watch(authUserIdProvider.future);
  return _backend(ref).fetchChannels();
});

/// The people she blocked.
final blockedProvider = FutureProvider<List<BlockedPerson>>((ref) async {
  await ref.watch(authUserIdProvider.future);
  return _backend(ref).fetchBlocked();
});

/// Unread messages in family chats, and in groups.
({int family, int groups}) unreadCounts(List<ConversationSummary> chats) {
  var family = 0;
  var groups = 0;
  for (final c in chats) {
    if (c.kind == ConversationKind.direct) {
      family += c.unread;
    } else {
      groups += c.unread;
    }
  }
  return (family: family, groups: groups);
}

/// "10:42" today, "Mon, 10:42" this week, else "14 Dec, 10:42".
String chatTimeText(BuildContext context, DateTime at, DateTime now) {
  final locale = Localizations.localeOf(context).toString();
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  final clock = clockText(context, at);
  if (day == today) return clock;
  if (today.difference(day).inDays < 7 && !day.isAfter(today)) {
    return '${DateFormat.E(locale).format(at)}, $clock';
  }
  return '${DateFormat.MMMd(locale).format(at)}, $clock';
}

/// The preview line under a chat in a list.
String chatPreview(AppLocalizations l10n, ConversationSummary c) {
  if (c.lastBody == null) return l10n.chatNoMessages;
  final body = c.lastRemoved ? l10n.chatRemoved : c.lastBody!;
  final oneLine = body.replaceAll('\n', ' ');
  return c.lastFromMe ? l10n.chatLastFromMe(oneLine) : oneLine;
}
