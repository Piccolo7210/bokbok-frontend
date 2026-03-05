import 'package:equatable/equatable.dart';
import '../../../../services/websocket/websocket_event.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class LoadMessages extends ChatEvent {
  final String conversationId;
  final String receiverId;

  const LoadMessages({
    required this.conversationId,
    required this.receiverId,
  });

  @override
  List<Object?> get props => [conversationId, receiverId];
}

class LoadMoreMessages extends ChatEvent {
  final String conversationId;
  final int page;

  const LoadMoreMessages(this.conversationId, this.page);

  @override
  List<Object?> get props => [conversationId, page];
}

class SendMessage extends ChatEvent {
  final String receiverId;
  final String? content;
  final String type;

  const SendMessage({
    required this.receiverId,
    this.content,
    this.type = 'TEXT',
  });

  @override
  List<Object?> get props => [receiverId, content, type];
}

class MessageReceived extends ChatEvent {
  final IncomingMessage message;

  const MessageReceived(this.message);

  @override
  List<Object?> get props => [message];
}

class TypingReceived extends ChatEvent {
  final TypingEvent event;

  const TypingReceived(this.event);

  @override
  List<Object?> get props => [event];
}

class MessageStatusUpdated extends ChatEvent {
  final MessageStatusEvent event;

  const MessageStatusUpdated(this.event);

  @override
  List<Object?> get props => [event];
}

class DeleteMessage extends ChatEvent {
  final String messageId;

  const DeleteMessage(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class MarkMessagesRead extends ChatEvent {}

class SendTyping extends ChatEvent {
  final String conversationId;
  final bool isTyping;

  const SendTyping(this.conversationId, this.isTyping);

  @override
  List<Object?> get props => [conversationId, isTyping];
}
