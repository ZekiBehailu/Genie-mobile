import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/image_utils.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';
import 'package:genie_mobile/features/saves/data/saves_repository.dart';

/// Real API implementation of SavesRepository
class ApiSavesRepository implements SavesRepository {
  static const String _collectionsEndpoint = 'api/collections';
  static const String _listsEndpoint = 'api/lists';

  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  @override
  Future<List<CollectionSection>> fetchHomeCollections({
    String? query,
    String? sort,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // Use /api/collections/my to get user's collections
      final url = Uri.parse('${AppConstants.baseUrl}/$_collectionsEndpoint/my');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);

        // Handle both response formats: direct List or Map with 'collections' key
        List<dynamic> collectionsData;
        if (responseData is List) {
          // API returns List directly
          collectionsData = responseData;
        } else if (responseData is Map<String, dynamic>) {
          // API returns Map with 'collections' key
          collectionsData = responseData['collections'] as List<dynamic>? ?? [];
        } else {
          throw const HttpException('Invalid response format from server.');
        }
        // No logging for routine successful requests - only log errors

        final collections = <CollectionSection>[];

        for (final collectionData in collectionsData) {
          final collectionMap = collectionData as Map<String, dynamic>?;
          if (collectionMap == null) continue;

          // Get lists for this collection
          final collectionId = collectionMap['id'] as String?;
          if (collectionId == null || collectionId.isEmpty) continue;

          final lists = await _fetchCollectionLists(collectionId, token);

          collections.add(
            CollectionSection(
              id: collectionId,
              title: collectionMap['name'] as String? ?? 'Collection',
              listsCount: lists.length,
              createdAt: collectionMap['createdAt'] != null
                  ? DateTime.parse(collectionMap['createdAt'] as String)
                  : DateTime.now(),
              updatedAt: collectionMap['updatedAt'] != null
                  ? DateTime.parse(collectionMap['updatedAt'] as String)
                  : DateTime.now(),
              lists: lists,
            ),
          );
        }

        // Apply search filter if query is provided
        if (query != null && query.isNotEmpty) {
          return collections
              .where(
                (collection) =>
                    collection.title
                        .toLowerCase()
                        .contains(query.toLowerCase()) ||
                    collection.lists.any(
                      (list) => list.title
                          .toLowerCase()
                          .contains(query.toLowerCase()),
                    ),
              )
              .toList();
        }

        // Apply sorting if provided
        if (sort != null) {
          switch (sort) {
            case 'title_asc':
              collections.sort((a, b) => a.title.compareTo(b.title));
            case 'title_desc':
              collections.sort((a, b) => b.title.compareTo(a.title));
            case 'count_asc':
              collections.sort((a, b) => a.listsCount.compareTo(b.listsCount));
            case 'count_desc':
              collections.sort((a, b) => b.listsCount.compareTo(a.listsCount));
          }
        }

        return collections;
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await fetchHomeCollections(query: query, sort: sort);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to fetch collections: ${response.statusCode}');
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
      AppLogger.e('[SAVES_REPO] Error fetching collections: $e', e, stackTrace);
      throw HttpException('Error fetching collections: ${e}');
    }
  }

  /// Fetch lists for a collection
  Future<List<SavedListCard>> _fetchCollectionLists(
    String collectionId,
    String token,
  ) async {
    try {
      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_listsEndpoint/collection/$collectionId',
      );

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final responseBody = response.body;

        dynamic decodedData;
        try {
          decodedData = jsonDecode(responseBody);
        } on Exception catch (e, stackTrace) {
          AppLogger.e('[SAVES_REPO] JSON decode error: $e', e, stackTrace);
          return [];
        }

        // Handle different response structures
        var listsData = <dynamic>[];

        if (decodedData is List) {
          // API returns list directly
          listsData = decodedData;
        } else if (decodedData is Map<String, dynamic>) {
          // API returns object with lists key
          // Try different possible keys
          if (decodedData.containsKey('lists')) {
            listsData = decodedData['lists'] as List<dynamic>? ?? [];
          } else if (decodedData.containsKey('data')) {
            final data = decodedData['data'];
            if (data is List) {
              listsData = data;
            } else if (data is Map && data.containsKey('lists')) {
              listsData = data['lists'] as List<dynamic>? ?? [];
            }
          } else {
            // Maybe the response is the list itself wrapped?
            if (decodedData.length == 1 && decodedData.values.first is List) {
              listsData = decodedData.values.first as List<dynamic>;
            }
          }
        }

        if (listsData.isEmpty) {
          // No logging for empty lists - this is normal for new collections
        }

        final lists = <SavedListCard>[];

        for (var i = 0; i < listsData.length; i++) {
          final listData = listsData[i];

          final listMap = listData as Map<String, dynamic>?;
          if (listMap == null) {
            // Skip null items silently - no logging needed for routine data issues
            continue;
          }

          final listId = listMap['id'] as String?;
          if (listId == null || listId.isEmpty) {
            // Skip items without ID silently - no logging needed for routine data issues
            continue;
          }

          final listName = listMap['name'] as String? ?? 'List';

          // Get preview images from items
          final itemsData = listMap['items'] as List<dynamic>? ?? [];
          final previewImages = <String>[];

          for (final itemData in itemsData.take(3)) {
            final itemMap = itemData as Map<String, dynamic>?;
            if (itemMap == null) continue;

            final imageUrl = ImageUtils.getItemImageUrl(itemMap);
            if (imageUrl.isNotEmpty) {
              previewImages.add(imageUrl);
            }
          }

          // Determine if collage (has multiple images)
          final isCollage = previewImages.length > 1;

          lists.add(
            SavedListCard(
              id: listId,
              title: listName,
              itemsCount: listMap['itemsCount'] as int? ??
                  (listMap['items'] as List<dynamic>?)?.length ??
                  0,
              previewImages: previewImages,
              isCollage: isCollage,
            ),
          );
        }

        return lists;
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          final newToken = await SessionService.sessionToken;
          if (newToken != null) {
            return await _fetchCollectionLists(collectionId, newToken);
          }
        }
        AppLogger.w('[SAVES_REPO] Token refresh failed for collection lists');
        return [];
      }

      AppLogger.w(
          '[SAVES_REPO] Unexpected status code: ${response.statusCode}');
      return [];
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SAVES_REPO] Error fetching lists for collection $collectionId: $e',
          e,
          stackTrace);
      return [];
    }
  }

  @override
  Future<CollectionSection> fetchCollectionById(String collectionId) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_collectionsEndpoint/single/$collectionId',
      );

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
        final collectionMap =
            data['collection'] as Map<String, dynamic>? ?? data;

        final lists = await _fetchCollectionLists(collectionId, token);

        return CollectionSection(
          id: collectionId,
          title: collectionMap['name'] as String? ?? 'Collection',
          listsCount: lists.length,
          createdAt: collectionMap['createdAt'] != null
              ? DateTime.parse(collectionMap['createdAt'] as String)
              : DateTime.now(),
          updatedAt: collectionMap['updatedAt'] != null
              ? DateTime.parse(collectionMap['updatedAt'] as String)
              : DateTime.now(),
          lists: lists,
        );
      } else if (response.statusCode == 404) {
        throw Exception('Collection not found: $collectionId');
      } else {
        throw Exception('Failed to fetch collection: ${response.statusCode}');
      }
    } on Exception catch (e) {
      throw Exception('Error fetching collection: ${e}');
    }
  }

  @override
  Future<SavedListCard> fetchListById(String listId) async {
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
        final listMap = data['list'] as Map<String, dynamic>? ?? data;

        // Get preview images from items
        final itemsData = listMap['items'] as List<dynamic>? ?? [];
        final previewImages = <String>[];

        for (final itemData in itemsData.take(3)) {
          final itemMap = itemData as Map<String, dynamic>?;
          if (itemMap == null) continue;

          final imageUrl = ImageUtils.getItemImageUrl(itemMap);
          if (imageUrl.isNotEmpty) {
            previewImages.add(imageUrl);
          }
        }

        return SavedListCard(
          id: listId,
          title: listMap['name'] as String? ?? 'List',
          itemsCount: listMap['itemsCount'] as int? ?? itemsData.length,
          previewImages: previewImages,
          isCollage: previewImages.length > 1,
        );
      } else if (response.statusCode == 404) {
        throw Exception('List not found: $listId');
      } else {
        throw Exception('Failed to fetch list: ${response.statusCode}');
      }
    } on Exception catch (e) {
      throw Exception('Error fetching list: ${e}');
    }
  }

  @override
  Future<List<CollectionSummary>> searchCollections(
    String query, {
    int limit = 20,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      if (query.trim().isEmpty) {
        return [];
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_collectionsEndpoint/search',
      ).replace(queryParameters: {'q': query, 'limit': limit.toString()});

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
        final collectionsData = data['collections'] as List<dynamic>? ?? [];

        final validCollections = <CollectionSummary>[];

        for (final collectionData in collectionsData) {
          final collectionMap = collectionData as Map<String, dynamic>?;
          if (collectionMap == null) continue;

          final collectionId = collectionMap['id'] as String?;
          if (collectionId == null || collectionId.isEmpty) continue;

          validCollections.add(
            CollectionSummary(
              id: collectionId,
              title: collectionMap['name'] as String? ?? 'Collection',
              listsCount: collectionMap['listsCount'] as int? ?? 0,
              createdAt: collectionMap['createdAt'] != null
                  ? DateTime.parse(collectionMap['createdAt'] as String)
                  : DateTime.now(),
              updatedAt: collectionMap['updatedAt'] != null
                  ? DateTime.parse(collectionMap['updatedAt'] as String)
                  : DateTime.now(),
            ),
          );
        }

        return validCollections;
      }

      return [];
    } on Exception catch (e, stackTrace) {
      AppLogger.w(
          '[SAVES_REPO] Error searching collections: $e', e, stackTrace);
      return [];
    }
  }

  @override
  Future<CollectionSummary> createCollection(String title,
      {String? privacy}) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url =
          Uri.parse('${AppConstants.baseUrl}/$_collectionsEndpoint/create');

      // Build request body
      final requestBody = <String, dynamic>{
        'name': title.trim(),
      };

      // Add privacy if provided, convert to uppercase format expected by API
      if (privacy != null && privacy.isNotEmpty) {
        // Convert privacy string to API format (PUBLIC, PRIVATE, etc.)
        var privacyValue = privacy.toUpperCase();
        // Handle "ME ONLY" -> API might expect "PRIVATE" or a different value
        // Based on API docs, privacy values are typically: PUBLIC, PRIVATE
        if (privacyValue == 'ME ONLY' || privacyValue == 'MEONLY') {
          privacyValue = 'PRIVATE'; // Default to PRIVATE for "Me Only"
        }
        requestBody['privacy'] = privacyValue;
      } else {
        // Default to PRIVATE if not specified
        requestBody['privacy'] = 'PRIVATE';
      }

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
        final collectionMap =
            data['collection'] as Map<String, dynamic>? ?? data;

        return CollectionSummary(
          id: collectionMap['id'] as String,
          title: collectionMap['name'] as String? ?? title.trim(),
          listsCount: 0,
          createdAt: collectionMap['createdAt'] != null
              ? DateTime.parse(collectionMap['createdAt'] as String)
              : DateTime.now(),
          updatedAt: collectionMap['updatedAt'] != null
              ? DateTime.parse(collectionMap['updatedAt'] as String)
              : DateTime.now(),
        );
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: 'Failed to create collection. Invalid request.',
        );
        throw HttpException(errorMessage);
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await createCollection(title, privacy: privacy);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to create collection: ${response.statusCode}');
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
      AppLogger.e('[SAVES_REPO] Error creating collection: $e', e, stackTrace);
      throw HttpException('Error creating collection: ${e}');
    }
  }

  @override
  Future<CollectionSummary> updateCollection({
    required String id,
    required String title,
    String? privacy,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_collectionsEndpoint/update/$id',
      );

      final requestBody = <String, dynamic>{
        'name': title.trim(),
      };
      if (privacy != null) {
        requestBody['privacy'] = privacy;
      }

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
        final collectionMap =
            data['collection'] as Map<String, dynamic>? ?? data;

        return CollectionSummary(
          id: id,
          title: collectionMap['name'] as String? ?? title.trim(),
          listsCount: collectionMap['listsCount'] as int? ?? 0,
          createdAt: collectionMap['createdAt'] != null
              ? DateTime.parse(collectionMap['createdAt'] as String)
              : DateTime.now(),
          updatedAt: collectionMap['updatedAt'] != null
              ? DateTime.parse(collectionMap['updatedAt'] as String)
              : DateTime.now(),
        );
      } else if (response.statusCode == 400) {
        try {
          final errorData = jsonDecode(response.body);
          final errorMessage = errorData['message'] as String? ??
              errorData['error'] as String? ??
              'Invalid request. Please check your input.';
          throw HttpException(errorMessage);
        } on Exception catch (e) {
          if (e is HttpException) rethrow;
          throw const HttpException(
              'Failed to update collection: Invalid request (400)');
        }
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await updateCollection(id: id, title: title, privacy: privacy);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to update collection: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on Exception catch (e, stackTrace) {
      if (e is HttpException) rethrow;
      AppLogger.e('[SAVES_REPO] Error updating collection: $e', e, stackTrace);
      throw HttpException('Error updating collection: ${e}');
    }
  }

  @override
  Future<void> deleteCollection(String id) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse(
        '${AppConstants.baseUrl}/$_collectionsEndpoint/delete/$id',
      );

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
      } else if (response.statusCode == 404) {
        throw const HttpException('Collection not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          await deleteCollection(id);
          return;
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to delete collection: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } catch (e, stackTrace) {
      if (e is HttpException) {
        rethrow;
      }
      AppLogger.e('[SAVES_REPO] Error deleting collection: $e', e, stackTrace);
      throw HttpException('Error deleting collection: ${e}');
    }
  }
}
