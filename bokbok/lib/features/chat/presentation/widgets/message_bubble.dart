import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/message_model.dart';
import 'message_status_icon.dart';
import 'voice_note_player.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMine;
  final VoidCallback? onLongPress;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isDeleted) {
      return _buildDeletedMessage();
    }

    return GestureDetector(
      onLongPress: onLongPress,
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(
            left: isMine ? 64 : 16,
            right: isMine ? 16 : 64,
            top: 4,
            bottom: 4,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isMine ? AppColors.sentBubble : AppColors.receivedBubble,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isMine ? 18 : 4),
              bottomRight: Radius.circular(isMine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildMessageContent(),
              const SizedBox(height: 4),
              _buildMessageFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeletedMessage() {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.only(
          left: isMine ? 64 : 16,
          right: isMine ? 16 : 64,
          top: 4,
          bottom: 4,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          'This message was deleted',
          style: AppTextStyles.caption.copyWith(
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent() {
    switch (message.type.toUpperCase()) {
      case 'IMAGE':
        return _buildImageMessage();
      case 'VIDEO':
        return _buildVideoMessage();
      case 'AUDIO':
        return _buildAudioMessage();
      case 'FILE':
        return _buildFileMessage();
      default:
        return Text(
          message.content ?? '',
          style: AppTextStyles.body2.copyWith(
            color: AppColors.textPrimary,
          ),
        );
    }
  }

  Widget _buildImageMessage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          if (message.mediaUrl != null)
            Image.network(
              message.mediaUrl!,
              width: 200,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 200,
                height: 200,
                color: AppColors.surface,
                child: const Icon(Icons.broken_image, color: AppColors.textSecondary),
              ),
            )
          else
            Container(
              width: 200,
              height: 200,
              color: AppColors.surface,
              child: const Icon(Icons.image, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoMessage() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.videocam, color: AppColors.textPrimary, size: 32),
        const SizedBox(width: 8),
        Text(
          'Video',
          style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildAudioMessage() {
    return VoiceNotePlayer(
      audioUrl: message.mediaUrl ?? '',
      duration: message.mediaDuration ?? 0,
      isMine: isMine,
    );
  }

  Widget _buildFileMessage() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.insert_drive_file, color: AppColors.textPrimary, size: 24),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            message.content ?? 'File',
            style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildMessageFooter() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat('HH:mm').format(message.createdAt),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
        if (isMine) ...[
          const SizedBox(width: 4),
          MessageStatusIcon(status: message.status, size: 12),
        ],
      ],
    );
  }
}
