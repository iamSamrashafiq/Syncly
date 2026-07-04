import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/chat_bloc.dart';
import '../widgets/chat_tile.dart';
import '../widgets/search_input.dart';
import 'chat_room_page.dart';

class ChatDashboardPage extends StatefulWidget {
  const ChatDashboardPage({super.key});

  @override
  State<ChatDashboardPage> createState() => _ChatDashboardPageState();
}

class _ChatDashboardPageState extends State<ChatDashboardPage> {
  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  void _loadChats() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      context.read<ChatBloc>().add(LoadChats(authState.user.id));
    }
  }

  /// Human-readable relative time for the last message timestamp.
  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return DateFormat('h:mm a').format(time);
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return DateFormat('EEE').format(time);
    return DateFormat('dd/MM/yy').format(time);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24.0, 16.0, 24.0, 12.0),
                child: SearchInput(
                  onChanged: (q) =>
                      context.read<ChatBloc>().add(SearchChats(q)),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24.0, vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Messages',
                      style: TextStyle(
                        fontFamily: 'Urbanist',
                        fontWeight: FontWeight.w600,
                        fontSize: 22,
                        color: AppColors.dark,
                      ),
                    ),
                    TextButton(
                      onPressed: _loadChats,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Refresh',
                        style: TextStyle(
                          fontFamily: 'Urbanist',
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary),
                      );
                    }

                    if (state is ChatLoaded) {
                      final list = state.conversations;
                      if (list.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.chat_bubble_outline_rounded,
                                  size: 48, color: AppColors.grey),
                              SizedBox(height: 12),
                              Text(
                                'No conversations yet.\nGo to People to start chatting!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 15,
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(
                            24.0, 0, 24.0, 120.0),
                        itemCount: list.length,
                        physics: const BouncingScrollPhysics(),
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final chat = list[index];
                          return ChatTile(
                            conversation: chat,
                            timeLabel: _formatTime(chat.lastMessageTime),
                            onTap: () {
                              final authState =
                                  context.read<AuthBloc>().state;
                              if (authState is Authenticated) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatRoomPage(
                                      peerId: chat.peerId,
                                      chatId: chat.id,
                                      name: chat.name,
                                      imageUrl: chat.imageUrl,
                                      isOnline: chat.isOnline,
                                      currentUserId: authState.user.id,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      );
                    }

                    if (state is ChatError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wifi_off_rounded,
                                color: AppColors.grey, size: 40),
                            const SizedBox(height: 12),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontFamily: 'Urbanist',
                                  fontSize: 14,
                                  color: AppColors.grey),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: _loadChats,
                              child: const Text('Retry',
                                  style:
                                      TextStyle(color: AppColors.primary)),
                            ),
                          ],
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
