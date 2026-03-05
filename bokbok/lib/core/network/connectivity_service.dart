import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';

class MediaUploadResult {
  final String url;
  final String? thumbnailUrl;
  final String mediaType;
  final int? duration;

  const MediaUploadResult({
    required this.url,
    this.thumbnailUrl,
    required this.mediaType,
    this.duration,
  });

  factory MediaUploadResult.fromJson(Map<String, dynamic> json) {
    return MediaUploadResult(
      url:          json['url'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String?,
      mediaType:    json['mediaType'] as String,
      duration:     json['duration'] as int?,
    );
  }
}

class MediaRemoteDataSource {
  final Dio _dio = DioClient.instance.dio;

  Future<MediaUploadResult> uploadImage(String filePath) async {
    return _upload(ApiEndpoints.uploadImage, filePath);
  }

  Future<MediaUploadResult> uploadVideo(String filePath) async {
    return _upload(ApiEndpoints.uploadVideo, filePath);
  }

  Future<MediaUploadResult> uploadAudio(String filePath) async {
    return _upload(ApiEndpoints.uploadAudio, filePath);
  }

  Future<MediaUploadResult> uploadFile(String filePath) async {
    return _upload(ApiEndpoints.uploadFile, filePath);
  }

  Future<MediaUploadResult> _upload(
    String endpoint,
    String filePath,
  ) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      return MediaUploadResult.fromJson(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}