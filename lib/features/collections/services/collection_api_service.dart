import 'dart:convert';
import 'dart:io' as io;
import 'package:http/http.dart' as http;

import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/image_utils.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';

/// Real API service for Collections
class CollectionApiService {
  static const String _collectionsEndpoint = 'api/collections';

  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  /// Fetch collection detail with items grouped by category
  static Future<CollectionDetail> fetchCollectionDetail({
    required String collectionId,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse(
          '${AppConstants.baseUrl}/$_collectionsEndpoint/single/$collectionId');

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
        // No logging for routine successful requests - only log errors

        // Parse collection data
        final collectionData =
            data['collection'] as Map<String, dynamic>? ?? data;

        // Parse lists and their items
        final listsData = collectionData['lists'] as List<dynamic>? ?? [];
        final allItems = <CollectionItem>[];
        final categories = <String>{};

        for (final listData in listsData) {
          final listMap = listData as Map<String, dynamic>;
          final itemsData = listMap['items'] as List<dynamic>? ?? [];

          for (final itemData in itemsData) {
            final itemMap = itemData as Map<String, dynamic>?;
            if (itemMap == null) continue;

            final itemId = itemMap['id'] as String?;
            final itemTitle = itemMap['title'] as String?;
            if (itemId == null ||
                itemId.isEmpty ||
                itemTitle == null ||
                itemTitle.isEmpty) {
              continue; // Skip invalid items
            }

            // Parse image using ImageUtils
            final imageUrl = ImageUtils.getItemImageUrl(itemMap);

            // API uses 'url' for item link
            final itemUrl =
                itemMap['url'] as String? ?? itemMap['link'] as String? ?? '';

            final category = itemMap['category'] as String? ?? 'Shopping';
            categories.add(category);

            allItems.add(
              CollectionItem(
                id: itemId,
                title: itemTitle,
                price: itemMap['price'] != null
                    ? (itemMap['price'] as num).toDouble()
                    : null,
                link: itemUrl,
                imageUrl: imageUrl,
                category: category,
                hasNote: itemMap['hasNote'] as bool? ??
                    (itemMap['note'] != null &&
                        (itemMap['note'] as String).isNotEmpty),
                shareLink: itemMap['shareLink'] as String?,
              ),
            );
          }
        }

        final collectionId = collectionData['id'] as String?;
        if (collectionId == null || collectionId.isEmpty) {
          throw const HttpException('Collection ID is missing in response.');
        }

        return CollectionDetail(
          id: collectionId,
          name: collectionData['name'] as String? ??
              collectionData['title'] as String? ??
              'Collection',
          categories: categories.toList()..sort(),
          items: allItems,
        );
      } else if (response.statusCode == 404) {
        throw const HttpException('Collection not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          // Retry the request with new token
          return await fetchCollectionDetail(collectionId: collectionId);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to fetch collection: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error fetching collection: ${e}');
    }
  }
}
