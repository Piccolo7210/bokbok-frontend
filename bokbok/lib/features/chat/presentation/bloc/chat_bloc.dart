import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/message_model.dart';
import '../../../../services/websocket/websocket_service.dart';
import '../../../../core/storage/secure_storage.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRemoteDataSource _chatDataSource = ChatRemoteDataSource();
  final WebSocketService _wsService = WebSocketService.instance;
  final SecureStorage _storage = SecureStorage.instance;
  
  String? _currentConversationId;
  String? _currentReceiverId;
  String? _currentUserId;

  ChatBloc() : super(ChatInitial()) {
    on<LoadMessages>(_onLoadMessages);
    on<LoadMoreMessages>(_onLoadMoreMessages);
    on<SendMessage>(_onSendMessage);
    on<MessageReceived>(_onMessageReceived);
    on<TypingReceived>(_onTypingReceived);
    on<MessageStatusUpdated>(_onMessageStatusUpdated);
    on<DeleteMessage>(_onDeleteMessage);
    on<MarkMessagesRead>(_onMarkMessagesRead);
    on<SendTyping>(_onSendTyping);
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    _currentUserId = await _storage.getUserId();
  }

  Future<void> _onLoadMessages(
    LoadMessages event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading());
    try {
      _currentConversationId = event.conversationId;
      _currentReceiverId = event.receiverId;
      final messages = await _chatDataSource.getMessages(
        conversationId: event.conversationId,
      );
      emit(ChatLoaded(
        messages: messages.reversed.toList(),
        hasMore: messages.length >= 30,
      ));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  Future<void> _onLoadMoreMessages(
    LoadMoreMessages event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    try {
      final moreMessages = await _chatDataSource.getMessages(
        conversationId: event.conversationId,
        page: event.page,
      );
      
      final allMessages = [...moreMessages.reversed, ...currentState.messages];
      emit(currentState.copyWith(
        messages: allMessages,
        hasMore: moreMessages.length >= 30,
      ));
    } catch (e) {
      // Silently fail for pagination
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    _currentReceiverId = event.receiverId;

    final senderId = _currentUserId ?? 'me';

    // Create a temporary message for optimistic UI
    final tempMessage = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: _currentConversationId ?? '',
      senderId: senderId,
      type: event.type,
      content: event.content,
      status: 'SENDING',
      isDeleted: false,
      createdAt: DateTime.now(),
    );

    // Add temp message to current messages list
    final messagesWithTemp = [...currentState.messages, tempMessage];
    
    emit(currentState.copyWith(
      messages: messagesWithTemp,
      isSending: true,
    ));

    try {
      // Send via WebSocket
      _wsService.sendMessage(
        receiverId: event.receiverId,
        type: event.type,
        content: event.content,
      );

      // Update the temp message status to SENT
      final updatedMessages = messagesWithTemp.map((m) {
        if (m.id == tempMessage.id) {
          return m.copyWith(status: 'SENT');
        }
        return m;
      }).toList();

      emit(currentState.copyWith(
        messages: updatedMessages,
        isSending: false,
      ));
    } catch (e) {
      // Mark as failed
      final updatedMessages = messagesWithTemp.map((m) {
        if (m.id == tempMessage.id) {
          return m.copyWith(status: 'FAILED');
        }
        return m;
      }).toList();
      
      emit(currentState.copyWith(
        messages: updatedMessages,
        isSending: false,
      ));
    }
  }

  void _onMessageReceived(
    MessageReceived event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    // Only add message if it's for the current conversation
    if (event.message.conversationId == _currentConversationId) {
      final newMessage = MessageModel(
        id: event.message.id,
        conversationId: event.message.conversationId,
        senderId: event.message.senderId,
        type: event.message.type,
        content: event.message.content,
        mediaUrl: event.message.mediaUrl,
        mediaDuration: event.message.mediaDuration,
        status: event.message.status,
        isDeleted: false,
        createdAt: event.message.createdAt,
      );

      emit(currentState.copyWith(
        messages: [...currentState.messages, newMessage],
      ));
    }
  }

  void _onTypingReceived(
    TypingReceived event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    if (event.event.conversationId == _currentConversationId) {
      emit(currentState.copyWith(isTyping: event.event.isTyping));
    }
  }

  void _onMessageStatusUpdated(
    MessageStatusUpdated event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    if (event.event.conversationId == _currentConversationId) {
      final updatedMessages = currentState.messages.map((m) {
        if (m.id == event.event.messageId) {
          return m.copyWith(status: event.event.status);
        }
        return m;
      }).toList();

      emit(currentState.copyWith(messages: updatedMessages));
    }
  }

  Future<void> _onDeleteMessage(
    DeleteMessage event,
    Emitter<ChatState> emit,
  ) async {
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    try {
      await _chatDataSource.deleteMessage(event.messageId);
      
      final updatedMessages = currentState.messages.where((m) => m.id != event.messageId).toList();
      emit(currentState.copyWith(messages: updatedMessages));
    } catch (e) {
      // Handle error
    }
  }

  void _onMarkMessagesRead(
    MarkMessagesRead event,
    Emitter<ChatState> emit,
  ) {
    // Mark all unread messages as read
    final currentState = state;
    if (currentState is! ChatLoaded) return;

    final updatedMessages = currentState.messages.map((m) {
      if (m.senderId != _currentUserId && m.status != 'READ') {
        return m.copyWith(status: 'READ');
      }
      return m;
    }).toList();

    emit(currentState.copyWith(messages: updatedMessages));
  }

  void _onSendTyping(
    SendTyping event,
    Emitter<ChatState> emit,
  ) {
    if (_currentReceiverId != null) {
      _wsService.sendTyping(
        receiverId: _currentReceiverId!,
        conversationId: event.conversationId,
        isTyping: event.isTyping,
      );
    }
  }

  void setConversationInfo(String conversationId, String receiverId) {
    _currentConversationId = conversationId;
    _currentReceiverId = receiverId;
  }
}
