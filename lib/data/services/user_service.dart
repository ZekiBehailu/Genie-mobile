import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/data/models/user_model.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // For MediaType

/// User service for API operations
class UserService {
  static const String _baseEndpoint = 'api/users';

  /// Get current user profile with automatic token refresh on 401
  ///
  /// Returns UserModel if successful, null if user needs to login
  static Future<UserModel?> getCurrentUser() async {
    AppLogger.d('[USER_SERVICE] Fetching current user profile...');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        return null;
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_baseEndpoint/me');
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Make GET request
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] User profile fetched successfully!');
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final user = UserModel.fromJson(data);

        if (kDebugMode) {
          AppLogger.d(
              '[USER_SERVICE] User: ${user.fullName} (${user.displayUsername})',);
          AppLogger.d('[USER_SERVICE] Email: ${user.email}');
          AppLogger.d('[USER_SERVICE] Addresses: ${user.addresses.length}');
        }

        return user;
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying user profile fetch...',);
          // Retry the API call with new token
          return await getCurrentUser();
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          return null;
        }
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server temporarily unavailable. Please try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to load user profile. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Please check your internet connection.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to load user profile: $e');
    }
  }

  /// Update user profile with firstName, lastName, and username
  ///
  /// Returns updated UserModel if successful, null if user needs to login
  static Future<UserModel?> updateUserProfile({
    required String firstName,
    required String lastName,
    required String username,
  }) async {
    AppLogger.d('[USER_SERVICE] Updating user profile...');
    AppLogger.d('[USER_SERVICE] First Name: $firstName');
    AppLogger.d('[USER_SERVICE] Last Name: $lastName');
    AppLogger.d('[USER_SERVICE] Username: $username');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_baseEndpoint/me');
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'firstName': firstName,
        'lastName': lastName,
        'username': username,
      };

      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Make PATCH request
      final response = await http
          .patch(
            url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Profile updated successfully!');
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        if (kDebugMode) {
          AppLogger.d(
            '[USER_SERVICE] Updated User: ${updatedUser.fullName} (${updatedUser.displayUsername})',
          );
        }

        return updatedUser;
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying profile update...',);
          // Retry the API call with new token
          return await updateUserProfile(
            firstName: firstName,
            lastName: lastName,
            username: username,
          );
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: ApiErrorParser.getDefaultMessage(400),
        );
        AppLogger.e('[USER_SERVICE] 400 Bad Request: $errorMessage');
        throw HttpException(errorMessage);
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to update profile. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to update profile: $e');
    }
  }

  /// Upload user avatar with multipart/form-data
  ///
  /// Returns avatar key (URL path) if successful
  static Future<String?> uploadAvatar(File imageFile) async {
    AppLogger.d('[USER_SERVICE] [USER_SERVICE] Uploading avatar...');
    AppLogger.d('[USER_SERVICE] File path: ${imageFile.path}');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_baseEndpoint/me/avatar');
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Create multipart request
      final request = http.MultipartRequest('POST', url);

      // Add authorization header
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Adding file to multipart request...');
      }

      // Add file to request
      final multipartFile = await http.MultipartFile.fromPath(
        'file', // Field name as per API spec
        imageFile.path,
        contentType:
            MediaType('image', 'jpeg'), // Assuming JPEG, adjust if needed
      );

      request.files.add(multipartFile);
      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] File added: ${multipartFile.filename} (${multipartFile.length} bytes)',);
      }

      // Send request with timeout
      AppLogger.d('[USER_SERVICE] Sending multipart request...');
      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 30), // Longer timeout for file upload
          );

      // Get response body
      final responseBody = await streamedResponse.stream.bytesToString();
      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${streamedResponse.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Response Body: $responseBody');
      }

      if (streamedResponse.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Avatar uploaded successfully!');

        final data = jsonDecode(responseBody) as Map<String, dynamic>;
        final avatarKey = data['key'] as String?;

        if (avatarKey != null) {
          if (kDebugMode) {
            AppLogger.d('[USER_SERVICE] Avatar Key: $avatarKey');
          }
          return avatarKey;
        } else {
          AppLogger.w('[USER_SERVICE] No avatar key in response');
          throw const HttpException('Invalid response: Missing avatar key');
        }
      } else if (streamedResponse.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying avatar upload...',);
          // Retry the API call with new token
          return await uploadAvatar(imageFile);
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (streamedResponse.statusCode == 400) {
        AppLogger.e(
            '[USER_SERVICE] Bad Request - Status: ${streamedResponse.statusCode}',);
        throw const HttpException(
          'Invalid file. Please upload a valid image.',
        );
      } else if (streamedResponse.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${streamedResponse.statusCode}',);
        throw const HttpException(
          'Server error. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${streamedResponse.statusCode}',);
        throw HttpException(
          'Failed to upload avatar. Status: ${streamedResponse.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on TimeoutException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Timeout Error: $e', e, stackTrace);
      throw const HttpException(
        'Upload timeout. Please check your connection and try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to upload avatar: $e');
    }
  }

  /// Add new address to user profile
  ///
  /// Returns updated UserModel with new address if successful
  static Future<UserModel?> addUserAddress({
    required String title,
    required String address,
    required String additionalInfo,
    required String zipCode,
    required String city,
    required String state,
    required String country,
    required bool isDefault,
  }) async {
    AppLogger.d('[USER_SERVICE] Adding new address...');
    AppLogger.d('[USER_SERVICE] Title: $title');
    AppLogger.d('[USER_SERVICE] Address: $address');
    AppLogger.d('[USER_SERVICE] City: $city, State: $state');
    AppLogger.d('[USER_SERVICE] Is Default: $isDefault');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      // Prepare request body
      final requestBody = {
        'title': title,
        'address': address,
        'additionalInfo': additionalInfo,
        'zipCode': zipCode,
        'city': city,
        'state': state,
        'country': country,
        'isDefault': isDefault,
      };

      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Try /me/address first (as per integration docs), fallback to /me/add-address if 404
      var url = Uri.parse('${AppConstants.baseUrl}/$_baseEndpoint/me/address');
      AppLogger.d('[USER_SERVICE] Request URL (primary): $url');

      // Make POST request
      var response = await http
          .post(
            url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
      }

      // If 404, try the alternative endpoint
      if (response.statusCode == 404) {
        AppLogger.w(
            '[USER_SERVICE] 404 on /me/address, trying /me/add-address...',);
        url =
            Uri.parse('${AppConstants.baseUrl}/$_baseEndpoint/me/add-address');
        AppLogger.d('[USER_SERVICE] Request URL (fallback): $url');

        response = await http
            .post(
              url,
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
              body: jsonEncode(requestBody),
            )
            .timeout(AppConstants.apiTimeout);

        AppLogger.d(
            '[USER_SERVICE] Response Status Code (fallback): ${response.statusCode}',);
        if (kDebugMode) {
          AppLogger.d(
              '[USER_SERVICE] Response Body (fallback): ${response.body}',);
        }
      }

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Address added successfully!');

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        AppLogger.i(
            '[USER_SERVICE] Updated User has ${updatedUser.addresses.length} addresses',);

        return updatedUser;
      } else if (response.statusCode == 201) {
        // Some APIs return 201 for creation
        AppLogger.i('[USER_SERVICE] Address created successfully (201)!');
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        AppLogger.i(
            '[USER_SERVICE] Updated User has ${updatedUser.addresses.length} addresses',);

        return updatedUser;
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying add address...',);
          // Retry the API call with new token
          return await addUserAddress(
            title: title,
            address: address,
            additionalInfo: additionalInfo,
            zipCode: zipCode,
            city: city,
            state: state,
            country: country,
            isDefault: isDefault,
          );
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 400) {
        AppLogger.e(
            '[USER_SERVICE] Bad Request - Status: ${response.statusCode}',);
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Error Response: ${response.body}');
        }

        // Try to parse error message from response
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ??
              errorData['error'] ??
              'Invalid address data. Please check inputs.';
          throw HttpException(errorMessage.toString());
        } catch (e, stackTrace) {
          AppLogger.e('[USER_SERVICE] Error: $e', e, stackTrace);
          if (e is HttpException) rethrow;
          throw const HttpException(
            'Invalid address data. Please check inputs.',
          );
        }
      } else if (response.statusCode == 409) {
        AppLogger.e('[USER_SERVICE] Conflict - Status: ${response.statusCode}');
        throw const HttpException(
          'An address with this title already exists.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to add address. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on TimeoutException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Timeout Error: $e', e, stackTrace);
      throw const HttpException(
        'Request timeout. Please check your connection and try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to add address: $e');
    }
  }

  /// Update existing address
  ///
  /// Returns updated UserModel with modified address if successful
  static Future<UserModel?> updateUserAddress({
    required String addressId,
    required String title,
    required String address,
    required String additionalInfo,
    required String zipCode,
    required String city,
    required String state,
    required String country,
    required bool isDefault,
  }) async {
    AppLogger.d('[USER_SERVICE] Updating address...');
    AppLogger.d('[USER_SERVICE] Address ID: $addressId');
    AppLogger.d('[USER_SERVICE] Title: $title');
    AppLogger.d('[USER_SERVICE] Address: $address');
    AppLogger.d('[USER_SERVICE] City: $city, State: $state');
    AppLogger.d('[USER_SERVICE] Is Default: $isDefault');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_baseEndpoint/me/address/$addressId',
      );
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Prepare request body
      final requestBody = {
        'title': title,
        'address': address,
        'additionalInfo': additionalInfo,
        'zipCode': zipCode,
        'city': city,
        'state': state,
        'country': country,
        'isDefault': isDefault,
      };

      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Request Body: ${jsonEncode(requestBody)}');
      }

      // Make PATCH request
      final response = await http
          .patch(
            url,
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
      }

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Address updated successfully!');

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        AppLogger.i(
            '[USER_SERVICE] Updated User has ${updatedUser.addresses.length} addresses',);

        return updatedUser;
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying update address...',);
          // Retry the API call with new token
          return await updateUserAddress(
            addressId: addressId,
            title: title,
            address: address,
            additionalInfo: additionalInfo,
            zipCode: zipCode,
            city: city,
            state: state,
            country: country,
            isDefault: isDefault,
          );
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 400) {
        AppLogger.e(
            '[USER_SERVICE] Bad Request - Status: ${response.statusCode}',);
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Error Response: ${response.body}');
        }

        // Try to parse error message from response
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ??
              errorData['error'] ??
              'Invalid input. Please check all fields.';
          throw HttpException(errorMessage.toString());
        } catch (e, stackTrace) {
          AppLogger.e('[USER_SERVICE] Error: $e', e, stackTrace);
          if (e is HttpException) rethrow;
          throw const HttpException(
            'Invalid input. Please check all fields.',
          );
        }
      } else if (response.statusCode == 404) {
        AppLogger.e(
            '[USER_SERVICE] Not Found - Status: ${response.statusCode}',);
        throw const HttpException(
          'Address not found.',
        );
      } else if (response.statusCode == 409) {
        AppLogger.e('[USER_SERVICE] Conflict - Status: ${response.statusCode}');
        throw const HttpException(
          'Duplicate address title.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to update address. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on TimeoutException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Timeout Error: $e', e, stackTrace);
      throw const HttpException(
        'Request timeout. Please check your connection and try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to update address: $e');
    }
  }

  /// Delete existing address
  ///
  /// Returns updated UserModel with remaining addresses if successful
  static Future<UserModel?> deleteUserAddress(String addressId) async {
    AppLogger.d('[USER_SERVICE] Deleting address...');
    AppLogger.d('[USER_SERVICE] Address ID: $addressId');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_baseEndpoint/me/address/$addressId',
      );
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Make DELETE request
      final response = await http.delete(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Address deleted successfully!');
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
        }

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        AppLogger.i(
            '[USER_SERVICE] Updated User has ${updatedUser.addresses.length} addresses remaining',);

        return updatedUser;
      } else if (response.statusCode == 204) {
        // Some APIs return 204 No Content for successful deletion
        AppLogger.i(
            '[USER_SERVICE] Address deleted successfully (204 No Content)!',);

        // Since there's no body, we need to fetch the updated user
        AppLogger.d('[USER_SERVICE] Fetching updated user profile...');
        return await getCurrentUser();
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying delete address...',);
          // Retry the API call with new token
          return await deleteUserAddress(addressId);
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 400) {
        AppLogger.e(
            '[USER_SERVICE] Bad Request - Status: ${response.statusCode}',);
        throw const HttpException(
          'Invalid address ID.',
        );
      } else if (response.statusCode == 404) {
        AppLogger.e(
            '[USER_SERVICE] Not Found - Status: ${response.statusCode}',);
        throw const HttpException(
          'Address not found or already deleted.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Server error. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to delete address. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on TimeoutException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Timeout Error: $e', e, stackTrace);
      throw const HttpException(
        'Request timeout. Please check your connection and try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to delete address: $e');
    }
  }

  /// Set address as default for billing/shipping
  ///
  /// Returns updated UserModel with the specified address marked as default
  static Future<UserModel?> setDefaultAddress(String addressId) async {
    AppLogger.d('[USER_SERVICE] [USER_SERVICE] Setting default address...');
    AppLogger.d('[USER_SERVICE] Address ID: $addressId');

    try {
      // Get session token from secure storage
      final token = await AuthService.getSessionToken();

      if (token == null) {
        AppLogger.w(
            '[USER_SERVICE] No session token found - user needs to login',);
        throw const HttpException(
          'User not authenticated. Please login again.',
        );
      }

      if (kDebugMode) {
        AppLogger.d(
            '[USER_SERVICE] Session Token found: ${token.substring(0, 20)}...',);
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_baseEndpoint/me/address/$addressId',
      );
      AppLogger.d('[USER_SERVICE] Request URL: $url');

      // Make PATCH request (no body needed - just marking as default)
      final response = await http.patch(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ).timeout(AppConstants.apiTimeout);

      AppLogger.d(
          '[USER_SERVICE] Response Status Code: ${response.statusCode}',);
      if (kDebugMode) {
        AppLogger.d('[USER_SERVICE] Response Body: ${response.body}');
      }

      if (response.statusCode == 200) {
        AppLogger.i('[USER_SERVICE] Default address set successfully!');

        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final updatedUser = UserModel.fromJson(data);

        // Count how many addresses are marked as default
        final defaultCount =
            updatedUser.addresses.where((addr) => addr.isDefault).length;
        AppLogger.i(
            '[USER_SERVICE] Updated User has ${updatedUser.addresses.length} addresses ($defaultCount default)',);

        return updatedUser;
      } else if (response.statusCode == 401) {
        AppLogger.w(
            '[USER_SERVICE] Unauthorized - Attempting token refresh...',);

        // Attempt to refresh tokens
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[USER_SERVICE] Token refresh successful! Retrying set default address...',);
          // Retry the API call with new token
          return await setDefaultAddress(addressId);
        } else {
          AppLogger.e(
              '[USER_SERVICE] Token refresh failed - user needs to login',);
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 400) {
        AppLogger.e(
            '[USER_SERVICE] Bad Request - Status: ${response.statusCode}',);
        if (kDebugMode) {
          AppLogger.d('[USER_SERVICE] Error Response: ${response.body}');
        }

        // Try to parse error message from response
        try {
          final errorData = jsonDecode(response.body) as Map<String, dynamic>;
          final errorMessage = errorData['message'] ??
              errorData['error'] ??
              'Invalid request. Please try again.';
          throw HttpException(errorMessage.toString());
        } catch (e, stackTrace) {
          AppLogger.e('[USER_SERVICE] Error: $e', e, stackTrace);
          if (e is HttpException) rethrow;
          throw const HttpException(
            'Invalid request. Please try again.',
          );
        }
      } else if (response.statusCode == 404) {
        AppLogger.e(
            '[USER_SERVICE] Not Found - Status: ${response.statusCode}',);
        throw const HttpException(
          'Address not found or already deleted.',
        );
      } else if (response.statusCode >= 500) {
        AppLogger.e(
            '[USER_SERVICE] Server Error - Status: ${response.statusCode}',);
        throw const HttpException(
          'Unable to update default address. Try again later.',
        );
      } else {
        AppLogger.e(
            '[USER_SERVICE] Unexpected Error - Status: ${response.statusCode}',);
        throw HttpException(
          'Failed to set default address. Status: ${response.statusCode}',
        );
      }
    } on SocketException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Network Error: $e', e, stackTrace);
      throw const HttpException(
        'Network issue. Try again.',
      );
    } on http.ClientException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Client Error: $e', e, stackTrace);
      throw HttpException('Network error: $e');
    } on FormatException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] JSON Parse Error: $e', e, stackTrace);
      throw const HttpException(
        'Invalid response from server. Please try again.',
      );
    } on TimeoutException catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Timeout Error: $e', e, stackTrace);
      throw const HttpException(
        'Request timeout. Please check your connection and try again.',
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[USER_SERVICE] Unexpected Error: $e', e, stackTrace);

      // If it's already an HttpException, rethrow it
      if (e is HttpException) {
        rethrow;
      }

      throw HttpException('Failed to set default address: $e');
    }
  }

  /// Delete user account (placeholder for future implementation)
  static Future<void> deleteAccount() async {
    AppLogger.w('[USER_SERVICE] Delete account not implemented yet');
    throw UnimplementedError('Delete account not implemented yet');
  }
}
