import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../services/websocket/websocket_bloc.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/message_model.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../bloc/chat_list_bloc.dart';
import '../bloc/chat_list_event.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/typing_indicator.dart';
import '../widgets/date_separator.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChatScreen extends StatefulWidget {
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
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  late ChatBloc _chatBloc;
  bool _isLoading = true;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _chatBloc = ChatBloc();
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    _currentUserId = await SecureStorage.instance.getUserId();
    if (mounted) {
      _chatBloc.setConversationInfo(widget.conversationId, widget.otherUserId);
      _chatBloc.add(LoadMessages(
        conversationId: widget.conversationId,
        receiverId: widget.otherUserId,
      ));
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _chatBloc.close();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showDeleteDialog(MessageModel message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: AppColors.error),
              title: Text(
                'Delete Message',
                style: AppTextStyles.body1.copyWith(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _chatBloc.add(DeleteMessage(message.id));
              },
            ),
            ListTile(
              leading: const Icon(Icons.close, color: AppColors.textSecondary),
              title: Text(
                'Cancel',
                style: AppTextStyles.body1,
              ),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return BlocProvider.value(
      value: _chatBloc,
      child: BlocListener<WebSocketBloc, WebSocketBlocState>(
        listener: (context, state) {
          if (state is WebSocketMessageState) {
            _chatBloc.add(MessageReceived(state.message));
            _scrollToBottom();
          } else if (state is WebSocketTypingState) {
            _chatBloc.add(TypingReceived(state.event));
          } else if (state is WebSocketMessageStatusState) {
            _chatBloc.add(MessageStatusUpdated(state.event));
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(),
          body: Column(
            children: [
              Expanded(child: _buildMessageList()),
              ChatInputBar(
                onSendMessage: (text) {
                  final sentAt = DateTime.now();
                  _chatBloc.add(SendMessage(
                    receiverId: widget.otherUserId,
                    content: text,
                    type: 'TEXT',
                  ));
                  context.read<ChatListBloc>().add(MessageSent(
                    conversationId: widget.conversationId,
                    content: text,
                    sentAt: sentAt,
                  ));
                  _scrollToBottom();
                },
                onTyping: (isTyping) {
                  _chatBloc.add(SendTyping(widget.conversationId, isTyping));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      leadingWidth: 24,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => context.pop(),
      ),
      title: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            backgroundImage: widget.otherUserAvatar != null
                ? CachedNetworkImageProvider(widget.otherUserAvatar!)
                : null,
            child: widget.otherUserAvatar == null
                ? Text(
                    widget.otherUserName.isNotEmpty
                        ? widget.otherUserName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(color: Colors.white),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.otherUserName,
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                BlocBuilder<ChatBloc, ChatState>(
                  builder: (context, state) {
                    if (state is ChatLoaded && state.isTyping) {
                      return Text(
                        'typing...',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      );
                    }
                    return Text(
                      'Online',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.online,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.call, color: AppColors.textPrimary),
          onPressed: () {
            // TODO: Voice call
          },
        ),
        IconButton(
          icon: const Icon(Icons.videocam, color: AppColors.textPrimary),
          onPressed: () {
            // TODO: Video call
          },
        ),
      ],
    );
  }

  Widget _buildMessageList() {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state is ChatLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (state is ChatError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Error loading messages',
                  style: AppTextStyles.body1,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    _chatBloc.add(LoadMessages(
                      conversationId: widget.conversationId,
                      receiverId: widget.otherUserId,
                    ));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is ChatLoaded) {
          if (state.messages.isEmpty) {
            return Center(
              child: Text(
                'No messages yet.\nStart the conversation!',
                style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            );
          }

          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollNotification &&
                  notification.metrics.pixels ==
                      notification.metrics.minScrollExtent &&
                  state.hasMore) {
                // Load more when scrolled to top
                final currentPage = (state.messages.length / 30).floor();
                _chatBloc.add(LoadMoreMessages(
                  widget.conversationId,
                  currentPage + 1,
                ));
              }
              return false;
            },
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: state.messages.length + (state.isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (state.isTyping && index == state.messages.length) {
                  return const TypingIndicator();
                }

                final message = state.messages[index];
                final isMine = message.senderId == _currentUserId ||
                    message.senderId == 'me' ||
                    message.senderId == 'currentUser';

                // Check if we need a date separator
                final showDateSeparator = index == 0 ||
                    !_isSameDay(
                      state.messages[index - 1].createdAt,
                      message.createdAt,
                    );

                return Column(
                  children: [
                    if (showDateSeparator)
                      DateSeparator(date: message.createdAt),
                    MessageBubble(
                      message: message,
                      isMine: isMine,
                      onLongPress: () => _showDeleteDialog(message),
                    ),
                  ],
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
