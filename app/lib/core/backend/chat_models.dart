import 'package:flutter/foundation.dart';

import 'learning_models.dart';

/// Mirrors `public.conversation_kind`.
enum ConversationKind {
  /// Family chat: one senior and one linked caregiver.
  direct,

  /// An interest channel for seniors.
  channel;

  static ConversationKind fromName(String name) =>
      name == 'channel' ? channel : direct;
}

/// One line in her list of chats (`my_conversations()`).
@immutable
class ConversationSummary {
  const ConversationSummary({
    required this.id,
    required this.kind,
    this.title,
    this.topic,
    this.otherId,
    this.otherName,
    this.lastBody,
    this.lastAt,
    this.lastFromMe = false,
    this.lastRemoved = false,
    this.unread = 0,
    this.canPost = true,
    this.isFamily = false,
  });

  final String id;
  final ConversationKind kind;

  /// Channels only.
  final LocalText? title;
  final String? topic;

  /// Family chats only: the other person.
  final String? otherId;
  final String? otherName;

  /// The newest message she can see, if any.
  final String? lastBody;
  final DateTime? lastAt;
  final bool lastFromMe;
  final bool lastRemoved;

  /// Messages from others since she last opened the chat.
  final int unread;

  /// False when a block, a removed link or an ended friendship stops her
  /// sending here.
  final bool canPost;

  /// One-to-one chats only: the other person is linked family (otherwise a
  /// friend, Sprint 6.1).
  final bool isFamily;
}

/// An interest channel (`list_channels()`).
@immutable
class Channel {
  const Channel({
    required this.id,
    required this.title,
    required this.description,
    required this.topic,
    required this.members,
    required this.joined,
  });

  final String id;
  final LocalText title;
  final LocalText description;
  final String topic;
  final int members;
  final bool joined;
}

/// Someone in a chat: a name only, never a phone number or email.
@immutable
class ChatPerson {
  const ChatPerson({
    required this.id,
    required this.name,
    this.isModerator = false,
    this.blocked = false,
    this.isOlder = false,
    this.friendship,
    this.canBefriend = false,
  });

  final String id;
  final String name;
  final bool isModerator;

  /// She has blocked this person.
  final bool blocked;

  /// An older person (a senior), as opposed to a caregiver or the admin. A
  /// one-to-one chat between two older people is a friend chat.
  final bool isOlder;

  /// Their friendship, if any (Sprint 6.1).
  final FriendState? friendship;

  /// Both are older people, neither blocked the other, and it isn't her.
  final bool canBefriend;
}

/// Where a friendship stands, seen from her side (`my_friends()`).
enum FriendState {
  /// Accepted: they can chat.
  friend,

  /// She asked; waiting for their answer.
  outgoing,

  /// They asked her.
  incoming;

  static FriendState? fromName(String? name) =>
      values.where((v) => v.name == name).firstOrNull;
}

/// A friend or a friend request (`my_friends()`).
@immutable
class Friend {
  const Friend({
    required this.id,
    required this.name,
    required this.state,
    required this.since,
    this.sharedChannel,
  });

  final String id;
  final String name;
  final FriendState state;
  final DateTime since;

  /// A group they are both in, if any.
  final LocalText? sharedChannel;
}

/// What happened to a friend request.
enum FriendRequestResult {
  /// Sent; waiting for their answer.
  sent,

  /// They had already asked her (or they were already friends): now friends.
  accepted,

  /// Not sent. Always the same answer, whatever the reason, so nobody can
  /// learn who uses the app.
  refused;

  static FriendRequestResult fromName(String name) =>
      values.where((v) => v.name == name).firstOrNull ?? refused;
}

/// The other person's marks in a one-to-one chat (`chat_marks()`): their app
/// has received everything up to [deliveredAt], and they have seen
/// everything up to [readAt].
@immutable
class ChatMarks {
  const ChatMarks({required this.deliveredAt, required this.readAt});

  final DateTime deliveredAt;
  final DateTime readAt;
}

/// Something the other person's app says while a one-to-one chat is open.
/// Never stored.
enum ChatSignal {
  /// They are typing.
  typing,

  /// They closed the chat or lost their connection.
  left,
}

/// A message in a family chat or a channel (`public.messages`).
@immutable
class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.at,
    this.removed = false,
  });

  final String id;
  final String conversationId;

  /// Null when the sender's account was deleted.
  final String? senderId;
  final String body;
  final DateTime at;

  /// Removed by its author or a moderator; the words are not shown.
  final bool removed;
}

/// Mirrors the `reports.category` check.
enum ReportCategory { scam, rude, unwanted, other }

/// Someone she blocked (Settings, People you blocked).
@immutable
class BlockedPerson {
  const BlockedPerson({
    required this.id,
    required this.name,
    required this.since,
  });

  final String id;
  final String name;
  final DateTime since;
}

/// What the admin does with a report (`moderate_report()`).
enum ModerationAction {
  /// Removes the message.
  remove,

  /// Removes it and stops the sender posting in channels.
  ban,

  /// Closes the report with no action.
  dismiss,
}

/// One report in the admin's moderation queue (`moderation_queue()`).
@immutable
class ModerationItem {
  const ModerationItem({
    required this.id,
    required this.category,
    required this.reason,
    required this.open,
    required this.createdAt,
    this.action,
    this.reporterName,
    this.reportedName,
    this.messageBody,
    this.messageAt,
    this.messageRemoved = false,
    this.channelTitle,
    this.reportedId,
  });

  final String id;
  final ReportCategory category;
  final String reason;
  final bool open;
  final DateTime createdAt;

  /// 'removed', 'banned' or 'dismissed' once handled.
  final String? action;
  final String? reporterName;
  final String? reportedName;

  /// The person reported (or who wrote the message), for their page.
  final String? reportedId;

  /// The reported words (also of a message already removed).
  final String? messageBody;
  final DateTime? messageAt;
  final bool messageRemoved;

  /// Null for a report about a family chat or a person.
  final LocalText? channelTitle;
}
