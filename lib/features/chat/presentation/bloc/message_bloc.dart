import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';

part 'message_event.dart';
part 'message_state.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Task 18 fix: MessageBloc now tracks activeChatId explicitly.
// Old bug: _getActivePeerId() matched by message ID which was fragile.
// New approach: chatId is stored as a field, passed into every event.
// ─────────────────────────────────────────────────────────────────────────────

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageRepository _repository;
  final ChatRepository _chatRepository;

  String? _activeChatId;        // Task 18 — explicit tracking
  String? _currentUserId;
  StreamSubscription<MessageEntity>? _realtimeSubscription;

  MessageBloc(this._repository, this._chatRepository)
      : super(MessageInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<SendTextMessage>(_onSendTextMessage);
    on<SendImageMessage>(_onSendImageMessage);
    on<NewMessageReceived>(_onNewMessageReceived); // fired by realtime
  }

  // ── Task 14 & 15 & 16 ─────────────────────────────────────────────────────
  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<MessageState> emit,
  ) async {
    emit(MessageLoading());
    try {
      _currentUserId = event.currentUserId;

      // Task 13: Get or create the chat between current user and peer
      final chatId = await _chatRepository.getOrCreateChat(
        currentUserId: event.currentUserId,
        peerId: event.peerId,
      );
      _activeChatId = chatId; // Task 18 — store it explicitly

      // Task 14: Load existing messages
      final messages = await _repository.fetchMessages(chatId: chatId);
      emit(MessageLoaded(messages, chatId: chatId));

      // Task 17: Mark all received messages as seen immediately on open
      await _repository.markMessagesAsSeen(
        chatId: chatId,
        currentUserId: event.currentUserId,
      );

      // Task 16: Subscribe to new incoming messages via Realtime
      await _realtimeSubscription?.cancel();
      _realtimeSubscription = _repository
          .watchNewMessages(chatId: chatId)
          .listen(
            (msg) => add(NewMessageReceived(msg)),
            onError: (_) {},
          );
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }

  // ── Send text message ──────────────────────────────────────────────────────
  Future<void> _onSendTextMessage(
    SendTextMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;
    if (_activeChatId == null || _currentUserId == null) return;

    // Optimistic UI: add locally before server confirms
    final optimistic = MessageEntity(
      id: 'optimistic_${DateTime.now().millisecondsSinceEpoch}',
      chatId: _activeChatId!,
      senderId: _currentUserId!,
      content: event.text,
      status: MessageStatus.sent,
      createdAt: DateTime.now(),
    );

    final updatedMessages = [...currentState.messages, optimistic];
    emit(MessageLoaded(updatedMessages, chatId: _activeChatId!));

    try {
      // Persist to Supabase — this INSERT also triggers the other user's Realtime
      final saved = await _repository.sendMessage(
        chatId: _activeChatId!,
        senderId: _currentUserId!,
        content: event.text,
        type: MessageType.text,
      );

      // Replace optimistic message with real one from DB
      final confirmed = currentState.messages
          .where((m) => !m.id.startsWith('optimistic_'))
          .toList()
        ..add(saved);
      emit(MessageLoaded(confirmed, chatId: _activeChatId!));
    } catch (_) {
      // Revert optimistic on failure
      emit(MessageLoaded(currentState.messages, chatId: _activeChatId!));
    }
  }

  // ── Send image message ─────────────────────────────────────────────────────
  Future<void> _onSendImageMessage(
    SendImageMessage event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded) return;
    if (_activeChatId == null || _currentUserId == null) return;

    try {
      final saved = await _repository.sendMessage(
        chatId: _activeChatId!,
        senderId: _currentUserId!,
        content: event.imageUrl,
        type: MessageType.image,
      );
      emit(MessageLoaded(
        [...currentState.messages, saved],
        chatId: _activeChatId!,
      ));
    } catch (_) {}
  }

  // ── Realtime: new message arrived from the other user ─────────────────────
  //
  // This fires when Supabase pushes an INSERT event.
  // We check: is this message already in our list? (avoid duplicate from optimistic)
  // Then append it and mark it as seen immediately.
  void _onNewMessageReceived(
    NewMessageReceived event,
    Emitter<MessageState> emit,
  ) {
    final currentState = state;
    if (currentState is! MessageLoaded) return;

    final msg = event.message;

    // Skip if it's our own message (we already added it optimistically)
    if (msg.senderId == _currentUserId) return;

    // Skip duplicates
    final alreadyExists = currentState.messages.any((m) => m.id == msg.id);
    if (alreadyExists) return;

    final updated = [...currentState.messages, msg];
    emit(MessageLoaded(updated, chatId: _activeChatId!));

    // Task 17: mark it as seen right away since user has the room open
    if (_activeChatId != null && _currentUserId != null) {
      _repository.markMessagesAsSeen(
        chatId: _activeChatId!,
        currentUserId: _currentUserId!,
      );
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSubscription?.cancel();
    return super.close();
  }
}
