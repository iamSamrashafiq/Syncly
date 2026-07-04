import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/chat_entity.dart';
import '../../domain/repositories/chat_repository.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _repository;

  List<ChatConversation> _allConversations = [];
  StreamSubscription<List<ChatConversation>>? _conversationsSubscription;

  ChatBloc(this._repository) : super(ChatInitial()) {
    on<LoadChats>(_onLoadChats);
    on<SearchChats>(_onSearchChats);
    on<ConversationsUpdated>(_onConversationsUpdated);
  }

  // ── Task 12: Load real conversations ──────────────────────────────────────
  Future<void> _onLoadChats(
    LoadChats event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      _allConversations = await _repository.fetchConversations(
        currentUserId: event.currentUserId,
      );
      emit(ChatLoaded(List.from(_allConversations)));

      // Subscribe to live updates (new messages → re-fetch)
      await _conversationsSubscription?.cancel();
      _conversationsSubscription = _repository
          .watchConversations(currentUserId: event.currentUserId)
          .listen(
            (updated) => add(ConversationsUpdated(updated)),
            onError: (_) {},
          );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  void _onSearchChats(SearchChats event, Emitter<ChatState> emit) {
    final query = event.query.toLowerCase().trim();
    if (query.isEmpty) {
      emit(ChatLoaded(List.from(_allConversations)));
      return;
    }
    final filtered = _allConversations
        .where((c) =>
            c.name.toLowerCase().contains(query) ||
            c.lastMessage.toLowerCase().contains(query))
        .toList();
    emit(ChatLoaded(filtered, searchQuery: event.query));
  }

  void _onConversationsUpdated(
    ConversationsUpdated event,
    Emitter<ChatState> emit,
  ) {
    _allConversations = event.conversations;
    final currentState = state;
    if (currentState is ChatLoaded && currentState.searchQuery.isNotEmpty) {
      final q = currentState.searchQuery.toLowerCase();
      final filtered = _allConversations
          .where((c) =>
              c.name.toLowerCase().contains(q) ||
              c.lastMessage.toLowerCase().contains(q))
          .toList();
      emit(ChatLoaded(filtered, searchQuery: currentState.searchQuery));
    } else {
      emit(ChatLoaded(List.from(_allConversations)));
    }
  }

  @override
  Future<void> close() async {
    await _conversationsSubscription?.cancel();
    return super.close();
  }
}
