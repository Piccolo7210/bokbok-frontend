import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import 'chat_list_event.dart';
import 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRemoteDataSource _chatDataSource = ChatRemoteDataSource();
  String? _currentUserId;

  ChatListBloc() : super(ChatListInitial()) {
    on<LoadConversations>(_onLoadConversations);
    on<RefreshConversations>(_onRefreshConversations);
    on<NewMessageReceived>(_onNewMessageReceived);
    on<MessageSent>(_onMessageSent);
    on<ConversationUpdated>(_onConversationUpdated);
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    _currentUserId = await SecureStorage.instance.getUserId();
  }

  Future<void> _onLoadConversations(
    LoadConversations event,
    Emitter<ChatListState> emit,
  ) async {
    emit(ChatListLoading());
    try {
      final conversations = await _chatDataSource.getConversations();
      emit(ChatListLoaded(conversations));
    } catch (e) {
      emit(ChatListError(e.toString()));
    }
  }

  Future<void> _onRefreshConversations(
    RefreshConversations event,
    Emitter<ChatListState> emit,
  ) async {
    try {
      final conversations = await _chatDataSource.getConversations();
      emit(ChatListLoaded(conversations));
    } catch (e) {
      emit(ChatListError(e.toString()));
    }
  }

  void _onNewMessageReceived(
    NewMessageReceived event,
    Emitter<ChatListState> emit,
  ) async {
    final currentState = state;
    if (currentState is ChatListLoaded) {
      final updatedConversations = List.of(currentState.conversations);
      final message = event.message;
      
      final existingIndex = updatedConversations.indexWhere(
        (c) => c.id == message.conversationId,
      );

      if (existingIndex != -1) {
        final conversation = updatedConversations[existingIndex];
        final isSentByMe = message.senderId == _currentUserId;
        final updated = conversation.copyWith(
          lastMessagePreview: message.content,
          lastMessageAt: message.createdAt,
          lastMessageSenderId: message.senderId,
          unreadCount: isSentByMe ? conversation.unreadCount : conversation.unreadCount + 1,
        );
        updatedConversations.removeAt(existingIndex);
        updatedConversations.insert(0, updated);
        emit(ChatListLoaded(updatedConversations));
      } else {
        try {
          final newConversation = await _chatDataSource.getConversationById(message.conversationId);
          final conversationsWithNew = [newConversation, ...updatedConversations];
          emit(ChatListLoaded(conversationsWithNew));
        } catch (e) {
          // Silently fail if unable to fetch conversation
        }
      }
    }
  }

  void _onMessageSent(
    MessageSent event,
    Emitter<ChatListState> emit,
  ) {
    final currentState = state;
    if (currentState is ChatListLoaded) {
      final updatedConversations = List.of(currentState.conversations);
      
      final existingIndex = updatedConversations.indexWhere(
        (c) => c.id == event.conversationId,
      );

      if (existingIndex != -1) {
        final conversation = updatedConversations[existingIndex];
        final updated = conversation.copyWith(
          lastMessagePreview: event.content,
          lastMessageAt: event.sentAt,
          lastMessageSenderId: _currentUserId,
        );
        updatedConversations.removeAt(existingIndex);
        updatedConversations.insert(0, updated);
        emit(ChatListLoaded(updatedConversations));
      }
    }
  }

  Future<void> _onConversationUpdated(
    ConversationUpdated event,
    Emitter<ChatListState> emit,
  ) async {
    add(RefreshConversations());
  }
}
