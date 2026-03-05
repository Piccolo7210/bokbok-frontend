import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/app_constants.dart';
import '../constants/api_endpoints.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage.dart';

class DioClient {
  DioClient._();
  static final DioClient instance = DioClient._();

  late final Dio _dio;
  bool _initialized = false;

  Dio get dio {
    if (!_initialized) _init();
    return _dio;
  }

  void _init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Logging interceptor (debug only)
    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    );

    // Auth interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _onRequest,
        onResponse: _onResponse,
        onError: _onError,
      ),
    );

    _initialized = true;
  }

  // ── Add JWT token to every request ───────────────────────────

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for auth endpoints
    final isAuthEndpoint =
        options.path == ApiEndpoints.login ||
        options.path == ApiEndpoints.register ||
        options.path == ApiEndpoints.refresh;

    if (!isAuthEndpoint) {
      final token = await SecureStorage.instance.getAccessToken();
      if (token != null) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  void _onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    handler.next(response);
  }

  // ── Auto refresh token on 401 ─────────────────────────────────

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    if (error.response?.statusCode == 401) {
      // Try to refresh token
      try {
        final refreshToken =
            await SecureStorage.instance.getRefreshToken();

        if (refreshToken == null) {
          await SecureStorage.instance.clearAll();
          return handler.next(error);
        }

        // Call refresh endpoint
        final refreshDio = Dio(
          BaseOptions(baseUrl: AppConstants.baseUrl),
        );

        final response = await refreshDio.post(
          ApiEndpoints.refresh,
          data: {'refreshToken': refreshToken},
        );

        final newAccessToken =
            response.data['accessToken'] as String;
        final newRefreshToken =
            response.data['refreshToken'] as String;

        // Save new tokens
        await SecureStorage.instance.saveTokens(
          accessToken: newAccessToken,
          refreshToken: newRefreshToken,
        );

        // Retry original request with new token
        error.requestOptions.headers['Authorization'] =
            'Bearer $newAccessToken';

        final retryResponse = await _dio.fetch(
          error.requestOptions,
        );
        return handler.resolve(retryResponse);
      } catch (_) {
        // Refresh failed — clear session
        await SecureStorage.instance.clearAll();
        return handler.next(error);
      }
    }

    handler.next(error);
  }
}

// ── Global error handler ──────────────────────────────────────

AppException handleDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const NetworkException(
        message: 'Connection timed out. Please try again.',
      );

    case DioExceptionType.connectionError:
      return const NetworkException(
        message: 'No internet connection.',
      );

    case DioExceptionType.badResponse:
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;

      String message = 'Something went wrong.';

      if (data != null) {
        if (data is Map<String, dynamic>) {
          message = data['message'] ??
              data['error'] ??
              message;
        }
      }

      switch (statusCode) {
        case 400:
          return ValidationException(
            message: message,
            statusCode: statusCode,
          );
        case 401:
          return UnauthorizedException(message: message);
        case 404:
          return NotFoundException(message: message);
        case 500:
        case 502:
        case 503:
          return ServerException(
            message: 'Server error. Please try again later.',
            statusCode: statusCode,
          );
        default:
          return AppException(
            message: message,
            statusCode: statusCode,
          );
      }

    default:
      return const AppException(
        message: 'Something went wrong. Please try again.',
      );
  }
}