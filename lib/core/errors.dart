import 'dart:convert';

/// Common HTTP Exception for API errors
class HttpException implements Exception {
  final String message;

  const HttpException(this.message);

  @override
  String toString() => message;
}

/// Utility class for parsing API error responses consistently
class ApiErrorParser {
  ApiErrorParser._();

  /// Parse error message from API response body
  /// Handles various error response formats:
  /// - {"message": "error text"}
  /// - {"message": ["error1", "error2"]}
  /// - {"error": "error text"}
  /// - {"errors": {"field": "error"}}
  static String parseErrorMessage(String responseBody, {String? fallback}) {
    if (responseBody.isEmpty) {
      return fallback ?? 'An error occurred';
    }

    try {
      final errorData = jsonDecode(responseBody);
      
      if (errorData is Map<String, dynamic>) {
        // Check for message field (most common)
        final message = errorData['message'];
        if (message != null) {
          if (message is List) {
            // Handle array of messages: ["error1", "error2"]
            final messages = message
                .where((e) => e != null)
                .map((e) => e.toString())
                .where((e) => e.isNotEmpty && e != 'null')
                .toList();
            if (messages.isNotEmpty) {
              return messages.join(', ');
            }
          } else if (message is String && message.isNotEmpty) {
            return message;
          }
        }
        
        // Check for error field
        final error = errorData['error'] as String?;
        if (error != null && error.isNotEmpty) {
          return error;
        }
        
        // Check for errors object (validation errors)
        final errors = errorData['errors'];
        if (errors is Map && errors.isNotEmpty) {
          final errorList = errors.entries
              .map((e) => '${e.key}: ${e.value}')
              .where((e) => e.isNotEmpty)
              .toList();
          if (errorList.isNotEmpty) {
            return 'Validation error: ${errorList.join(', ')}';
          }
        }
        
        // Check for detail field
        final detail = errorData['detail'] as String?;
        if (detail != null && detail.isNotEmpty) {
          return detail;
        }
        
        // Check for msg field
        final msg = errorData['msg'] as String?;
        if (msg != null && msg.isNotEmpty) {
          return msg;
        }
      } else if (errorData is String && errorData.isNotEmpty) {
        return errorData;
      }
    } catch (e) {
      // If JSON parsing fails, return truncated response body
      if (responseBody.length > 200) {
        return '${responseBody.substring(0, 200)}...';
      }
      return responseBody;
    }
    
    return fallback ?? 'An error occurred';
  }

  /// Create HttpException from HTTP response
  static HttpException fromResponse(dynamic response, {String? fallback}) {
    if (response is String) {
      return HttpException(parseErrorMessage(response, fallback: fallback));
    }
    
    // If it's already an HttpException, return it
    if (response is HttpException) {
      return response;
    }
    
    return HttpException(fallback ?? 'An error occurred');
  }

  /// Get user-friendly error message based on status code
  static String getDefaultMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request. Please check your input.';
      case 401:
        return 'Authentication required. Please login again.';
      case 403:
        return 'You do not have permission to perform this action.';
      case 404:
        return 'Resource not found.';
      case 409:
        return 'Conflict. This resource already exists.';
      case 422:
        return 'Validation failed. Please check your input.';
      case 500:
      case 502:
      case 503:
        return 'Server error. Please try again later.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
