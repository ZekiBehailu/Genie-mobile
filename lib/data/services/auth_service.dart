import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants.dart';
import '../../core/errors.dart';
import '../../core/session_service.dart';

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
    print('🚀 [AUTH_SERVICE] Starting user registration...');
    print('📧 Email: $email');
    print('👤 Username: $username');
    print('👋 First Name: $firstName');

    try {
      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-up');
      print('🌐 Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
        'username': username,
        'firstName': firstName,
        'password': password,
      };

      print('📦 Request Body: ${jsonEncode(requestBody)}');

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

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ Registration successful!');
        print(
            '🎫 Session Token: ${responseData['tokens']?['sessionToken']?.substring(0, 20)}...');
        print(
            '🔄 Refresh Token: ${responseData['tokens']?['refreshToken']?.substring(0, 20)}...');

        return responseData;
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: ApiErrorParser.getDefaultMessage(400),
        );
        if (kDebugMode) {
          print('❌ [AUTH_SERVICE] 400 Bad Request: $errorMessage');
        }
        throw HttpException(errorMessage);
      } else if (response.statusCode == 409) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: 'Username or email already exists. Please use a different one.',
        );
        if (kDebugMode) {
          print('❌ [AUTH_SERVICE] 409 Conflict: $errorMessage');
        }
        throw HttpException(errorMessage);
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        throw const HttpException(
          'Something went wrong on our end. Please try again later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        throw HttpException(
          'Registration failed with status ${response.statusCode}. Please try again.',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');
      throw HttpException('Registration failed: ${e.toString()}');
    }
  }

  /// Save authentication tokens securely via SessionService
  ///
  /// Stores both session and refresh tokens in secure storage
  static Future<void> saveTokens({
    required String sessionToken,
    required String refreshToken,
  }) async {
    print('💾 [AUTH_SERVICE] Saving tokens securely...');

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

      print('✅ Tokens saved successfully!');
      print('🎫 Session Token: ${sessionToken.substring(0, 20)}...');
      print('🔄 Refresh Token: ${refreshToken.substring(0, 20)}...');
    } catch (e) {
      print('❌ Error saving tokens: $e');
      throw Exception('Failed to save authentication tokens: ${e.toString()}');
    }
  }

  /// Retrieve session token from secure storage
  static Future<String?> getSessionToken() async {
    try {
      final token = await _storage.read(key: 'session_token');
      if (token != null) {
        print('🎫 Retrieved session token: ${token.substring(0, 20)}...');
      } else {
        print('⚠️ No session token found');
      }
      return token;
    } catch (e) {
      print('❌ Error retrieving session token: $e');
      return null;
    }
  }

  /// Retrieve refresh token from secure storage
  static Future<String?> getRefreshToken() async {
    try {
      final token = await _storage.read(key: 'refresh_token');
      if (token != null) {
        print('🔄 Retrieved refresh token: ${token.substring(0, 20)}...');
      } else {
        print('⚠️ No refresh token found');
      }
      return token;
    } catch (e) {
      print('❌ Error retrieving refresh token: $e');
      return null;
    }
  }

  /// Clear all stored tokens
  static Future<void> clearTokens() async {
    print('🗑️ [AUTH_SERVICE] Clearing all tokens...');

    try {
      await _storage.delete(key: 'session_token');
      await _storage.delete(key: 'refresh_token');
      await _storage.delete(key: 'is_logged_in');
      print('✅ All tokens cleared successfully!');
    } catch (e) {
      print('❌ Error clearing tokens: $e');
      throw Exception('Failed to clear tokens: ${e.toString()}');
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
    print('🚀 [AUTH_SERVICE] Starting user login...');
    print('📧 Email: $email');

    try {
      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-in');
      print('🌐 Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
        'password': password,
      };

      print('📦 Request Body: ${jsonEncode(requestBody)}');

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

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code (accept both 200 and 201)
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ Login successful!');
        print(
            '🎫 Session Token: ${responseData['tokens']?['sessionToken']?.substring(0, 20)}...');
        print(
            '🔄 Refresh Token: ${responseData['tokens']?['refreshToken']?.substring(0, 20)}...');

        return responseData;
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        print('❌ Invalid credentials - Status: ${response.statusCode}');
        throw const HttpException(
          'Invalid credentials. Please try again.',
        );
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        throw HttpException(
          'Login failed with status ${response.statusCode}. Please try again.',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Login failed: ${e.toString()}');
    }
  }

  /// Logout user and clear tokens
  ///
  /// Sends logout request to server and clears local tokens
  ///
  /// Returns true on success, false on failure
  static Future<bool> logoutUser() async {
    print('🚀 [AUTH_SERVICE] Starting user logout...');

    try {
      // Get session token from secure storage
      final sessionToken = await getSessionToken();

      if (sessionToken == null) {
        print('⚠️ No session token found - user may already be logged out');
        // Still try to clear any remaining tokens
        await clearTokens();
        return true;
      }

      print('🎫 Session Token found: ${sessionToken.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/sign-out');
      print('🌐 Request URL: $url');

      // Make POST request with Authorization header
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $sessionToken',
        },
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final responseData = jsonDecode(response.body);
          if (responseData is Map<String, dynamic>) {
            print('✅ Logout successful!');
            print('💬 Message: ${responseData['message'] ?? 'Logged out successfully'}');
          } else {
            print('✅ Logout successful! (Response is not a map)');
          }
        } catch (e) {
          // If response body is empty or not JSON, still treat as success
          print('✅ Logout successful! (Could not parse response: $e)');
        }

        // Clear tokens from secure storage
        await clearTokens();
        print('🗑️ Tokens cleared from secure storage');

        return true;
      } else if (response.statusCode == 401) {
        print('⚠️ Unauthorized - Token may be expired');
        // Still clear tokens locally
        await clearTokens();
        return true;
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        throw HttpException(
          'Logout failed with status ${response.statusCode}.',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Logout failed: ${e.toString()}');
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
      print('⏳ [AUTH_SERVICE] Refresh already in progress, waiting...');
      return await _refreshInProgress!;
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
      print('⚠️ [AUTH_SERVICE] Refresh already in progress, skipping duplicate call');
      return false;
    }

    _isRefreshing = true;
    print('🔄 [AUTH_SERVICE] Starting token refresh...');

    try {
      // Get refresh token from secure storage
      final refreshToken = await getRefreshToken();

      if (refreshToken == null) {
        print('⚠️ No refresh token found - user needs to login');
        return false;
      }

      print('🎫 Refresh Token found: ${refreshToken.substring(0, 20)}...');

      final url = Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/refresh');
      print('🌐 Request URL: $url');

      // Make POST request with Authorization header
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ Token refresh successful!');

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

        print('🎫 New Session Token: ${newSessionToken.substring(0, 20)}...');
        print('🔄 New Refresh Token: ${newRefreshToken.substring(0, 20)}...');

        // Save new tokens to secure storage (overwrite old ones)
        await saveTokens(
          sessionToken: newSessionToken,
          refreshToken: newRefreshToken,
        );

        print('💾 New tokens saved successfully!');
        
        _isRefreshing = false;
        return true;
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print('⚠️ Refresh token expired or invalid - user needs to login');
        // Clear all tokens
        await clearTokens();
        // Also clear SessionService state
        await SessionService.clearSession();
        _isRefreshing = false;
        return false;
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        // Don't clear tokens on server errors - might be temporary
        _isRefreshing = false;
        throw const HttpException(
          'Server error. Please try again later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        _isRefreshing = false;
        throw HttpException(
          'Token refresh failed with status ${response.statusCode}.',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      // Don't clear tokens on network errors - might be temporary connectivity issue
      _isRefreshing = false;
      throw const HttpException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      _isRefreshing = false;
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      _isRefreshing = false;
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');
      _isRefreshing = false;

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Token refresh failed: ${e.toString()}');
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
        print('⚠️ No session token found');
        return false;
      }

      print('✅ Session token exists');
      return true;
    } catch (e) {
      print('❌ Error checking session validity: $e');
      return false;
    }
  }

  /// Attempt to restore session or refresh tokens on app startup
  ///
  /// Returns true if session is valid or successfully refreshed
  /// Returns false if user needs to login
  static Future<bool> restoreSession() async {
    print('🔄 [AUTH_SERVICE] Attempting to restore session...');

    try {
      // First check if we have a session token
      final hasSession = await isSessionValid();

      if (hasSession) {
        print('✅ Session token found - user appears to be logged in');
        return true;
      }

      // No session token, try to refresh
      print('⚠️ No session token, attempting token refresh...');
      final refreshed = await refreshTokens();

      if (refreshed) {
        print('✅ Session restored via token refresh!');
        return true;
      } else {
        print('❌ Token refresh failed - user needs to login');
        return false;
      }
    } catch (e) {
      print('❌ Error restoring session: $e');
      return false;
    }
  }

  /// Send password reset email
  ///
  /// Sends a password reset link to the user's email
  ///
  /// Returns true on success, throws exception on failure
  static Future<bool> forgotPassword(String email) async {
    print('🚀 [AUTH_SERVICE] Starting forgot password request...');
    print('📧 Email: $email');

    try {
      final url =
          Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/forgot-password');
      print('🌐 Request URL: $url');

      // Prepare request body
      final requestBody = {
        'email': email,
      };

      print('📦 Request Body: ${jsonEncode(requestBody)}');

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

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final success = responseData['success'] == true;

        if (success) {
          print('✅ Password reset email sent successfully!');
          return true;
        } else {
          print('❌ API returned success: false');
          throw const HttpException(
            'Failed to send reset email. Please try again.',
          );
        }
      } else if (response.statusCode == 400 || response.statusCode == 404) {
        print('❌ Email not found - Status: ${response.statusCode}');
        // Note: For security, we might still show "Email sent" to user
        // but the API might indicate the email wasn't found
        throw const HttpException(
          'Email not found. Please check and try again.',
        );
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        throw const HttpException(
          'Server error. Try later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        throw HttpException(
          'Failed to send reset email. Status: ${response.statusCode}',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to send reset email: ${e.toString()}');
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
    print('🚀 [AUTH_SERVICE] Starting password reset...');
    print('🎫 Token: ${token.substring(0, 20)}...');

    try {
      final url =
          Uri.parse('${AppConstants.baseUrl}/$_authEndpoint/reset-password');
      print('🌐 Request URL: $url');

      // Prepare request body
      final requestBody = {
        'token': token,
        'newPassword': newPassword,
      };

      print(
          '📦 Request Body: {"token": "${token.substring(0, 20)}...", "newPassword": "***"}');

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

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Handle response based on status code
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body) as Map<String, dynamic>;
        final success = responseData['success'] == true;

        if (success) {
          print('✅ Password reset successful!');
          return true;
        } else {
          print('❌ API returned success: false');
          throw const HttpException(
            'Password reset failed. Please try again.',
          );
        }
      } else if (response.statusCode == 400 || response.statusCode == 401) {
        print('❌ Invalid or expired token - Status: ${response.statusCode}');
        throw const HttpException(
          'Token invalid or expired. Please request a new reset link.',
        );
      } else if (response.statusCode >= 500) {
        print('❌ Server Error - Status: ${response.statusCode}');
        throw const HttpException(
          'Server error. Please try later.',
        );
      } else {
        print('❌ Unexpected Error - Status: ${response.statusCode}');
        throw HttpException(
          'Password reset failed. Status: ${response.statusCode}',
        );
      }
    } on io.SocketException catch (e) {
      print('❌ Network Error: $e');
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e) {
      print('❌ Client Error: $e');
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException catch (e) {
      print('❌ JSON Parse Error: $e');
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } catch (e) {
      print('❌ Unexpected Error: $e');

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Password reset failed: ${e.toString()}');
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
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one lowercase letter
    if (!password.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }

    // Check for at least one digit
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    return null; // Password is valid
  }
}
