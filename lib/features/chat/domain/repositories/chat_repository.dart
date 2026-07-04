import '../entities/chat_entity.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  /// Returns or creates a 1-to-1 chat between [currentUserId] and [peerId].
  /// Uses the unique_chat_pair index so duplicates are never created.
  Future<String> getOrCreateChat({
    required String currentUserId,
    required String peerId,
  });

  /// Fetches all conversations for [currentUserId], ordered by latest message.
  Future<List<ChatConversation>> fetchConversations({
    required String currentUserId,
  });

  /// Live stream — re-emits whenever any message in any of the user's chats changes.
  Stream<List<ChatConversation>> watchConversations({
    required String currentUserId,
  });
}

abstract class MessageRepository {
  /// One-time load of all messages in [chatId], oldest first.
  Future<List<MessageEntity>> fetchMessages({required String chatId});

  /// Live stream of new messages inserted into [chatId].
  Stream<MessageEntity> watchNewMessages({required String chatId});

  /// Inserts a new text or image message.
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    MessageType type,
  });

  /// Marks all messages in [chatId] not sent by [currentUserId] as 'seen'.
  Future<void> markMessagesAsSeen({
    required String chatId,
    required String currentUserId,
  });
}
