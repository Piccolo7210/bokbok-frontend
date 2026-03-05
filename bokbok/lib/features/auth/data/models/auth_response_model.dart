import 'user_model.dart';

class AuthResponseModel {
  final String accessToken;
  final String refreshToken;
  final UserModel user;

  const AuthResponseModel({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    // Handle both flat response (from backend) and nested user object
    final UserModel user;

    if (json.containsKey('user') && json['user'] != null) {
      // Nested: { accessToken, refreshToken, user: { id, name, ... } }
      user = UserModel.fromJson(json['user'] as Map<String, dynamic>);
    } else {
      // Flat: { accessToken, refreshToken, userId, name, phone, avatarUrl }
      user = UserModel(
        id:        json['userId']   as String,
        name:      json['name']     as String,
        phone:     json['phone']    as String,
        avatarUrl: json['avatarUrl'] as String?,
        status:    'ONLINE',
      );
    }

    return AuthResponseModel(
      accessToken:  json['accessToken']  as String,
      refreshToken: json['refreshToken'] as String,
      user:         user,
    );
  }
}