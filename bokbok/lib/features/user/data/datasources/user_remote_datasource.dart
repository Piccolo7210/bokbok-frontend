import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/data/models/user_model.dart';

class UserRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;

  // ── Get My Profile ────────────────────────────────────────────

  Future<UserModel> getMyProfile() async {
    try {
      final response = await _dio.get(ApiEndpoints.me);
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Update Profile ────────────────────────────────────────────

  Future<UserModel> updateProfile({
    String? name,
    String? about,
    String? email,
  }) async {
    try {
      final response = await _dio.put(
        ApiEndpoints.me,
        data: {
          if (name != null)  'name':  name,
          if (about != null) 'about': about,
          if (email != null) 'email': email,
        },
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Upload Avatar ─────────────────────────────────────────────

  Future<UserModel> uploadAvatar(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _dio.put(
        ApiEndpoints.avatar,
        data: formData,
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Search Users ──────────────────────────────────────────────

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchUsers,
        queryParameters: {'query': query},
      );
      return (response.data as List)
          .map((e) => UserModel.fromJson(e))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Get User by ID ────────────────────────────────────────────

  Future<UserModel> getUserById(String userId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.userById(userId),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Find by Phone ─────────────────────────────────────────────

  Future<UserModel> getUserByPhone(String phone) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.userByPhone(phone),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  // ── Save FCM Token ────────────────────────────────────────────

  Future<void> saveFcmToken(String token) async {
    try {
      await _dio.put(
        ApiEndpoints.fcmToken,
        data: {'fcmToken': token},
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}