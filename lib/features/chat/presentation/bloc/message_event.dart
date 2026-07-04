part of 'message_bloc.dart';

abstract class MessageEvent extends Equatable {
  const MessageEvent();
  @override
  List<Object?> get props => [];
}

/// Opens a chat room. Resolves or creates the chatId, loads history,
/// subscribes to realtime, marks messages as seen.
class LoadMessages extends MessageEvent {
  final String peerId;
  final String currentUserId;

  const LoadMessages({required this.peerId, required this.currentUserId});

  @override
  List<Object?> get props => [peerId, currentUserId];
}

class SendTextMessage extends MessageEvent {
  final String text;
  const SendTextMessage(this.text);
  @override
  List<Object?> get props => [text];
}

class SendImageMessage extends MessageEvent {
  final String imageUrl;
  const SendImageMessage(this.imageUrl);
  @override
  List<Object?> get props => [imageUrl];
}

/// Internal — fired by the Realtime stream when a new message arrives.
class NewMessageReceived extends MessageEvent {
  final MessageEntity message;
  const NewMessageReceived(this.message);
  @override
  List<Object?> get props => [message];
}
