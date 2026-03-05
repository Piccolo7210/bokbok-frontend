import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {}

class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageModel> messages;
  final bool hasMore;
  final bool isTyping;
  final bool isSending;

  const ChatLoaded({
    required this.messages,
    this.hasMore = true,
    this.isTyping = false,
    this.isSending = false,
  });

  ChatLoaded copyWith({
    List<MessageModel>? messages,
    bool? hasMore,
    bool? isTyping,
    bool? isSending,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      hasMore: hasMore ?? this.hasMore,
      isTyping: isTyping ?? this.isTyping,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [messages, hasMore, isTyping, isSending];
}

class ChatSending extends ChatState {
  final List<MessageModel> messages;

  const ChatSending(this.messages);

  @override
  List<Object?> get props => [messages];
}

class ChatError extends ChatState {
  final String message;

  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
