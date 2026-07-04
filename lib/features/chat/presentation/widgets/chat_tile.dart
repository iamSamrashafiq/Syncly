import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/chat_entity.dart';

class ChatTile extends StatelessWidget {
  final ChatConversation conversation;
  final String timeLabel;
  final VoidCallback onTap;

  const ChatTile({
    super.key,
    required this.conversation,
    required this.timeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 12.0),
        child: Row(
          children: [
            _buildAvatar(),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.name,
                    style: const TextStyle(
                      fontFamily: 'Urbanist',
                      fontWeight: FontWeight.w600,
                      fontSize: 17,
                      color: AppColors.dark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    conversation.lastMessageType == 'image' &&
                            conversation.lastMessage == '📷 Image'
                        ? '📷 Image'
                        : conversation.lastMessage,
                    style: TextStyle(
                      fontFamily: 'Urbanist',
                      fontWeight: conversation.unreadCount > 0
                          ? FontWeight.w600
                          : FontWeight.w500,
                      fontSize: 14,
                      color: conversation.unreadCount > 0
                          ? AppColors.dark
                          : AppColors.grey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeLabel,
                  style: TextStyle(
                    fontFamily: 'Urbanist',
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                    color: conversation.unreadCount > 0
                        ? AppColors.primary
                        : AppColors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                if (conversation.unreadCount > 0)
                  Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${conversation.unreadCount > 99 ? "99+" : conversation.unreadCount}',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 20, width: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    const double size = 60;
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.dark.withValues(alpha: 0.04),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size / 2),
            child: conversation.imageUrl != null
                ? Image.network(
                    conversation.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildFallbackAvatar(),
                    loadingBuilder: (_, child, progress) {
                      if (progress == null) return child;
                      return _buildFallbackAvatar();
                    },
                  )
                : _buildFallbackAvatar(),
          ),
        ),
        // Online presence dot
        Positioned(
          bottom: 2,
          right: 2,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: conversation.isOnline ? Colors.green : AppColors.grey,
              border: Border.all(color: AppColors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFallbackAvatar() {
    return Container(
      color: AppColors.secondary.withValues(alpha: 0.1),
      alignment: Alignment.center,
      child: Text(
        conversation.name.isNotEmpty
            ? conversation.name[0].toUpperCase()
            : '?',
        style: const TextStyle(
          color: AppColors.secondary,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
    );
  }
}
