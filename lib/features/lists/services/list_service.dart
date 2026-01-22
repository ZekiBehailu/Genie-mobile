import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';

/// Service for list operations
class ListService {
  static const String _listsEndpoint = 'api/lists';

  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  /// Create a new list in a collection
  static Future<Map<String, dynamic>> createList({
    required String collectionId,
    required String name,
    String? description,
    String? category,
    String? privacy,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // Validate collection ID
      if (collectionId.trim().isEmpty) {
        throw const HttpException('Collection ID cannot be empty.');
      }

      final url = Uri.parse(
          '${AppConstants.baseUrl}/$_listsEndpoint/create/$collectionId');

      // Validate name is not empty after trim
      final trimmedName = name.trim();
      if (trimmedName.isEmpty) {
        throw const HttpException('List name cannot be empty.');
      }

      final requestBody = <String, dynamic>{
        'name': trimmedName,
      };

      // Note: API does NOT accept 'description' field for list creation
      // The API explicitly rejects it with "property description should not exist"
      // Description functionality may be added later or handled differently

      // Note: API does NOT accept 'category' field for list creation
      // Category is likely set at the collection level, not the list level

      // Privacy: Include if provided, otherwise default to PRIVATE
      final privacyValue = (privacy != null && privacy.trim().isNotEmpty)
          ? privacy.trim().toUpperCase()
          : 'PRIVATE';
      requestBody['privacy'] = privacyValue;

      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        // Extract list data
        final listData = data['list'] as Map<String, dynamic>? ?? data;

        // Verify list has required fields
        final listId = listData['id'] as String?;
        final listName = listData['name'] as String?;

        if (listId == null || listName == null) {
          AppLogger.w(
              '[LIST_SERVICE] List data missing ID or name. ID: $listId, Name: $listName');
        }

        // CRITICAL: Verify the list was actually created and appears in collection
        if (listId != null) {
          try {
            // Wait for backend to sync
            await Future<void>.delayed(const Duration(milliseconds: 800));

            // Test 1: Fetch the list directly
            final testUrl = Uri.parse(
                '${AppConstants.baseUrl}/$_listsEndpoint/single/$listId');
            final testResponse = await http.get(
              testUrl,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
            ).timeout(const Duration(seconds: 10));

            if (testResponse.statusCode != 200) {
              AppLogger.w(
                  '[LIST_SERVICE] Verification: Could not fetch list (status: ${testResponse.statusCode})');
            }

            // Test 2: Check if list appears in collection lists
            await Future<void>.delayed(const Duration(milliseconds: 500));
            final collectionListsUrl = Uri.parse(
                '${AppConstants.baseUrl}/$_listsEndpoint/collection/$collectionId');
            final collectionListsResponse = await http.get(
              collectionListsUrl,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                'Authorization': 'Bearer $token',
              },
            ).timeout(const Duration(seconds: 10));

            if (collectionListsResponse.statusCode == 200) {
              final collectionListsData =
                  jsonDecode(collectionListsResponse.body);

              // Parse lists from response
              var lists = <dynamic>[];
              if (collectionListsData is List) {
                lists = collectionListsData;
              } else if (collectionListsData is Map &&
                  collectionListsData.containsKey('lists')) {
                lists = collectionListsData['lists'] as List<dynamic>? ?? [];
              }

              final foundInCollection = lists.any((l) {
                final lMap = l as Map<String, dynamic>?;
                return lMap != null &&
                    (lMap['id'] == listId || lMap['name'] == listName);
              });

              if (!foundInCollection) {
                AppLogger.w(
                    '[LIST_SERVICE] Verification: List not found in collection lists. ID=$listId, Name=$listName');
              }
            } else {
              AppLogger.w(
                  '[LIST_SERVICE] Verification: Could not fetch collection lists (status: ${collectionListsResponse.statusCode})');
            }
          } on Exception catch (e, stackTrace) {
            AppLogger.e('[LIST_SERVICE] Verification error: $e', e, stackTrace);
          }
        }

        return listData;
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: 'Failed to create list. Invalid request.',
        );
        throw HttpException(errorMessage);
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await createList(
            collectionId: collectionId,
            name: name,
            description: description,
            category: category,
            privacy: privacy,
          );
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 404) {
        throw const HttpException('Collection not found.');
      } else if (response.statusCode >= 500) {
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage = errorData['message'] as String? ??
              errorData['error'] as String? ??
              'Server error. Please try again later.';
          throw HttpException(errorMessage);
        } on Exception catch (e) {
          if (e is HttpException) rethrow;
          throw HttpException(
              'Server error (${response.statusCode}). Please try again later.');
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage = errorData['message'] as String? ??
              errorData['error'] as String? ??
              'Failed to create list.';
          throw HttpException(errorMessage);
        } on Exception catch (e) {
          if (e is HttpException) rethrow;
          throw HttpException('Failed to create list: ${response.statusCode}');
        }
      }
    } on HttpException {
      rethrow;
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on Exception catch (e, stackTrace) {
      if (e is HttpException) rethrow;
      AppLogger.e('[LIST_SERVICE] Error creating list: $e', e, stackTrace);
      throw HttpException('Error creating list: ${e}');
    }
  }

  /// Update list
  static Future<Map<String, dynamic>> updateList({
    required String listId,
    required String name,
    String? description,
    String? category,
    String? privacy,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url =
          Uri.parse('${AppConstants.baseUrl}/$_listsEndpoint/update/$listId');

      final requestBody = <String, dynamic>{
        'name': name.trim(),
      };
      if (description != null) requestBody['description'] = description;
      if (category != null) requestBody['category'] = category;
      if (privacy != null) requestBody['privacy'] = privacy;

      final response = await http
          .patch(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['list'] as Map<String, dynamic>? ?? data;
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await updateList(
            listId: listId,
            name: name,
            description: description,
            category: category,
            privacy: privacy,
          );
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 404) {
        throw const HttpException('List not found.');
      } else {
        throw HttpException('Failed to update list: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } on Exception catch (e, stackTrace) {
      if (e is HttpException) rethrow;
      AppLogger.e('[LIST_SERVICE] Error updating list: $e', e, stackTrace);
      throw HttpException('Error updating list: ${e}');
    }
  }

  /// Delete list
  static Future<void> deleteList(String listId) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url =
          Uri.parse('${AppConstants.baseUrl}/$_listsEndpoint/delete/$listId');

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200 || response.statusCode == 204) {
        // No logging for routine successful deletion - only log errors
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          await deleteList(listId);
          return;
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 404) {
        throw const HttpException('List not found.');
      } else {
        throw HttpException('Failed to delete list: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } on Exception catch (e, stackTrace) {
      if (e is HttpException) rethrow;
      AppLogger.e('[LIST_SERVICE] Error deleting list: $e', e, stackTrace);
      throw HttpException('Error deleting list: ${e}');
    }
  }

  /// Get list share link
  static Future<String> getShareLink(String listId) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url =
          Uri.parse('${AppConstants.baseUrl}/$_listsEndpoint/single/$listId');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final listData = data['list'] as Map<String, dynamic>? ?? data;
        final shareLink = listData['shareLink'] as String?;

        if (shareLink != null && shareLink.isNotEmpty) {
          return shareLink;
        }
        throw const HttpException('Share link not available for this list.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await getShareLink(listId);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 404) {
        throw const HttpException('List not found.');
      } else {
        throw HttpException('Failed to get share link: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } on Exception catch (e, stackTrace) {
      if (e is HttpException) rethrow;
      AppLogger.e('[LIST_SERVICE] Error getting share link: $e', e, stackTrace);
      throw HttpException('Error getting share link: ${e}');
    }
  }
}
