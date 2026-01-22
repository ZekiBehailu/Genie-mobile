import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:genie_mobile/core/constants.dart';

/// Production-grade Dio client with automatic token refresh and retry logic
class DioClient {
  factory DioClient() => _instance;

  DioClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 30), // Longer for file uploads
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_AuthInterceptor());

    // Add logger in debug mode only
    if (kDebugMode) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseBody: true,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 90,
          // Redact sensitive data
          filter: (options, args) {
            // Redact Authorization header in logs
            if (options.headers.containsKey('Authorization')) {
              options.headers['Authorization'] = 'Bearer [REDACTED]';
            }
            return true;
          },
        ),
      );
    }
  }
  static final DioClient _instance = DioClient._internal();
  late final Dio _dio;

  Dio get dio => _dio;
}

/// Interceptor that automatically adds auth token and handles token refresh
class _AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Get session token from secure storage
    final token = await AuthService.getSessionToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
      // No logging for routine token addition - only log errors
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Handle 401 Unauthorized - attempt token refresh
    if (err.response?.statusCode == 401) {
      AppLogger.w('[DIO] 401 Unauthorized - Attempting token refresh...');

      try {
        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Get new token
          final newToken = await AuthService.getSessionToken();

          if (newToken != null) {
            // Update the request with new token
            err.requestOptions.headers['Authorization'] = 'Bearer $newToken';

            // Retry the original request
            try {
              final response =
                  await DioClient().dio.fetch<dynamic>(err.requestOptions);
              return handler.resolve(response);
            } on Exception catch (e, stackTrace) {
              AppLogger.e(
                  '[DIO] Retry failed after token refresh: $e', e, stackTrace);
              return handler.next(err);
            }
          }
        }

        AppLogger.w('[DIO] Token refresh failed - user needs to login');

        // Token refresh failed - let the error propagate
        return handler.next(err);
      } on Exception catch (e, stackTrace) {
        AppLogger.e('[DIO] Error during token refresh: $e', e, stackTrace);
        return handler.next(err);
      }
    }

    // For other errors, just pass them through
    handler.next(err);
  }
}

/// Helper methods for common HTTP operations
extension DioClientExtensions on DioClient {
  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.patch<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Multipart upload
  Future<Response<T>> upload<T>(
    String path, {
    required FormData formData,
    ProgressCallback? onSendProgress,
    Options? options,
  }) async {
    return _dio.post<T>(
      path,
      data: formData,
      onSendProgress: onSendProgress,
      options: options,
    );
  }
}
