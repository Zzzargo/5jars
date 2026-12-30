import 'package:dio/dio.dart';
import 'package:five_jars_ultra/core/api/api_exception.dart';
import 'package:five_jars_ultra/core/api/auth_interceptor.dart';
import 'package:five_jars_ultra/core/config/env_config.dart';
import 'package:five_jars_ultra/core/config/storage.dart';
import 'package:logging/logging.dart';

class ApiHttpClient {
  final Dio _dio;

  static final Logger _logger = Logger('API Client');

  // This weird syntax is constructor with an initializer list. It allows to
  // initialize final fields before the constructor body runs
  ApiHttpClient(EnvConfig envConfig, SecureStorage secureStorage)
    : _dio = Dio(
        BaseOptions(
          baseUrl: envConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
          contentType: 'application/json',
        ),
      ) {
    _dio.interceptors.addAll([
      AuthInterceptor(secureStorage),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => _logger.finest(obj),
      ),
    ]);
  }

  /// Generic dio GET request wrapper
  Future<Response> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return await _dio.get(path, queryParameters: query);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic dio POST request wrapper
  Future<Response> post(String path, dynamic data) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic dio PUT request wrapper
  Future<Response> put(String path, dynamic data) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic dio DELETE request wrapper
  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic dio exception transformer
  ApiException _handleError(DioException e) {
    final statusCode = e.response?.statusCode;
    // Extract the "detail" field from Spring's ProblemDetail response
    final message =
        e.response?.data?['detail'] ?? 'An unexpected error occurred';

    _logger.severe('API Error: ${e.type}[$statusCode] - $message');

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Server unreachable. Check your internet connection',
        statusCode: statusCode,
      );
    }

    ApiException apiException = ApiException(
      message: message,
      statusCode: statusCode,
    );
    return apiException;
  }
}
