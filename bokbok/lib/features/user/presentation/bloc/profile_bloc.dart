import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../data/datasources/user_remote_datasource.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserRemoteDataSource _userDataSource = UserRemoteDataSource();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ProfileBloc() : super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<UpdateAvatar>(_onUpdateAvatar);
    on<Logout>(_onLogout);
  }

  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final user = await _userDataSource.getMyProfile();
      emit(ProfileLoaded(user));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
    UpdateProfile event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      emit(ProfileUpdating(currentState.user));
      try {
        final updatedUser = await _userDataSource.updateProfile(
          name: event.name,
          about: event.about,
          email: event.email,
        );
        emit(ProfileLoaded(updatedUser));
      } catch (e) {
        emit(ProfileError(e.toString(), user: currentState.user));
      }
    }
  }

  Future<void> _onUpdateAvatar(
    UpdateAvatar event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      emit(ProfileUpdating(currentState.user));
      try {
        final updatedUser = await _userDataSource.uploadAvatar(event.filePath);
        emit(ProfileLoaded(updatedUser));
      } catch (e) {
        emit(ProfileError(e.toString(), user: currentState.user));
      }
    }
  }

  Future<void> _onLogout(
    Logout event,
    Emitter<ProfileState> emit,
  ) async {
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'user_id');
    emit(ProfileLogout());
  }
}
