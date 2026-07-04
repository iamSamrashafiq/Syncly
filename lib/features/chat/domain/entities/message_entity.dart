import 'package:equatable/equatable.dart';

enum MessageStatus { sent, delivered, seen }
enum MessageType { text, image }

class MessageEntity extends Equatable {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final MessageType type;
  final MessageStatus status;
  final DateTime createdAt;

  const MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    required this.createdAt,
  });

  bool get isImage => type == MessageType.image;

  MessageEntity copyWith({MessageStatus? status}) {
    return MessageEntity(
      id: id,
      chatId: chatId,
      senderId: senderId,
      content: content,
      type: type,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [id, chatId, senderId, content, type, status, createdAt];
}
