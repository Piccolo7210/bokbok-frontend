import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ChatInputBar extends StatefulWidget {
  final Function(String) onSendMessage;
  final Function(bool) onTyping;
  final Function(String type)? onAttachmentTap;
  final Function(String filePath, int duration)? onVoiceNoteComplete;

  const ChatInputBar({
    super.key,
    required this.onSendMessage,
    required this.onTyping,
    this.onAttachmentTap,
    this.onVoiceNoteComplete,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  Timer? _typingTimer;
  bool _hasText = false;
  bool _isRecordingVoice = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = _controller.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }

    if (hasText) {
      widget.onTyping(true);
      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        widget.onTyping(false);
      });
    }
  }

  void _handleSend() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    widget.onSendMessage(text);
    widget.onTyping(false);
    _controller.clear();
    _typingTimer?.cancel();
  }

  void _handleVoiceNoteStart() {
    HapticFeedback.mediumImpact();
    setState(() => _isRecordingVoice = true);
  }

  void _handleVoiceNoteEnd() {
    setState(() => _isRecordingVoice = false);
  }

  void _handleVoiceNoteComplete(String filePath, int duration) {
    setState(() => _isRecordingVoice = false);
    widget.onVoiceNoteComplete?.call(filePath, duration);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Attachment button
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                color: AppColors.textSecondary,
              ),
              onPressed: widget.onAttachmentTap != null 
                  ? () => widget.onAttachmentTap!('attachment')
                  : null,
            ),
            // Text input
            Expanded(
              child: Container(
                constraints: const BoxConstraints(maxHeight: 120),
                decoration: BoxDecoration(
                  color: AppColors.inputBg,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTextStyles.body2.copyWith(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Message',
                    hintStyle: AppTextStyles.body2.copyWith(
                      color: AppColors.textHint,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),
            // Send button / Mic button
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _hasText ? _handleSend : null,
              onLongPressStart: (_) => _handleVoiceNoteStart(),
              onLongPressEnd: (_) => _handleVoiceNoteEnd(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _hasText ? AppColors.primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _hasText ? Icons.send : Icons.mic,
                  color: _hasText 
                      ? Colors.white 
                      : (_isRecordingVoice ? AppColors.error : AppColors.textSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
