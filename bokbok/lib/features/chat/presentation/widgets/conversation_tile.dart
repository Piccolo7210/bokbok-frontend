import 'package:flutter/material.dart';
import 'package:badges/badges.dart' as badges;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/conversation_model.dart';
import 'avatar_widget.dart';

class ConversationTile extends StatelessWidget {
  final ConversationModel conversation;
  final VoidCallback onTap;
  final String? currentUserId;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
    this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final user = conversation.otherUser;
    final hasUnread = conversation.unreadCount > 0;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: AvatarWidget(
        user: user,
        size: 56,
        showOnlineIndicator: true,
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              user.name,
              style: hasUnread
                  ? AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    )
                  : AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (conversation.lastMessageAt != null)
            Text(
              _formatTime(conversation.lastMessageAt!),
              style: AppTextStyles.caption.copyWith(
                color: hasUnread ? AppColors.primary : AppColors.textSecondary,
                fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
        ],
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              _getMessagePreview(),
              style: conversation.lastMessagePreview == null
                  ? AppTextStyles.body2.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    )
                  : AppTextStyles.body2.copyWith(
                      color: hasUnread
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                      fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w400,
                      fontSize: hasUnread ? 14 : 13,
                      fontStyle: conversation.lastMessagePreview == 'This message was deleted'
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (hasUnread)
            badges.Badge(
              badgeContent: Text(
                conversation.unreadCount > 99
                    ? '99+'
                    : conversation.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              badgeStyle: badges.BadgeStyle(
                badgeColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              ),
            ),
        ],
      ),
    );
  }

  String _getMessagePreview() {
    final isSentByMe = currentUserId != null && 
        conversation.lastMessageSenderId == currentUserId;
    
    if (conversation.lastMessagePreview == null) {
      return 'No messages yet';
    }
    if (conversation.lastMessagePreview!.isEmpty) {
      return isSentByMe ? 'You sent a media' : 'Sent a media';
    }
    return isSentByMe ? 'You: ${conversation.lastMessagePreview}' : conversation.lastMessagePreview!;
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(time.year, time.month, time.day);
    final diffDays = today.difference(msgDay).inDays;

    if (diffDays == 0) {
      // Show actual clock time for today's messages
      final hour = time.hour;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
      return '$hour12:$minute $period';
    } else if (diffDays == 1) {
      return 'Yesterday';
    } else if (diffDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[time.weekday - 1];
    } else {
      return '${time.day}/${time.month}/${time.year}';
    }
  }
}
