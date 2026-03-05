class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/api/auth/register';
  static const String login    = '/api/auth/login';
  static const String refresh  = '/api/auth/refresh';
  static const String logout   = '/api/auth/logout';

  // Users
  static const String me          = '/api/users/me';
  static const String avatar      = '/api/users/me/avatar';
  static const String fcmToken    = '/api/users/me/fcm-token';
  static const String searchUsers = '/api/users/search';
  static String userById(String id)     => '/api/users/$id';
  static String userByPhone(String ph)  => '/api/users/phone/$ph';

  // Chat
  static const String sendMessage   = '/api/chat/send';
  static const String conversations = '/api/chat/conversations';
  static String conversation(String id) =>
      '/api/chat/conversations/$id';
  static String messages(String id) =>
      '/api/chat/conversations/$id/messages';
  static String deleteMessage(String id) =>
      '/api/chat/messages/$id';

  // Media
  static const String uploadImage = '/api/media/upload/image';
  static const String uploadVideo = '/api/media/upload/video';
  static const String uploadAudio = '/api/media/upload/audio';
  static const String uploadFile  = '/api/media/upload/file';

  // Calls
  static const String callHistory = '/api/calls/history';
  static const String iceConfig   = '/api/calls/ice-config';
}   