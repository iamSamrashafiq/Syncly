part of 'message_bloc.dart';

abstract class MessageState extends Equatable {
  const MessageState();
  @override
  List<Object?> get props => [];
}

class MessageInitial extends MessageState {}

class MessageLoading extends MessageState {}

class MessageLoaded extends MessageState {
  final List<MessageEntity> messages;
  final String chatId;

  const MessageLoaded(this.messages, {required this.chatId});

  @override
  List<Object?> get props => [messages, chatId];
}

class MessageError extends MessageState {
  final String message;
  const MessageError(this.message);
  @override
  List<Object?> get props => [message];
}
