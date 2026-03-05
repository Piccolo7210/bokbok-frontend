import 'package:equatable/equatable.dart';

abstract class MediaEvent extends Equatable {
  const MediaEvent();

  @override
  List<Object?> get props => [];
}

class PickAndSendImage extends MediaEvent {
  final String receiverId;
  final String conversationId;

  const PickAndSendImage({
    required this.receiverId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [receiverId, conversationId];
}

class PickAndSendVideo extends MediaEvent {
  final String receiverId;
  final String conversationId;

  const PickAndSendVideo({
    required this.receiverId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [receiverId, conversationId];
}

class PickAndSendFile extends MediaEvent {
  final String receiverId;
  final String conversationId;

  const PickAndSendFile({
    required this.receiverId,
    required this.conversationId,
  });

  @override
  List<Object?> get props => [receiverId, conversationId];
}

class UploadProgress extends MediaEvent {
  final double progress;

  const UploadProgress(this.progress);

  @override
  List<Object?> get props => [progress];
}

class MediaUploadSuccess extends MediaEvent {
  final String url;
  final String type;

  const MediaUploadSuccess({required this.url, required this.type});

  @override
  List<Object?> get props => [url, type];
}

class MediaUploadError extends MediaEvent {
  final String message;

  const MediaUploadError(this.message);

  @override
  List<Object?> get props => [message];
}

class MediaReset extends MediaEvent {}
