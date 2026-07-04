import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/supabase_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/chat_model.dart';
import '../models/message_model.dart';
import '../../domain/entities/message_entity.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SUPABASE CONCEPTS USED HERE
//
// 1. UPSERT  — insert a row, or do nothing/update if it already exists.
//    Used for getOrCreateChat: if Alice→Bob chat exists, return it.
//    We use `onConflict: 'participant_one,participant_two'` which targets
//    our unique_chat_pair index.
//
// 2. NESTED SELECT (PostgREST resource embedding)
//    .select('*, messages(*)')  means: give me chats + all their messages.
//    The FK chats.id ← messages.chat_id makes this automatic.
//
// 3. REALTIME .stream()
//    Opens a WebSocket. Every INSERT/UPDATE/DELETE on that table fires an
//    emission. We use it on `messages` to power live chat updates.
//
// 4. eq / neq / order / limit / count
//    These are query modifiers identical to SQL WHERE/ORDER BY/LIMIT/COUNT.
// ─────────────────────────────────────────────────────────────────────────────

abstract class ChatRemoteDataSource {
  Future<String> getOrCreateChat({
    required String currentUserId,
    required String peerId,
  });

  Future<List<ChatModel>> fetchConversations({required String currentUserId});
  Stream<List<ChatModel>> watchConversations({required String currentUserId});
}

abstract class MessageRemoteDataSource {
  Future<List<MessageModel>> fetchMessages({required String chatId});
  Stream<MessageEntity> watchNewMessages({required String chatId});
  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    required MessageType type,
  });
  Future<void> markMessagesAsSeen({
    required String chatId,
    required String currentUserId,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// CHAT DATASOURCE IMPLEMENTATION
// ─────────────────────────────────────────────────────────────────────────────

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final SupabaseClient _client;

  ChatRemoteDataSourceImpl(this._client);

  // ── Task 13: Get or create a 1-to-1 chat ──────────────────────────────────
  //
  // The unique index on (least(p1,p2), greatest(p1,p2)) means
  // Alice→Bob and Bob→Alice are the SAME chat.
  // We always store participant_one = lexicographically smaller UUID.
  @override
  Future<String> getOrCreateChat({
    required String currentUserId,
    required String peerId,
  }) async {
    try {
      // Normalize order so the pair is always the same regardless of who initiates
      final p1 = currentUserId.compareTo(peerId) <= 0 ? currentUserId : peerId;
      final p2 = currentUserId.compareTo(peerId) <= 0 ? peerId : currentUserId;

      // Try to find existing chat first
      final existing = await _client
          .from(SupabaseConstants.chatsTable)
          .select('id')
          .eq('participant_one', p1)
          .eq('participant_two', p2)
          .maybeSingle();

      if (existing != null) {
        return existing['id'] as String;
      }

      // Create new chat
      final created = await _client
          .from(SupabaseConstants.chatsTable)
          .insert({'participant_one': p1, 'participant_two': p2})
          .select('id')
          .single();

      return created['id'] as String;
    } catch (e) {
      throw ServerException('Failed to get or create chat: $e');
    }
  }

  // ── Task 10 & 11: Fetch conversations with last message + unread count ─────
  //
  // We build each ChatModel from 3 separate queries:
  //   1. Get all chats where user participates
  //   2. For each chat, get the other user's profile + presence
  //   3. For each chat, get last message + unread count
  //
  // This is more readable than a single massive PostgREST join and
  // easier to debug when something goes wrong.
  @override
  Future<List<ChatModel>> fetchConversations({
    required String currentUserId,
  }) async {
    try {
      // Step 1: get all chat IDs the user belongs to
      final chatsResponse = await _client
          .from(SupabaseConstants.chatsTable)
          .select('id, participant_one, participant_two, created_at')
          .or('participant_one.eq.$currentUserId,participant_two.eq.$currentUserId')
          .order('created_at', ascending: false);

      if (chatsResponse.isEmpty) return [];

      final List<ChatModel> conversations = [];

      for (final chat in chatsResponse) {
        final chatId = chat['id'] as String;

        // Determine the peer (the other participant)
        final peerId = (chat['participant_one'] as String) == currentUserId
            ? chat['participant_two'] as String
            : chat['participant_one'] as String;

        // Step 2: fetch peer's profile + presence
        final peerProfile = await _client
            .from(SupabaseConstants.usersTable)
            .select('full_name, avatar_url, user_presence(is_online)')
            .eq('id', peerId)
            .maybeSingle();

        if (peerProfile == null) continue;

        final peerName = peerProfile['full_name'] as String? ?? 'Unknown';
        final peerAvatar = peerProfile['avatar_url'] as String?;
        final presence = peerProfile['user_presence'] as Map<String, dynamic>?;
        final isOnline = presence?['is_online'] as bool? ?? false;

        // Step 3a: get last message
        final lastMsgResponse = await _client
            .from(SupabaseConstants.messagesTable)
            .select('content, type, created_at, sender_id')
            .eq('chat_id', chatId)
            .order('created_at', ascending: false)
            .limit(1);

        String lastMessage = 'No messages yet';
        String lastMessageType = 'text';
        DateTime? lastMessageTime;

        if (lastMsgResponse.isNotEmpty) {
          final msg = lastMsgResponse.first;
          lastMessageType = msg['type'] as String? ?? 'text';
          lastMessage = lastMessageType == 'image'
              ? '📷 Image'
              : (msg['content'] as String? ?? '');
          lastMessageTime =
              DateTime.parse(msg['created_at'] as String).toLocal();
        }

        // Step 3b: Task 11 — count unread messages
        // Unread = messages in this chat, NOT sent by me, status != 'seen'
        final unreadResponse = await _client
            .from(SupabaseConstants.messagesTable)
            .select('id')
            .eq('chat_id', chatId)
            .neq('sender_id', currentUserId)
            .neq('status', 'seen');

        final unreadCount = unreadResponse.length;

        conversations.add(ChatModel.fromParts(
          chatId: chatId,
          peerId: peerId,
          peerName: peerName,
          peerAvatar: peerAvatar,
          peerIsOnline: isOnline,
          lastMessage: lastMessage,
          lastMessageType: lastMessageType,
          lastMessageTime: lastMessageTime,
          unreadCount: unreadCount,
        ));
      }

      // Sort by most recent message
      conversations.sort((a, b) {
        if (a.lastMessageTime == null) return 1;
        if (b.lastMessageTime == null) return -1;
        return b.lastMessageTime!.compareTo(a.lastMessageTime!);
      });

      return conversations;
    } catch (e) {
      throw ServerException('Failed to fetch conversations: $e');
    }
  }

  // ── Realtime: re-fetch conversations when any message changes ──────────────
  //
  // .stream() on messages fires on every INSERT/UPDATE.
  // Each emission triggers a full conversation re-fetch.
  // This ensures last message preview + unread count are always fresh.
  @override
  Stream<List<ChatModel>> watchConversations({
    required String currentUserId,
  }) {
    return _client
        .from(SupabaseConstants.messagesTable)
        .stream(primaryKey: ['id'])
        .asyncMap((_) => fetchConversations(currentUserId: currentUserId));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// MESSAGE DATASOURCE IMPLEMENTATION
// ─────────────────────────────────────────────────────────────────────────────

class MessageRemoteDataSourceImpl implements MessageRemoteDataSource {
  final SupabaseClient _client;

  // Tracks active Realtime channel per chatId so we can clean up properly
  RealtimeChannel? _activeChannel;

  MessageRemoteDataSourceImpl(this._client);

  // ── Task 14: One-time fetch of all messages (oldest first) ─────────────────
  @override
  Future<List<MessageModel>> fetchMessages({required String chatId}) async {
    try {
      final response = await _client
          .from(SupabaseConstants.messagesTable)
          .select()
          .eq('chat_id', chatId)
          .order('created_at'); // ascending — oldest first

      return (response as List)
          .map((row) => MessageModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ServerException('Failed to fetch messages: $e');
    }
  }

  // ── Task 16: Realtime subscription for new messages ────────────────────────
  //
  // HOW SUPABASE REALTIME CHANNELS WORK:
  //
  // Unlike .stream() which gives you the full table state,
  // .channel() lets you subscribe to specific Postgres changes
  // with fine-grained filters (like "only new messages for chat_id = X").
  //
  // Flow:
  //   1. Create a named channel (name must be unique per subscription)
  //   2. Add a postgres_changes listener filtered by chat_id
  //   3. Subscribe — opens WebSocket
  //   4. Each INSERT fires the callback with the new row payload
  //   5. We parse it into a MessageModel and add to the stream
  @override
  Stream<MessageEntity> watchNewMessages({required String chatId}) {
    // Remove old channel if switching chats
    _activeChannel?.unsubscribe();

    final controller = RealtimeStreamWrapper<MessageEntity>();

    _activeChannel = _client
        .channel('messages:$chatId')  // unique channel name per chat
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,  // only new messages
          schema: 'public',
          table: SupabaseConstants.messagesTable,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'chat_id',
            value: chatId,
          ),
          callback: (payload) {
            // payload.newRecord is the newly inserted row as Map<String,dynamic>
            try {
              final model = MessageModel.fromJson(
                payload.newRecord,
              );
              controller.add(model.toEntity());
            } catch (_) {}
          },
        )
        .subscribe();

    controller.onCancel = () {
      _activeChannel?.unsubscribe();
      _activeChannel = null;
    };

    return controller.stream;
  }

  // ── Task 15: Send a message ────────────────────────────────────────────────
  //
  // We INSERT into messages and return the created row.
  // The INSERT triggers Realtime for the other participant automatically.
  @override
  Future<MessageModel> sendMessage({
    required String chatId,
    required String senderId,
    required String content,
    required MessageType type,
  }) async {
    try {
      final payload = {
        'chat_id': chatId,
        'sender_id': senderId,
        'content': content,
        'type': type.name,   // 'text' or 'image'
        'status': 'sent',
      };

      final response = await _client
          .from(SupabaseConstants.messagesTable)
          .insert(payload)
          .select()
          .single();

      return MessageModel.fromJson(response);
    } catch (e) {
      throw ServerException('Failed to send message: $e');
    }
  }

  // ── Task 17: Mark all incoming messages as 'seen' ──────────────────────────
  //
  // Called when the user opens the ChatRoomPage.
  // Updates status = 'seen' for all messages in this chat that:
  //   - are NOT sent by the current user (we only mark others' messages)
  //   - are not already 'seen'
  @override
  Future<void> markMessagesAsSeen({
    required String chatId,
    required String currentUserId,
  }) async {
    try {
      await _client
          .from(SupabaseConstants.messagesTable)
          .update({'status': 'seen'})
          .eq('chat_id', chatId)
          .neq('sender_id', currentUserId)
          .neq('status', 'seen');  // avoid unnecessary writes
    } catch (e) {
      // Non-critical — don't throw, just log silently
    }
  }
}

// Thin StreamController wrapper to manage the realtime stream lifecycle.
// Renamed to RealtimeStreamWrapper to avoid conflict with dart:async StreamController.
class RealtimeStreamWrapper<T> {
  final _controller = StreamController<T>.broadcast();
  void Function()? onCancel;

  Stream<T> get stream => _controller.stream;

  void add(T event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  void close() => _controller.close();
}
