import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../data/datasources/media_remote_datasource.dart';
import '../../../chat/presentation/bloc/chat_bloc.dart';
import '../../../chat/presentation/bloc/chat_event.dart' as chat_event;
import 'media_event.dart';
import 'media_state.dart' as media_state;

class MediaBloc extends Bloc<MediaEvent, media_state.MediaState> {
  final MediaRemoteDataSource _mediaDataSource = MediaRemoteDataSource();
  final ImagePicker _imagePicker = ImagePicker();
  final ChatBloc _chatBloc;

  String? _currentReceiverId;
  String? _currentConversationId;

  MediaBloc({required ChatBloc chatBloc})
      : _chatBloc = chatBloc,
        super(media_state.MediaIdle()) {
    on<PickAndSendImage>(_onPickAndSendImage);
    on<PickAndSendVideo>(_onPickAndSendVideo);
    on<PickAndSendFile>(_onPickAndSendFile);
    on<UploadProgress>(_onUploadProgress);
    on<MediaReset>(_onMediaReset);
  }

  void setConversationInfo(String receiverId, String conversationId) {
    _currentReceiverId = receiverId;
    _currentConversationId = conversationId;
  }

  Future<void> _onPickAndSendImage(
    PickAndSendImage event,
    Emitter<media_state.MediaState> emit,
  ) async {
    emit(media_state.MediaPicking());
    
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile == null) {
        emit(media_state.MediaIdle());
        return;
      }

      emit(const media_state.MediaUploading(progress: 0.0));

      final result = await _mediaDataSource.uploadImage(pickedFile.path);

      emit(media_state.MediaUploadSuccess(url: result.url, type: 'IMAGE'));

      _chatBloc.add(chat_event.SendMessage(
        receiverId: event.receiverId,
        content: null,
        type: 'IMAGE',
      ));

      await Future.delayed(const Duration(milliseconds: 500));
      emit(media_state.MediaIdle());
    } catch (e) {
      emit(media_state.MediaUploadError(e.toString()));
      await Future.delayed(const Duration(seconds: 2));
      emit(media_state.MediaIdle());
    }
  }

  Future<void> _onPickAndSendVideo(
    PickAndSendVideo event,
    Emitter<media_state.MediaState> emit,
  ) async {
    emit(media_state.MediaPicking());
    
    try {
      final pickedFile = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (pickedFile == null) {
        emit(media_state.MediaIdle());
        return;
      }

      emit(const media_state.MediaUploading(progress: 0.0));

      final result = await _mediaDataSource.uploadVideo(pickedFile.path);

      emit(media_state.MediaUploadSuccess(url: result.url, type: 'VIDEO'));

      _chatBloc.add(chat_event.SendMessage(
        receiverId: event.receiverId,
        content: null,
        type: 'VIDEO',
      ));

      await Future.delayed(const Duration(milliseconds: 500));
      emit(media_state.MediaIdle());
    } catch (e) {
      emit(media_state.MediaUploadError(e.toString()));
      await Future.delayed(const Duration(seconds: 2));
      emit(media_state.MediaIdle());
    }
  }

  Future<void> _onPickAndSendFile(
    PickAndSendFile event,
    Emitter<media_state.MediaState> emit,
  ) async {
    emit(media_state.MediaPicking());
    
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
      );

      if (result == null || result.files.isEmpty) {
        emit(media_state.MediaIdle());
        return;
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        emit(media_state.MediaIdle());
        return;
      }

      emit(const media_state.MediaUploading(progress: 0.0));

      final uploadResult = await _mediaDataSource.uploadFile(filePath);

      emit(media_state.MediaUploadSuccess(url: uploadResult.url, type: 'FILE'));

      _chatBloc.add(chat_event.SendMessage(
        receiverId: event.receiverId,
        content: file.name,
        type: 'FILE',
      ));

      await Future.delayed(const Duration(milliseconds: 500));
      emit(media_state.MediaIdle());
    } catch (e) {
      emit(media_state.MediaUploadError(e.toString()));
      await Future.delayed(const Duration(seconds: 2));
      emit(media_state.MediaIdle());
    }
  }

  void _onUploadProgress(
    UploadProgress event,
    Emitter<media_state.MediaState> emit,
  ) {
    emit(media_state.MediaUploading(progress: event.progress));
  }

  void _onMediaReset(
    MediaReset event,
    Emitter<media_state.MediaState> emit,
  ) {
    emit(media_state.MediaIdle());
  }
}
