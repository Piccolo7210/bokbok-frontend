class MessageModel {
  final String id;
  final String conversationId;
  final String senderId;
  final String type;
  final String? content;
  final String? mediaUrl;
  final int? mediaDuration;
  final String status;
  final bool isDeleted;
  final DateTime createdAt;
  final DateTime? deliveredAt;
  final DateTime? readAt;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.type,
    this.content,
    this.mediaUrl,
    this.mediaDuration,
    required this.status,
    required this.isDeleted,
    required this.createdAt,
    this.deliveredAt,
    this.readAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id:             json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId:       json['senderId'] as String,
      type:           json['type'] as String,
      content:        json['content'] as String?,
      mediaUrl:       json['mediaUrl'] as String?,
      mediaDuration:  json['mediaDuration'] as int?,
      status:         json['status'] as String? ?? 'SENT',
      isDeleted:      json['isDeleted'] as bool? ?? false,
      createdAt:      json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      deliveredAt:    json['deliveredAt'] != null
          ? DateTime.tryParse(json['deliveredAt'])
          : null,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id':             id,
        'conversationId': conversationId,
        'senderId':       senderId,
        'type':           type,
        'content':        content,
        'mediaUrl':       mediaUrl,
        'mediaDuration':  mediaDuration,
        'status':         status,
        'isDeleted':      isDeleted,
        'createdAt':      createdAt.toIso8601String(),
      };

  bool get isMine => false; // Will be set dynamically

  MessageModel copyWith({
    String? status,
    bool? isDeleted,
    DateTime? deliveredAt,
    DateTime? readAt,
  }) {
    return MessageModel(
      id:             id,
      conversationId: conversationId,
      senderId:       senderId,
      type:           type,
      content:        content,
      mediaUrl:       mediaUrl,
      mediaDuration:  mediaDuration,
      status:         status    ?? this.status,
      isDeleted:      isDeleted ?? this.isDeleted,
      createdAt:      createdAt,
      deliveredAt:    deliveredAt ?? this.deliveredAt,
      readAt:         readAt      ?? this.readAt,
    );
  }
}