import '../../../auth/data/models/user_model.dart';
import 'message_model.dart';

class ConversationModel {
  final String id;
  final UserModel otherUser;
  final String? lastMessagePreview;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final String? lastMessageSenderId;

  const ConversationModel({
    required this.id,
    required this.otherUser,
    this.lastMessagePreview,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.lastMessageSenderId,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    // Backend may return a nested otherUser object OR flat otherUser* fields
    UserModel otherUser;
    if (json['otherUser'] is Map) {
      otherUser = UserModel.fromJson(
        json['otherUser'] as Map<String, dynamic>,
      );
    } else {
      otherUser = UserModel(
        id:        json['otherUserId']       as String?  ?? '',
        name:      json['otherUserName']     as String?  ?? 'Unknown',
        phone:     json['otherUserPhone']    as String?  ?? '',
        avatarUrl: json['otherUserAvatarUrl'] as String?,
        status:    json['otherUserStatus']   as String?  ?? 'OFFLINE',
      );
    }

    return ConversationModel(
      id:                   json['id'] as String,
      otherUser:            otherUser,
      lastMessagePreview:   json['lastMessagePreview'] as String?,
      lastMessageAt:        json['lastMessageAt'] != null
          ? DateTime.tryParse(json['lastMessageAt'] as String)
          : null,
      unreadCount:          json['unreadCount'] as int? ?? 0,
      lastMessageSenderId:  json['lastMessageSenderId'] as String?,
    );
  }

  ConversationModel copyWith({
    String? id,
    UserModel? otherUser,
    String? lastMessagePreview,
    DateTime? lastMessageAt,
    int? unreadCount,
    String? lastMessageSenderId,
  }) {
    return ConversationModel(
      id:                   id                   ?? this.id,
      otherUser:            otherUser            ?? this.otherUser,
      lastMessagePreview:   lastMessagePreview   ?? this.lastMessagePreview,
      lastMessageAt:        lastMessageAt        ?? this.lastMessageAt,
      unreadCount:          unreadCount          ?? this.unreadCount,
      lastMessageSenderId:  lastMessageSenderId  ?? this.lastMessageSenderId,
    );
  }
}