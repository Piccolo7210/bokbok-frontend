class AppConstants {
  AppConstants._();

  // API
  static const String baseUrl = 'https://bokbok-backend.onrender.com';
  static const String wsUrl   = 'https://bokbok-backend.onrender.com/ws';

  // Secure Storage Keys
  static const String accessTokenKey  = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey       = 'user_id';
  static const String userNameKey     = 'user_name';
  static const String userPhoneKey    = 'user_phone';
  static const String userAvatarKey   = 'user_avatar';

  // Timeouts (ms)
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;

  // Pagination
  static const int messagePageSize = 30;

  // Media size limits (MB)
  static const int maxImageSizeMB = 10;
  static const int maxVideoSizeMB = 100;
  static const int maxAudioSizeMB = 20;
  static const int maxFileSizeMB  = 50;
}