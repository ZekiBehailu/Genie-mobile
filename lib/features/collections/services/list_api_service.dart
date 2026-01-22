import 'dart:convert';
import 'dart:io' as io;

import 'package:flutter/foundation.dart';
import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/image_utils.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:genie_mobile/features/collections/services/collection_items_service.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';
import 'package:http/http.dart' as http;

/// Real API service for Lists and List Items
class ListApiService {
  static const String _listsEndpoint = 'api/lists';
  static const String _itemsEndpoint = 'api/items';

  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  /// Fetch list items
  /// collectionId is optional - if not provided, will try to extract from list details
  static Future<ListItemsResponse> fetchListItems({
    required String listId,
    String? collectionId,
  }) async {
    debugPrint('🚀 [LIST_API] Fetching items for list: $listId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // First get list details
      final listUrl =
          Uri.parse('${AppConstants.baseUrl}/$_listsEndpoint/single/$listId');
      debugPrint('🌐 Request URL (list): $listUrl');

      final listResponse = await http.get(
        listUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      if (listResponse.statusCode != 200) {
        throw HttpException('Failed to fetch list: ${listResponse.statusCode}');
      }

      final listData = jsonDecode(listResponse.body);
      final listInfo = listData['list'] as Map<String, dynamic>? ?? listData;
      final listName = listInfo['name'] as String? ?? 'List';
      final category = listInfo['category'] as String? ?? 'Shopping';

      debugPrint('📋 [LIST_API] List info: name=$listName, category=$category');
      debugPrint('📋 [LIST_API] List data keys: ${listInfo.keys.toList()}');

      // Check if items are already in the list response
      final itemsInList = listInfo['items'] as List<dynamic>?;
      if (itemsInList != null && itemsInList.isNotEmpty) {
        debugPrint(
            '✅ [LIST_API] Found ${itemsInList.length} items in list response!',);
        debugPrint(
            '📦 [LIST_API] Using items from list response instead of separate API call',);

        final items = <CollectionItem>[];
        for (var i = 0; i < itemsInList.length; i++) {
          final itemData = itemsInList[i];
          final itemMap = itemData as Map<String, dynamic>?;

          if (itemMap == null) {
            // Skip null items silently - no logging needed for routine data issues
            continue;
          }

          final itemId = itemMap['id'] as String?;
          final itemTitle = itemMap['title'] as String?;

          if (itemId == null || itemId.isEmpty) {
            // Skip items without ID silently - no logging needed for routine data issues
            continue;
          }

          final imageUrl = ImageUtils.getItemImageUrl(itemMap);
          final itemUrl =
              itemMap['url'] as String? ?? itemMap['link'] as String? ?? '';

          items.add(
            CollectionItem(
              id: itemId,
              title: itemTitle ?? 'Untitled Item',
              price: itemMap['price'] != null
                  ? (itemMap['price'] as num).toDouble()
                  : null,
              link: itemUrl,
              imageUrl: imageUrl,
              category: itemMap['category'] as String? ?? category,
              hasNote: itemMap['hasNote'] as bool? ??
                  (itemMap['note'] != null &&
                      (itemMap['note'] as String).isNotEmpty),
              shareLink: itemMap['shareLink'] as String?,
            ),
          );
        }

        // No logging for routine parsing success - only log errors

        return ListItemsResponse(
          listId: listId,
          listName: listName,
          category: category,
          productsCount: items.length,
          items: items,
        );
      } else {
        debugPrint(
            'ℹ️ [LIST_API] No items in list response, fetching from separate endpoint...',);
      }

      // Then get items for this list
      final itemsUrl =
          Uri.parse('${AppConstants.baseUrl}/$_itemsEndpoint/list/$listId');
      debugPrint('🌐 Request URL (items): $itemsUrl');

      final itemsResponse = await http.get(
        itemsUrl,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      debugPrint(
          '📡 [LIST_API] Items Response Status Code: ${itemsResponse.statusCode}',);
      debugPrint('📄 [LIST_API] Full Response Body: ${itemsResponse.body}');
      debugPrint(
          '📏 [LIST_API] Response body length: ${itemsResponse.body.length}',);

      if (itemsResponse.statusCode == 200) {
        final dynamic responseData = jsonDecode(itemsResponse.body);
        debugPrint('✅ List items fetched successfully');
        debugPrint('📦 Response data type: ${responseData.runtimeType}');

        // Handle different response structures
        var itemsList = <dynamic>[];

        if (responseData is List) {
          // Direct list of items
          itemsList = responseData;
          debugPrint(
              '✅ Found items in direct list format (${itemsList.length} items)',);
        } else if (responseData is Map<String, dynamic>) {
          // Check for nested items
          if (responseData.containsKey('items') &&
              responseData['items'] is List) {
            itemsList = responseData['items'] as List<dynamic>;
            debugPrint(
                '✅ Found items in "items" key (${itemsList.length} items)',);
          } else if (responseData.containsKey('data') &&
              responseData['data'] is List) {
            itemsList = responseData['data'] as List<dynamic>;
            debugPrint(
                '✅ Found items in "data" key (${itemsList.length} items)',);
          } else if (responseData.containsKey('list') &&
              responseData['list'] is Map) {
            final listData = responseData['list'] as Map<String, dynamic>;
            if (listData.containsKey('items') && listData['items'] is List) {
              itemsList = listData['items'] as List<dynamic>;
              debugPrint(
                  '✅ Found items in "list.items" key (${itemsList.length} items)',);
            }
          } else {
            // Check if it's a single item
            if (responseData.containsKey('id') &&
                responseData.containsKey('title')) {
              itemsList = [responseData];
              debugPrint('✅ Found single item in response');
            } else {
              debugPrint(
                  '⚠️ [LIST_API] Unknown response structure. Keys: ${responseData.keys.toList()}',);
            }
          }
        }

        debugPrint('📋 Total items to process: ${itemsList.length}');

        if (itemsList.isEmpty) {
          debugPrint('⚠️ [LIST_API] No items found in API response!');
          debugPrint('📄 [LIST_API] Full response was: ${itemsResponse.body}');
          // Return empty list instead of throwing error
          return ListItemsResponse(
            listId: listId,
            listName: listName,
            category: category,
            productsCount: 0,
            items: [],
          );
        }

        final items = <CollectionItem>[];

        for (var i = 0; i < itemsList.length; i++) {
          final itemData = itemsList[i];
          final itemMap = itemData as Map<String, dynamic>?;

          if (itemMap == null) {
            debugPrint('⚠️ [LIST_API] Item $i is null, skipping');
            continue;
          }

          debugPrint(
              '🔍 [LIST_API] Processing item $i: ${itemMap['title'] ?? 'no title'}',);
          debugPrint('   Item keys: ${itemMap.keys.toList()}');

          final itemId = itemMap['id'] as String?;
          final itemTitle = itemMap['title'] as String?;

          if (itemId == null || itemId.isEmpty) {
            debugPrint('⚠️ [LIST_API] Item $i has no ID, skipping');
            debugPrint('   Available keys: ${itemMap.keys.toList()}');
            continue;
          }

          if (itemTitle == null || itemTitle.isEmpty) {
            debugPrint('⚠️ [LIST_API] Item $i has no title, using fallback');
            // Don't skip - use a fallback title
          }

          // Parse image using ImageUtils
          final imageUrl = ImageUtils.getItemImageUrl(itemMap);
          debugPrint(
              '   Image URL: ${imageUrl.isNotEmpty ? "${imageUrl.substring(0, imageUrl.length > 50 ? 50 : imageUrl.length)}..." : "none"}',);

          // API uses 'url' for item link
          final itemUrl =
              itemMap['url'] as String? ?? itemMap['link'] as String? ?? '';

          // Handle price - can be in 'price' field or 'additionalData.price' or 'additionalData.salePrice'
          double? price;
          if (itemMap['price'] != null) {
            price = (itemMap['price'] as num).toDouble();
            debugPrint('   💰 Price from "price" field: $price');
          } else if (itemMap['additionalData'] != null) {
            final additionalData =
                itemMap['additionalData'] as Map<String, dynamic>?;
            if (additionalData != null) {
              if (additionalData['price'] != null) {
                price = (additionalData['price'] as num).toDouble();
                debugPrint('   💰 Price from "additionalData.price": $price');
              } else if (additionalData['salePrice'] != null) {
                price = (additionalData['salePrice'] as num).toDouble();
                debugPrint(
                    '   💰 Price from "additionalData.salePrice": $price',);
              }
            }
          }

          final collectionItem = CollectionItem(
            id: itemId,
            title: itemTitle ?? 'Untitled Item',
            price: price,
            link: itemUrl,
            imageUrl: imageUrl,
            category: itemMap['category'] as String? ?? category,
            hasNote: itemMap['hasNote'] as bool? ??
                (itemMap['note'] != null &&
                    (itemMap['note'] as String).isNotEmpty),
            shareLink: itemMap['shareLink'] as String?,
          );

          items.add(collectionItem);
          debugPrint(
              '✅ [LIST_API] Added item to list: ${collectionItem.title} (ID: ${collectionItem.id})',);
          debugPrint(
              '   Item details: price=${collectionItem.price}, category=${collectionItem.category}, hasImage=${collectionItem.imageUrl.isNotEmpty}',);
        }

        debugPrint('✅ [LIST_API] Successfully parsed ${items.length} items');
        debugPrint('📦 [LIST_API] Returning ListItemsResponse with:');
        debugPrint('   - listId: $listId');
        debugPrint('   - listName: $listName');
        debugPrint('   - category: $category');
        debugPrint('   - productsCount: ${items.length}');
        debugPrint('   - items.length: ${items.length}');
        if (items.isNotEmpty) {
          debugPrint('   - First item ID: ${items.first.id}');
          debugPrint('   - First item title: ${items.first.title}');
        }

        final response = ListItemsResponse(
          listId: listId,
          listName: listName,
          category: category,
          productsCount: items.length,
          items: items,
        );

        debugPrint('✅ [LIST_API] ListItemsResponse created successfully');
        return response;
      } else if (itemsResponse.statusCode == 404) {
        throw const HttpException('List not found.');
      } else if (itemsResponse.statusCode == 401) {
        // Attempt token refresh on 401
        debugPrint(
            '⚠️ [LIST_API] 401 Unauthorized - Attempting token refresh...',);
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          debugPrint(
              '✅ [LIST_API] Token refresh successful! Retrying request...',);
          // Retry the request with new token
          return await fetchListItems(
              listId: listId, collectionId: collectionId,);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException(
            'Failed to fetch list items: ${itemsResponse.statusCode}',);
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.',);
    } on http.ClientException catch (e) {
      throw HttpException('Network error: $e');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error fetching list items: $e');
    }
  }
}
