import '../../domain/entities/chat_entity.dart';

/// Maps a Supabase chats row (with nested joins) → [ChatConversation].
///
/// The query that produces this JSON looks like:
///   SELECT chats.*,
///     peer:users!chats_participant_two_fkey(id, full_name, avatar_url),
///     messages(content, type, created_at, status, sender_id)
///   ORDER BY messages.created_at DESC LIMIT 1
///
/// Because the query is complex, we build the full conversation
/// inside the datasource using individual queries instead of
/// one massive join — keeps things readable and debuggable.
class ChatModel extends ChatConversation {
  const ChatModel({
    required super.id,
    required super.peerId,
    required super.name,
    required super.lastMessage,
    super.lastMessageType,
    super.lastMessageTime,
    required super.unreadCount,
    super.imageUrl,
    super.isOnline,
  });

  factory ChatModel.fromParts({
    required String chatId,
    required String peerId,
    required String peerName,
    required String? peerAvatar,
    required bool peerIsOnline,
    required String lastMessage,
    required String lastMessageType,
    required DateTime? lastMessageTime,
    required int unreadCount,
  }) {
    return ChatModel(
      id: chatId,
      peerId: peerId,
      name: peerName,
      lastMessage: lastMessage,
      lastMessageType: lastMessageType,
      lastMessageTime: lastMessageTime,
      unreadCount: unreadCount,
      imageUrl: peerAvatar,
      isOnline: peerIsOnline,
    );
  }

  ChatConversation toEntity() => ChatConversation(
        id: id,
        peerId: peerId,
        name: name,
        lastMessage: lastMessage,
        lastMessageType: lastMessageType,
        lastMessageTime: lastMessageTime,
        unreadCount: unreadCount,
        imageUrl: imageUrl,
        isOnline: isOnline,
      );
}
