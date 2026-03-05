import 'package:equatable/equatable.dart';
import '../../../../services/websocket/websocket_event.dart';

abstract class ChatListEvent extends Equatable {
  const ChatListEvent();

  @override
  List<Object?> get props => [];
}

class LoadConversations extends ChatListEvent {}

class RefreshConversations extends ChatListEvent {}

class NewMessageReceived extends ChatListEvent {
  final IncomingMessage message;

  const NewMessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}

class MessageSent extends ChatListEvent {
  final String conversationId;
  final String? content;
  final DateTime sentAt;

  const MessageSent({
    required this.conversationId,
    this.content,
    required this.sentAt,
  });

  @override
  List<Object?> get props => [conversationId, content, sentAt];
}

class ConversationUpdated extends ChatListEvent {
  final String conversationId;

  const ConversationUpdated(this.conversationId);

  @override
  List<Object?> get props => [conversationId];
}
