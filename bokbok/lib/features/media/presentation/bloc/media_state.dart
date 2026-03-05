import 'package:equatable/equatable.dart';

abstract class MediaState extends Equatable {
  const MediaState();

  @override
  List<Object?> get props => [];
}

class MediaIdle extends MediaState {}

class MediaPicking extends MediaState {}

class MediaUploading extends MediaState {
  final double progress;

  const MediaUploading({this.progress = 0.0});

  @override
  List<Object?> get props => [progress];
}

class MediaUploadSuccess extends MediaState {
  final String url;
  final String type;

  const MediaUploadSuccess({required this.url, required this.type});

  @override
  List<Object?> get props => [url, type];
}

class MediaUploadError extends MediaState {
  final String message;

  const MediaUploadError(this.message);

  @override
  List<Object?> get props => [message];
}
