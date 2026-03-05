import 'package:flutter/material.dart';

class ChatScreen extends StatelessWidget {
  final String conversationId;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserAvatar;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserAvatar,
  });

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(child: Text('Chat', style: TextStyle(color: Colors.white))),
      );
}