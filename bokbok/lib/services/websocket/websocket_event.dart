enum WebSocketStatus {
  connecting,
  connected,
  disconnected,
  error,
}

class IncomingMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String type;
  final String? content;
  final String? mediaUrl;
  final int? mediaDuration;
  final String status;
  final DateTime createdAt;

  const IncomingMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.type,
    this.content,
    this.mediaUrl,
    this.mediaDuration,
    required this.status,
    required this.createdAt,
  });

  factory IncomingMessage.fromJson(Map<String, dynamic> json) {
    return IncomingMessage(
      id:             json['id'] as String,
      conversationId: json['conversationId'] as String,
      senderId:       json['senderId'] as String,
      type:           json['type'] as String,
      content:        json['content'] as String?,
      mediaUrl:       json['mediaUrl'] as String?,
      mediaDuration:  json['mediaDuration'] as int?,
      status:         json['status'] as String? ?? 'SENT',
      createdAt:      DateTime.parse(json['createdAt']),
    );
  }
}

class TypingEvent {
  final String senderId;
  final String conversationId;
  final bool isTyping;

  const TypingEvent({
    required this.senderId,
    required this.conversationId,
    required this.isTyping,
  });

  factory TypingEvent.fromJson(Map<String, dynamic> json) {
    return TypingEvent(
      senderId:       json['senderId'] as String,
      conversationId: json['conversationId'] as String,
      isTyping:       json['typing'] as bool? ?? false,
    );
  }
}

class MessageStatusEvent {
  final String messageId;
  final String conversationId;
  final String status;

  const MessageStatusEvent({
    required this.messageId,
    required this.conversationId,
    required this.status,
  });

  factory MessageStatusEvent.fromJson(Map<String, dynamic> json) {
    return MessageStatusEvent(
      messageId:      json['messageId'] as String,
      conversationId: json['conversationId'] as String,
      status:         json['status'] as String,
    );
  }
}

class CallSignalEvent {
  final String type;
  final String senderId;
  final Map<String, dynamic> data;

  const CallSignalEvent({
    required this.type,
    required this.senderId,
    required this.data,
  });

  factory CallSignalEvent.fromJson(Map<String, dynamic> json) {
    return CallSignalEvent(
      type:     json['type'] as String,
      senderId: json['senderId'] as String,
      data:     json,
    );
  }
}