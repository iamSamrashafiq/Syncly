import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.chatId,
    required super.senderId,
    required super.content,
    super.type,
    super.status,
    required super.createdAt,
  });

  // ── DB row → model ─────────────────────────────────────────────────────────
  // Supabase returns message rows like:
  // {
  //   "id": "uuid",
  //   "chat_id": "uuid",
  //   "sender_id": "uuid",
  //   "content": "Hello!",
  //   "type": "text",          ← Postgres enum stored as string
  //   "status": "sent",        ← Postgres enum stored as string
  //   "created_at": "2024-01-01T12:00:00Z"
  // }
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['chat_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      type: _typeFromStr(json['type'] as String? ?? 'text'),
      status: _statusFromStr(json['status'] as String? ?? 'sent'),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }

  // ── model → DB insert payload ──────────────────────────────────────────────
  Map<String, dynamic> toInsertJson() {
    return {
      'chat_id': chatId,
      'sender_id': senderId,
      'content': content,
      'type': type.name,      // 'text' or 'image'
      'status': status.name,  // 'sent'
    };
  }

  MessageEntity toEntity() => MessageEntity(
        id: id,
        chatId: chatId,
        senderId: senderId,
        content: content,
        type: type,
        status: status,
        createdAt: createdAt,
      );

  static MessageType _typeFromStr(String s) =>
      s == 'image' ? MessageType.image : MessageType.text;

  static MessageStatus _statusFromStr(String s) => switch (s) {
        'seen' => MessageStatus.seen,
        'delivered' => MessageStatus.delivered,
        _ => MessageStatus.sent,
      };
}
