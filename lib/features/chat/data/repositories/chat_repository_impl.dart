import '../../domain/entities/chat_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _dataSource;

  ChatRepositoryImpl(this._dataSource);

  @override
  Future<String> getOrCreateChat({
    required String currentUserId,
    required String peerId,
  }) => _dataSource.getOrCreateChat(
        currentUserId: currentUserId,
        peerId: peerId,
      );

  @override
  Future<List<ChatConversation>> fetchConversations({
    required String currentUserId,
  }) async {
    final models =
        await _dataSource.fetchConversations(currentUserId: currentUserId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<ChatConversation>> watchConversations({
    required String currentUserId,
  }) {
    return _dataSource
        .watchConversations(currentUserId: currentUserId)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
}

class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource _dataSource;

  MessageRepositoryImpl(this._dataSource);

  @override
  Future<List<MessageEntity>> fetchMessages({required String chatId}) async {
    final models = await _dataSource.fetchMessages(chatId: chatId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<MessageEntity> watchNewMessages({required String chatId}) =>
      _dataSource.watchNewMessages(chatId: chatId);

  @override
  Future<MessageEntity> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final model = await _dataSource.sendMessage(
      chatId: chatId,
      senderId: senderId,
      content: content,
      type: type,
    );
    return model.toEntity();
  }

  @override
  Future<void> markMessagesAsSeen({
    required String chatId,
    required String currentUserId,
  }) => _dataSource.markMessagesAsSeen(
        chatId: chatId,
        currentUserId: currentUserId,
      );
}
