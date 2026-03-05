import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class VoiceNoteEvent extends Equatable {
  const VoiceNoteEvent();

  @override
  List<Object?> get props => [];
}

class StartRecording extends VoiceNoteEvent {}

class StopRecording extends VoiceNoteEvent {
  final String filePath;
  final int duration;

  const StopRecording({required this.filePath, required this.duration});

  @override
  List<Object?> get props => [filePath, duration];
}

class CancelRecording extends VoiceNoteEvent {}

class PlayVoiceNote extends VoiceNoteEvent {
  final String audioUrl;

  const PlayVoiceNote(this.audioUrl);

  @override
  List<Object?> get props => [audioUrl];
}

class StopVoiceNote extends VoiceNoteEvent {}

class VoiceNoteError extends VoiceNoteEvent {
  final String message;

  const VoiceNoteError(this.message);

  @override
  List<Object?> get props => [message];
}

// States
abstract class VoiceNoteState extends Equatable {
  const VoiceNoteState();

  @override
  List<Object?> get props => [];
}

class VoiceNoteIdle extends VoiceNoteState {}

class VoiceNoteRecording extends VoiceNoteState {
  final int duration;

  const VoiceNoteRecording({this.duration = 0});

  @override
  List<Object?> get props => [duration];
}

class VoiceNoteRecorded extends VoiceNoteState {
  final String filePath;
  final int duration;

  const VoiceNoteRecorded({required this.filePath, required this.duration});

  @override
  List<Object?> get props => [filePath, duration];
}

class VoiceNotePlaying extends VoiceNoteState {
  final String audioUrl;

  const VoiceNotePlaying(this.audioUrl);

  @override
  List<Object?> get props => [audioUrl];
}

class VoiceNoteErrorState extends VoiceNoteState {
  final String message;

  const VoiceNoteErrorState(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class VoiceNoteBloc extends Bloc<VoiceNoteEvent, VoiceNoteState> {
  VoiceNoteBloc() : super(VoiceNoteIdle()) {
    on<StartRecording>(_onStartRecording);
    on<StopRecording>(_onStopRecording);
    on<CancelRecording>(_onCancelRecording);
    on<PlayVoiceNote>(_onPlayVoiceNote);
    on<StopVoiceNote>(_onStopVoiceNote);
    on<VoiceNoteError>(_onVoiceNoteError);
  }

  void _onStartRecording(
    StartRecording event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(const VoiceNoteRecording());
  }

  void _onStopRecording(
    StopRecording event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(VoiceNoteRecorded(
      filePath: event.filePath,
      duration: event.duration,
    ));
  }

  void _onCancelRecording(
    CancelRecording event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(VoiceNoteIdle());
  }

  void _onPlayVoiceNote(
    PlayVoiceNote event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(VoiceNotePlaying(event.audioUrl));
  }

  void _onStopVoiceNote(
    StopVoiceNote event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(VoiceNoteIdle());
  }

  void _onVoiceNoteError(
    VoiceNoteError event,
    Emitter<VoiceNoteState> emit,
  ) {
    emit(VoiceNoteErrorState(event.message));
  }
}
