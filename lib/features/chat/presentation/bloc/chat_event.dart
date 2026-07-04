part of 'chat_bloc.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];
}

class LoadChats extends ChatEvent {
  final String currentUserId;
  const LoadChats(this.currentUserId);
  @override
  List<Object?> get props => [currentUserId];
}

class SearchChats extends ChatEvent {
  final String query;
  const SearchChats(this.query);
  @override
  List<Object?> get props => [query];
}

/// Internal — fired by the Realtime stream, not the UI.
class ConversationsUpdated extends ChatEvent {
  final List<ChatConversation> conversations;
  const ConversationsUpdated(this.conversations);
  @override
  List<Object?> get props => [conversations];
}
