import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class SecureStorage {
  SecureStorage._();
  static final SecureStorage instance = SecureStorage._();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // ── Tokens ────────────────────────────────────────────────────

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await Future.wait([
      _storage.write(
          key: AppConstants.accessTokenKey, value: accessToken),
      _storage.write(
          key: AppConstants.refreshTokenKey, value: refreshToken),
    ]);
  }

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.accessTokenKey);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.refreshTokenKey);

  // ── User Info ─────────────────────────────────────────────────

  Future<void> saveUserInfo({
    required String userId,
    required String name,
    required String phone,
    String? avatarUrl,
  }) async {
    await Future.wait([
      _storage.write(key: AppConstants.userIdKey,    value: userId),
      _storage.write(key: AppConstants.userNameKey,  value: name),
      _storage.write(key: AppConstants.userPhoneKey, value: phone),
      if (avatarUrl != null)
        _storage.write(
            key: AppConstants.userAvatarKey, value: avatarUrl),
    ]);
  }

  Future<String?> getUserId()     =>
      _storage.read(key: AppConstants.userIdKey);
  Future<String?> getUserName()   =>
      _storage.read(key: AppConstants.userNameKey);
  Future<String?> getUserPhone()  =>
      _storage.read(key: AppConstants.userPhoneKey);
  Future<String?> getUserAvatar() =>
      _storage.read(key: AppConstants.userAvatarKey);

  // ── Session ───────────────────────────────────────────────────

  Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // ── Clear ─────────────────────────────────────────────────────

  Future<void> clearAll() => _storage.deleteAll();
}