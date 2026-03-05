import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';

class ChatRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;

  // ── Get All Conversations ─────────────────────────────────────

  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _dio.get(
        ApiEndpoints.conversations,
      );
      return (response.data as List)
          .map((e) => ConversationModel.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Get Messages (paginated) ──────────────────────────────────

  Future<List<MessageModel>> getMessages({
    required String conversationId,
    int page = 0,
    int size = 30,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.messages(conversationId),
        queryParameters: {'page': page, 'size': size},
      );

      // Backend may return a paginated {content:[...]} or a plain List
      final data = response.data;
      final List content;
      if (data is Map && data['content'] is List) {
        content = data['content'] as List;
      } else if (data is List) {
        content = data;
      } else {
        content = [];
      }
      return content
          .whereType<Map<String, dynamic>>()
          .map((e) => MessageModel.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Send Message (REST fallback) ──────────────────────────────

  Future<MessageModel> sendMessage({
    required String receiverId,
    required String type,
    String? content,
    String? mediaUrl,
    int? mediaDuration,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.sendMessage,
        data: {
          'receiverId':    receiverId,
          'type':          type,
          if (content != null)       'content':       content,
          if (mediaUrl != null)      'mediaUrl':      mediaUrl,
          if (mediaDuration != null) 'mediaDuration': mediaDuration,
        },
      );
      return MessageModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Delete Message ────────────────────────────────────────────

  Future<void> deleteMessage(String messageId) async {
    try {
      await _dio.delete(
        ApiEndpoints.deleteMessage(messageId),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Start Conversation ─────────────────────────────────────────
  // Sends the first message to a user.
  // Backend automatically creates the conversation.
  // Returns the message which contains the conversationId.

  Future<MessageModel> startConversation({
    required String receiverId,
    String content = '👋',
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.sendMessage,
        data: {
          'receiverId': receiverId,
          'type':       'TEXT',
          'content':    content,
        },
      );
      return MessageModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<ConversationModel> getConversationById(String conversationId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.conversation(conversationId),
      );
      return ConversationModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}