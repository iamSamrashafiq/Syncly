import 'package:equatable/equatable.dart';

class ChatConversation extends Equatable {
  final String id;           // chats.id (UUID)
  final String peerId;       // the other participant's user UUID
  final String name;         // other user's full_name
  final String lastMessage;  // content of latest message
  final String lastMessageType; // 'text' | 'image'
  final DateTime? lastMessageTime;
  final int unreadCount;
  final String? imageUrl;    // other user's avatar_url
  final bool isOnline;       // from user_presence

  const ChatConversation({
    required this.id,
    required this.peerId,
    required this.name,
    required this.lastMessage,
    this.lastMessageType = 'text',
    this.lastMessageTime,
    required this.unreadCount,
    this.imageUrl,
    this.isOnline = false,
  });

  @override
  List<Object?> get props => [
        id, peerId, name, lastMessage, lastMessageType,
        lastMessageTime, unreadCount, imageUrl, isOnline,
      ];
}
