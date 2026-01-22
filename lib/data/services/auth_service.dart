import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:http/http.dart' as http;

/// Authentication service for handling user registration, login, and token management
class AuthService {
  // Secure storage instance for storing sensitive tokens
  static const _storage = FlutterSecureStorage();

  // API endpoint for authentication
  static const String _authEndpoint = 'api/auth';

  /// Register a new user with the API
  ///
  /// Takes user details and returns authentication tokens
  ///
  /// Throws [HttpException] on network or server errors
  static Future<Map<String, dynamic>> registerUser({
    required String email,
    required String username,
    required String firstName,
    required String password,
  }) async {
    AppLogger.d('[AUTH_SERVICE] Starting user registration...');
    AppLogger.d('[AUTH_SERVICE] Email: $email');
    AppLogger.d('[AUTH_SERVICE] Username: $username');
    AppLogger.d('[AUTH_SERVICE] First Name: $firstName');

    try {
      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-up');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
        'username': username,
        'firstName': firstName,
        'password': password,
      };

      // Don't log request body with password in production
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Make POST request
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        AppLogger.i('[AUTH_SERVICE] Registration successful!');
        if (kDebugMode) {
          AppLogger.d(
              '[AUTH_SERVICE] Session Token: ${responseData['tokens']?['sessionToken']?.substring(0, 20)}...',);
          AppLogger.d(
              '[AUTH_SERVICE] Refresh Token: ${responseData['tokens']?['refreshToken']?.substring(0, 20)}...',);
        }

        return responseData;
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: ApiErrorParser.getDefaultMessage(400),
        );
        AppLogger.e('[AUTH_SERVICE] 400 Bad Request: $errorMessage');
        throw HttpException(errorMessage);
      } else if (response.statusCode == 409) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback:
              'Username or email already exists. Please use a different one.',
        );
        AppLogger.e('[AUTH_SERVICE] 409 Conflict: $errorMessage');
        throw HttpException(errorMessage);
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Something went wrong on our end. Please try again later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Registration failed with status ${response.statusCode}. Please try again.',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);
      throw HttpException('Registration failed: $e');
    }
  }

  /// Save authentication tokens securely via SessionService
  ///
  /// Stores both session and refresh tokens in secure storage
  static Future<void> saveTokens({
    required String sessionToken,
    required String refreshToken,
  }) async {
    AppLogger.d('[AUTH_SERVICE] Saving tokens securely...');

    try {
      // Use SessionService for consistent storage
      await _storage.write(
        key: 'session_token',
        value: sessionToken,
      );
      await _storage.write(
        key: 'refresh_token',
        value: refreshToken,
      );
      await _storage.write(
        key: 'is_logged_in',
        value: 'true',
      );

      AppLogger.i('[AUTH_SERVICE] Tokens saved successfully!');
      if (kDebugMode) {
        AppLogger.d(
            '[AUTH_SERVICE] Session Token: ${sessionToken.substring(0, 20)}...',);
        AppLogger.d(
            '[AUTH_SERVICE] Refresh Token: ${refreshToken.substring(0, 20)}...',);
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Error saving tokens: $e', e, stackTrace);
      throw Exception('Failed to save authentication tokens: $e');
    }
  }

  /// Retrieve session token from secure storage
  static Future<String?> getSessionToken() async {
    try {
      final token = await _storage.read(key: 'session_token');
      if (token != null) {
        if (kDebugMode) {
          AppLogger.d(
              '[AUTH_SERVICE] Retrieved session token: ${token.substring(0, 20)}...',);
        }
      } else {
        AppLogger.w('[AUTH_SERVICE] No session token found');
      }
      return token;
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[AUTH_SERVICE] Error retrieving session token: $e', e, stackTrace,);
      return null;
    }
  }

  /// Retrieve refresh token from secure storage
  static Future<String?> getRefreshToken() async {
    try {
      final token = await _storage.read(key: 'refresh_token');
      if (token != null) {
        if (kDebugMode) {
          AppLogger.d(
              '[AUTH_SERVICE] Retrieved refresh token: ${token.substring(0, 20)}...',);
        }
      } else {
        AppLogger.w('[AUTH_SERVICE] No refresh token found');
      }
      return token;
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[AUTH_SERVICE] Error retrieving refresh token: $e', e, stackTrace,);
      return null;
    }
  }

  /// Clear all stored tokens
  static Future<void> clearTokens() async {
    AppLogger.d('[AUTH_SERVICE] Clearing all tokens...');

    try {
      await _storage.delete(key: 'session_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'is_logged_in');
      AppLogger.i('[AUTH_SERVICE] All tokens cleared successfully!');
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Error clearing tokens: $e', e, stackTrace);
      throw Exception('Failed to clear tokens: $e');
    }
  }

  /// Login user with email and password
  ///
  /// Takes user credentials and returns authentication tokens
  ///
  /// Throws [HttpException] on network or server errors
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    AppLogger.d('[AUTH_SERVICE] Starting user login...');
    AppLogger.d('[AUTH_SERVICE] Email: $email');

    try {
      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-in');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
        'password': password,
      };

      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Make POST request
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code (accept both 200 and 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        AppLogger.i('[AUTH_SERVICE] Login successful!');
        if (kDebugMode) {
          AppLogger.d(
              '[AUTH_SERVICE] Session Token: ${responseData['tokens']?['sessionToken']?.substring(0, 20)}...',);
          AppLogger.d(
              '[AUTH_SERVICE] Refresh Token: ${responseData['tokens']?['refreshToken']?.substring(0, 20)}...',);
        }

        return responseData;
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        AppLogger.e(
            '[AUTH_SERVICE] Invalid credentials - Status: ${response.statusCode}',);
        throw const HttpException(
          'Invalid credentials. Please try again.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Login failed with status ${response.statusCode}. Please try again.',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Login failed: $e');
    }
  }

  /// Logout user and clear tokens
  ///
  /// Sends logout request to server and clears local tokens
  ///
  /// Returns true on success, false on failure
  static Future<bool> logoutUser() async {
    AppLogger.d('[AUTH_SERVICE] Starting user logout...');

    try {
      // Get session token from secure storage
      final sessionToken = await getSessionToken();

      if (sessionToken == null) {
        AppLogger.w(
            '[AUTH_SERVICE] No session token found - user may already be logged out',);
        // Still try to clear any remaining tokens
        await clearTokens();
        return true;
      }

      if (kDebugMode) {
        AppLogger.d(
            '[AUTH_SERVICE] Session Token found: ${sessionToken.substring(0, 20)}...',);
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-out');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Make POST request with Authorization header
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $sessionToken',
        },
      ).timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final responseData = jsonDecode(response.body);
          if (responseData is Map<String, dynamic>) {
            AppLogger.i('[AUTH_SERVICE] Logout successful!');
            AppLogger.d(
                '[AUTH_SERVICE] Message: ${responseData['message'] ?? 'Logged out successfully'}',);
          } else {
            AppLogger.i(
                '[AUTH_SERVICE] Logout successful! (Response is not a map)',);
          }
        } on Exception catch (e, stackTrace) {
          // If response body is empty or not JSON, still treat as success
          AppLogger.w(
              '[AUTH_SERVICE] Logout successful! (Could not parse response: $e)',
              e,
              stackTrace,);
        }

        // Clear tokens from secure storage
        await clearTokens();
        AppLogger.d('[AUTH_SERVICE] Tokens cleared from secure storage');

        return true;
      } else if (response.statusCode == 401) {
        AppLogger.w('[AUTH_SERVICE] Unauthorized - Token may be expired');
        // Still clear tokens locally
        await clearTokens();
        return true;
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Logout failed with status ${response.statusCode}.',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Logout failed: $e');
    }
  }

  // Refresh lock to prevent multiple simultaneous refresh attempts
  static Future<bool>? _refreshInProgress;
  static bool _isRefreshing = false;

  /// Refresh authentication tokens
  ///
  /// Uses refresh token to get new session and refresh tokens
  /// Prevents race conditions by ensuring only one refresh happens at a time
  ///
  /// Returns true on success, false on failure
  static Future<bool> refreshTokens() async {
    // If refresh is already in progress, wait for it to complete
    if (_refreshInProgress != null) {
      AppLogger.d('[AUTH_SERVICE] Refresh already in progress, waiting...');
      return _refreshInProgress!;
    }

    // Create the refresh future
    _refreshInProgress = _performTokenRefresh();
    final result = await _refreshInProgress!;
    _refreshInProgress = null;
    return result;
  }

  /// Internal method that performs the actual token refresh
  static Future<bool> _performTokenRefresh() async {
    if (_isRefreshing) {
      AppLogger.w(
          '[AUTH_SERVICE] Refresh already in progress, skipping duplicate call',);
      return false;
    }

    _isRefreshing = true;
    AppLogger.d('[AUTH_SERVICE] Starting token refresh...');

    try {
      // Get refresh token from secure storage
      final refreshToken = await getRefreshToken();

      if (refreshToken == null) {
        AppLogger.w(
            '[AUTH_SERVICE] No refresh token found - user needs to login',);
        return false;
      }

      if (kDebugMode) {
        AppLogger.d(
            '[AUTH_SERVICE] Refresh Token found: ${refreshToken.substring(0, 20)}...',);
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/refresh');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Make POST request with Authorization header
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      ).timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        AppLogger.i('[AUTH_SERVICE] Token refresh successful!');

        // Extract new tokens
        final tokens = responseData['tokens'] as Map<String, dynamic>?;
        if (tokens == null) {
          throw Exception('Invalid response: missing tokens');
        }

        final newSessionToken = tokens['sessionToken'] as String?;
        final newRefreshToken = tokens['refreshToken'] as String?;

        if (newSessionToken == null || newRefreshToken == null) {
          throw Exception('Invalid response: missing session or refresh token');
        }

        if (kDebugMode) {
          AppLogger.d(
              '[AUTH_SERVICE] New Session Token: ${newSessionToken.substring(0, 20)}...',);
        }
        AppLogger.d(
            '[AUTH_SERVICE] New Refresh Token: ${newRefreshToken.substring(0, 20)}...',);

        // Save new tokens to secure storage (overwrite old ones)
        await saveTokens(
          sessionToken: newSessionToken,
          refreshToken: newRefreshToken,
        );

        AppLogger.d('[AUTH_SERVICE] New tokens saved successfully!');

        _isRefreshing = false;
        return true;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        AppLogger.w(
            '[AUTH_SERVICE] Refresh token expired or invalid - user needs to login',);
        // Clear all tokens
        await clearTokens();
        // Also clear SessionService state
        await SessionService.clearSession();
        _isRefreshing = false;
        return false;
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        // Don't clear tokens on server errors - might be temporary
        _isRefreshing = false;
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        _isRefreshing = false;
        throw HttpException(
          'Token refresh failed with status ${response.statusCode}.',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      // Don't clear tokens on network errors - might be temporary connectivity issue
      _isRefreshing = false;
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      _isRefreshing = false;
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      _isRefreshing = false;
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);
      _isRefreshing = false;

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Token refresh failed: $e');
    }
  }

  /// Check if session token exists
  ///
  /// Returns true if session token exists, false otherwise
  /// Note: This doesn't validate token expiry, just checks existence
  static Future<bool> isSessionValid() async {
    try {
      final sessionToken = await getSessionToken();

      if (sessionToken == null || sessionToken.isEmpty) {
        AppLogger.w('[AUTH_SERVICE] No session token found');
        return false;
      }

      AppLogger.i('[AUTH_SERVICE] Session token exists');
      return true;
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[AUTH_SERVICE] Error checking session validity: $e', e, stackTrace,);
      return false;
    }
  }

  /// Attempt to restore session or refresh tokens on app startup
  ///
  /// Returns true if session is valid or successfully refreshed
  /// Returns false if user needs to login
  static Future<bool> restoreSession() async {
    AppLogger.d('[AUTH_SERVICE] Attempting to restore session...');

    try {
      // First check if we have a session token
      final hasSession = await isSessionValid();

      if (hasSession) {
        AppLogger.i(
            '[AUTH_SERVICE] Session token found - user appears to be logged in',);
        return true;
      }

      // No session token, try to refresh
      AppLogger.w(
          '[AUTH_SERVICE] No session token, attempting token refresh...',);
      final refreshed = await refreshTokens();

      if (refreshed) {
        AppLogger.i('[AUTH_SERVICE] Session restored via token refresh!');
        return true;
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Token refresh failed - user needs to login',);
        return false;
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Error restoring session: $e', e, stackTrace);
      return false;
    }
  }

  /// Send password reset email
  ///
  /// Sends a password reset link to the user's email
  ///
  /// Returns true on success, throws exception on failure
  static Future<bool> forgotPassword(String email) async {
    AppLogger.d('[AUTH_SERVICE] Starting forgot password request...');
    AppLogger.d('[AUTH_SERVICE] Email: $email');

    try {
      final url =
          Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/forgot-password');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
      };

      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Make POST request
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final success = responseData['success'] == true;

        if (success) {
          AppLogger.i('[AUTH_SERVICE] Password reset email sent successfully!');
          return true;
        } else {
          AppLogger.e('[AUTH_SERVICE] API returned success: false');
          throw const HttpException(
            'Failed to send reset email. Please try again.',
          );
        }
      } else if (response.statusCode == 400 || response.statusCode == 404) {
        AppLogger.e(
            '[AUTH_SERVICE] Email not found - Status: ${response.statusCode}',);
        // Note: For security, we might still show "Email sent" to user
        // but the API might indicate the email wasn't found
        throw const HttpException(
          'Email not found. Please check and try again.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Try later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to send reset email. Status: ${response.statusCode}',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to send reset email: $e');
    }
  }

  /// Reset password with token from email
  ///
  /// Takes reset token and new password to reset user's password
  ///
  /// Returns true on success, throws exception on failure
  static Future<bool> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    AppLogger.d('[AUTH_SERVICE] Starting password reset...');
    if (kDebugMode) {
      AppLogger.d('[AUTH_SERVICE] Token: ${token.substring(0, 20)}...');
    }

    try {
      final url =
          Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/reset-password');
      AppLogger.d('[AUTH_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'token': token,
        'newPassword': newPassword,
      };

      if (kDebugMode) {
        AppLogger.d(
            '[AUTH_SERVICE] Request Body: {"token": "${token.substring(0, 20)}...", "newPassword": "***"}',);
      }

      // Make POST request
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[AUTH_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[AUTH_SERVICE] Response Body: ${response.body}');
      }

      // Handle response based on status code
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final success = responseData['success'] == true;

        if (success) {
          AppLogger.i('[AUTH_SERVICE] Password reset successful!');
          return true;
        } else {
          AppLogger.e('[AUTH_SERVICE] API returned success: false');
          throw const HttpException(
            'Password reset failed. Please try again.',
          );
        }
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        AppLogger.e(
            '[AUTH_SERVICE] Invalid or expired token - Status: ${response.statusCode}',);
        throw const HttpException(
          'Token invalid or expired. Please request a new reset link.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[AUTH_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Please try later.',
        );
      } else {
        AppLogger.e(
            '[AUTH_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Password reset failed. Status: ${response.statusCode}',
        );
      }
    } on io.SocketException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[AUTH_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Password reset failed: $e');
    }
  }

  /// Validate email format
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Validate password strength
  ///
  /// Returns error message if invalid, null if valid
  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (password.length > 128) {
      return 'Password is too long';
    }

    // Check for at least one uppercase letter
    if (!password.contains(RegExp('[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!password.contains(RegExp('[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one digit
    if (!password.contains(RegExp('[0-9]'))) {
      return 'Password must contain at least one number';
    }

    return null; // Password is valid
  }
}
