import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../bloc/message_bloc.dart';
import '../../domain/entities/message_entity.dart';

class ChatRoomPage extends StatefulWidget {
  final String peerId;
  final String chatId;       // pre-resolved chatId from dashboard (or empty if from People)
  final String name;
  final String? imageUrl;
  final bool isOnline;
  final String currentUserId;

  const ChatRoomPage({
    super.key,
    required this.peerId,
    this.chatId = '',
    required this.name,
    this.imageUrl,
    this.isOnline = false,
    required this.currentUserId,
  });

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // LoadMessages resolves or creates the chatId, fetches history,
    // subscribes to realtime, and marks messages as seen (Task 17).
    context.read<MessageBloc>().add(
          LoadMessages(
            peerId: widget.peerId,
            currentUserId: widget.currentUserId,
          ),
        );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool animated = true}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        if (animated) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        } else {
          _scrollController.jumpTo(
            _scrollController.position.maxScrollExtent,
          );
        }
      }
    });
  }

  void _onSendTextMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    context.read<MessageBloc>().add(SendTextMessage(text));
    _textController.clear();
    _scrollToBottom();
  }

  void _onSendImageMessage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(vertical: 20.0, horizontal: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Send Image',
                style: TextStyle(
                  fontFamily: 'Urbanist',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildImageOption(
                    label: 'Food',
                    imageUrl:
                        'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400',
                  ),
                  const SizedBox(width: 12),
                  _buildImageOption(
                    label: 'Coffee',
                    imageUrl:
                        'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400',
                  ),
                  const SizedBox(width: 12),
                  _buildImageOption(
                    label: 'Sunset',
                    imageUrl:
                        'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageOption({
    required String label,
    required String imageUrl,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<MessageBloc>().add(SendImageMessage(imageUrl));
          Navigator.pop(context);
          _scrollToBottom();
        },
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(imageUrl,
                  height: 80, width: double.infinity, fit: BoxFit.cover),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Urbanist',
                    fontSize: 12,
                    color: AppColors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:
          const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            Expanded(
              child: BlocConsumer<MessageBloc, MessageState>(
                listener: (context, state) {
                  if (state is MessageLoaded) {
                    _scrollToBottom();
                  }
                },
                builder: (context, state) {
                  if (state is MessageLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primary),
                    );
                  }
                  if (state is MessageLoaded) {
                    final list = state.messages;
                    if (list.isEmpty) {
                      return const Center(
                        child: Text(
                          'Say hello! 👋',
                          style: TextStyle(
                            fontFamily: 'Urbanist',
                            fontSize: 16,
                            color: AppColors.grey,
                          ),
                        ),
                      );
                    }
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 16.0),
                      itemCount: list.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, index) {
                        final msg = list[index];
                        final isMe = msg.senderId == widget.currentUserId;
                        return _buildMessageBubble(msg, isMe);
                      },
                    );
                  }
                  if (state is MessageError) {
                    return Center(
                      child: Text(state.message,
                          style: const TextStyle(color: AppColors.grey)),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leadingWidth: 70,
      leading: Padding(
        padding: const EdgeInsets.only(left: 20.0, top: 6.0, bottom: 6.0),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: AppColors.dark.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Padding(
              padding: EdgeInsets.only(left: 6.0),
              child: Icon(Icons.arrow_back_ios,
                  color: AppColors.dark, size: 16),
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          _buildAppBarAvatar(),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.name,
                style: const TextStyle(
                  fontFamily: 'Urbanist',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.dark,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.isOnline ? Colors.green : AppColors.grey,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.isOnline ? 'Online' : 'Offline',
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                      color: widget.isOnline ? Colors.green : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBarAvatar() {
    const double s = 40;
    return Container(
      width: s,
      height: s,
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(s / 2),
        child: widget.imageUrl != null
            ? Image.network(
                widget.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _buildFallbackAvatar(s),
              )
            : _buildFallbackAvatar(s),
      ),
    );
  }

  Widget _buildFallbackAvatar(double size) {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Text(
        widget.name.isNotEmpty ? widget.name[0].toUpperCase() : '?',
        style: TextStyle(
          color: AppColors.secondary,
          fontWeight: FontWeight.w600,
          fontSize: size * 0.4,
        ),
      ),
    );
  }

  Widget _buildMessageBubble(MessageEntity message, bool isMe) {
    final timeStr = DateFormat('h:mm a').format(message.createdAt);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: message.isImage
                  ? const EdgeInsets.all(4.0)
                  : const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 12.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
                gradient: isMe ? AppColors.primaryGradient : null,
                color: isMe ? null : AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.dark.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: message.isImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        message.content,
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            height: 180,
                            width: 220,
                            color: AppColors.lightGrey,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(
                                color: AppColors.primary),
                          );
                        },
                        errorBuilder: (_, _, _) => Container(
                          height: 80,
                          width: 120,
                          color: AppColors.lightGrey,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image_outlined,
                              color: AppColors.grey),
                        ),
                      ),
                    )
                  : Text(
                      message.content,
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: isMe ? AppColors.white : AppColors.dark,
                      ),
                    ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeStr,
                    style: const TextStyle(
                        fontFamily: 'Urbanist',
                        fontSize: 11,
                        color: AppColors.grey),
                  ),
                  // Task 17 — read receipt tick for sent messages
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    _buildStatusIcon(message.status),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Double tick = delivered/seen, single tick = sent
  Widget _buildStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.seen:
        return const Icon(Icons.done_all_rounded,
            size: 14, color: AppColors.primary);
      case MessageStatus.delivered:
        return const Icon(Icons.done_all_rounded,
            size: 14, color: AppColors.grey);
      case MessageStatus.sent:
        return const Icon(Icons.done_rounded,
            size: 14, color: AppColors.grey);
    }
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
        child: Row(
          children: [
            GestureDetector(
              onTap: _onSendImageMessage,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.add, color: AppColors.dark, size: 26),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.dark.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: _textController,
                  textInputAction: TextInputAction.send,
                  style: const TextStyle(
                    fontFamily: 'Urbanist',
                    color: AppColors.dark,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Write a message...',
                    hintStyle: TextStyle(
                      fontFamily: 'Urbanist',
                      color: AppColors.grey,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onSubmitted: (_) => _onSendTextMessage(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: _onSendTextMessage,
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Padding(
                  padding: EdgeInsets.only(left: 2.0),
                  child: Icon(Icons.near_me_rounded,
                      color: AppColors.white, size: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
