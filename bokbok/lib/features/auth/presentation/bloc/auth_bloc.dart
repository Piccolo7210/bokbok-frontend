import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../services/websocket/websocket_service.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/models/user_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRemoteDataSource _authDataSource =
      AuthRemoteDataSource();
  final SecureStorage _storage = SecureStorage.instance;
  final WebSocketService _wsService = WebSocketService.instance;

  AuthBloc() : super(const AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isLoggedIn = await _storage.isLoggedIn();
      if (!isLoggedIn) {
        emit(const AuthUnauthenticated());
        return;
      }
      final userId     = await _storage.getUserId();
      final userName   = await _storage.getUserName();
      final userPhone  = await _storage.getUserPhone();
      final userAvatar = await _storage.getUserAvatar();

      if (userId == null || userName == null) {
        emit(const AuthUnauthenticated());
        return;
      }

      // Connect WebSocket if already logged in
      _wsService.connect();

      emit(AuthAuthenticated(
        user: UserModel(
          id:        userId,
          name:      userName,
          phone:     userPhone ?? '',
          avatarUrl: userAvatar,
          status:    'ONLINE',
        ),
      ));
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final response = await _authDataSource.login(
        phone:    event.phone,
        password: event.password,
      );
      await _storage.saveTokens(
        accessToken:  response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _storage.saveUserInfo(
        userId:    response.user.id,
        name:      response.user.name,
        phone:     response.user.phone,
        avatarUrl: response.user.avatarUrl,
      );

      // Connect WebSocket after login
      _wsService.connect();

      emit(AuthAuthenticated(user: response.user));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final response = await _authDataSource.register(
        name:     event.name,
        phone:    event.phone,
        password: event.password,
      );
      await _storage.saveTokens(
        accessToken:  response.accessToken,
        refreshToken: response.refreshToken,
      );
      await _storage.saveUserInfo(
        userId:    response.user.id,
        name:      response.user.name,
        phone:     response.user.phone,
        avatarUrl: response.user.avatarUrl,
      );

      // Connect WebSocket after register
      _wsService.connect();

      emit(AuthAuthenticated(user: response.user));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _authDataSource.logout();
    } catch (_) {
      // Ignore
    } finally {
      // Disconnect WebSocket on logout
      _wsService.disconnect();
      await _storage.clearAll();
      emit(const AuthUnauthenticated());
    }
  }
}