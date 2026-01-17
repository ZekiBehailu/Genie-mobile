import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../../core/constants.dart';

/// Base API service class
class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;
  static const Duration _timeout = AppConstants.apiTimeout;

  /// Make GET request
  static Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParameters);
      final response = await http
          .get(uri, headers: _buildHeaders(headers))
          .timeout(_timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make POST request
  static Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint');
      final response = await http
          .post(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make PUT request
  static Future<Map<String, dynamic>> put(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? body,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint');
      final response = await http
          .put(
            uri,
            headers: _buildHeaders(headers),
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(_timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Make DELETE request
  static Future<Map<String, dynamic>> delete(
    String endpoint, {
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/$endpoint');
      final response = await http
          .delete(uri, headers: _buildHeaders(headers))
          .timeout(_timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Build URI with query parameters
  static Uri _buildUri(String endpoint, Map<String, dynamic>? queryParameters) {
    final uri = Uri.parse('$_baseUrl/$endpoint');
    if (queryParameters != null && queryParameters.isNotEmpty) {
      return uri.replace(
        queryParameters: queryParameters.map(
          (key, value) => MapEntry(key, value.toString()),
        ),
      );
    }
    return uri;
  }

  /// Build headers for requests
  static Map<String, String> _buildHeaders(
      Map<String, String>? additionalHeaders) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  /// Handle HTTP response
  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return <String, dynamic>{};
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw _createHttpException(response);
    }
  }

  /// Create HTTP exception from response
  static Exception _createHttpException(http.Response response) {
    final statusCode = response.statusCode;
    String message;

    switch (statusCode) {
      case 400:
        message = ErrorMessages.validationError;
        break;
      case 401:
        message = ErrorMessages.unauthorizedError;
        break;
      case 403:
        message = ErrorMessages.forbiddenError;
        break;
      case 404:
        message = ErrorMessages.notFoundError;
        break;
      case 500:
      case 502:
      case 503:
        message = ErrorMessages.serverError;
        break;
      default:
        message = ErrorMessages.unknownError;
    }

    return HttpException('HTTP $statusCode: $message');
  }

  /// Handle general errors
  static Exception _handleError(dynamic error) {
    if (error is SocketException) {
      return HttpException(ErrorMessages.networkError);
    } else if (error is HttpException) {
      return error;
    } else {
      return HttpException(ErrorMessages.unknownError);
    }
  }
}

/// HTTP Exception class
class HttpException implements Exception {
  final String message;

  const HttpException(this.message);

  @override
  String toString() => message;
}
