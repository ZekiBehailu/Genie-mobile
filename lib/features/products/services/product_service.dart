import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants.dart';
import '../../../core/errors.dart';
import '../../../core/image_utils.dart';
import '../../../core/session_service.dart';
import '../../../data/services/auth_service.dart';
import '../../collections/services/collection_service.dart';

/// Product service for handling product CRUD operations
class ProductService {
  static const String _productsEndpoint = 'api/items';

  /// Get session token for authenticated requests
  static Future<String?> _getSessionToken() async {
    return await SessionService.sessionToken;
  }

  /// Get product details by ID
  static Future<CollectionItem> getProductDetails(String productId) async {
    print('🚀 [PRODUCT_SERVICE] Fetching product details for: $productId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/single/$productId');
      print('🌐 Request URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ Product details fetched successfully');
        
        // Handle API response structure - may be nested
        final itemData = data['item'] as Map<String, dynamic>? ?? data;
        
        final itemId = itemData['id'] as String?;
        final itemTitle = itemData['title'] as String?;
        if (itemId == null || itemId.isEmpty) {
          throw const HttpException('Product ID is missing in response.');
        }
        if (itemTitle == null || itemTitle.isEmpty) {
          throw const HttpException('Product title is missing in response.');
        }
        
        // Parse image using ImageUtils helper
        final imageUrl = ImageUtils.getItemImageUrl(itemData);
        
        // API uses 'url' for item link, fallback to 'link'
        final itemUrl = itemData['url'] as String? ?? itemData['link'] as String? ?? '';
        
        return CollectionItem(
          id: itemId,
          title: itemTitle,
          price: itemData['price'] != null ? (itemData['price'] as num).toDouble() : null,
          link: itemUrl,
          imageUrl: imageUrl,
          category: itemData['category'] as String? ?? 'Shopping',
          hasNote: itemData['hasNote'] as bool? ?? (itemData['note'] != null && (itemData['note'] as String).isNotEmpty),
          shareLink: itemData['shareLink'] as String?,
        );
      } else if (response.statusCode == 404) {
        throw const HttpException('Product not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          return await getProductDetails(productId);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to fetch product: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error fetching product: ${e.toString()}');
    }
  }

  /// Create/add a new product to a collection
  static Future<CollectionItem> addProduct({
    required String collectionId,
    required String listId,
    required String title,
    required String link,
    String? imageUrl,
    double? price,
    String? category,
    String? description,
  }) async {
    print('🚀 [PRODUCT_SERVICE] Adding product to collection: $collectionId');
    print('📋 [PRODUCT_SERVICE] Input parameters:');
    print('   - collectionId: $collectionId');
    print('   - listId: $listId');
    print('   - title: $title');
    print('   - link: $link');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // Validate listId
      if (listId.trim().isEmpty) {
        throw const HttpException('List ID cannot be empty.');
      }

      // Validate and normalize URL
      final trimmedLink = link.trim();
      if (trimmedLink.isEmpty) {
        throw const HttpException('URL cannot be empty.');
      }

      // Ensure URL has a scheme
      String normalizedUrl = trimmedLink;
      if (!normalizedUrl.contains('://')) {
        normalizedUrl = 'https://$normalizedUrl';
        print('🔧 [PRODUCT_SERVICE] Added https:// scheme to URL: $normalizedUrl');
      }

      // Validate URL format
      final uri = Uri.tryParse(normalizedUrl);
      if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
        throw const HttpException('Invalid URL format. Please provide a valid URL.');
      }

      // Use /api/items/create which handles scraping automatically
      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/create');
      print('🌐 Request URL: $url');

      // API expects 'url' not 'link', and does automatic scraping
      // The API scrapes metadata from the URL, so we should send minimal data
      // Only listId and url are required - API extracts title, image, etc. from URL
      final requestBody = <String, dynamic>{
        'listId': listId.trim(),
        'url': normalizedUrl, // API expects 'url' field, not 'link'
      };

      // IMPORTANT: When API does scraping, it may reject optional fields
      // Only include optional fields if they are explicitly provided AND different from what API would extract
      // For now, let's try with minimal fields first - API will extract everything from URL
      
      // Note: Some APIs reject fields they don't expect, so we're being conservative
      // If user provides title, we can try including it, but API might ignore it during scraping
      // if (title.trim().isNotEmpty && title.trim().length > 3) {
      //   requestBody['title'] = title.trim();
      // }
      
      // Don't send imageUrl - API extracts it from URL
      // Don't send price - API extracts it from URL  
      // Don't send category - API determines it
      // Don't send description - API extracts it from URL

      print('📦 Request Body: ${jsonEncode(requestBody)}');
      print('🔍 Request details:');
      print('   - listId: ${listId.trim()}');
      print('   - url: $normalizedUrl');
      print('   - title provided: ${title.isNotEmpty ? title : "(none - API will extract)"}');
      print('   - Fields being sent: ${requestBody.keys.join(", ")}');
      print('   - Request body size: ${jsonEncode(requestBody).length} bytes');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Product added successfully');
        
        Map<String, dynamic> data;
        try {
          data = jsonDecode(response.body) as Map<String, dynamic>;
        } catch (e) {
          print('❌ [PRODUCT_SERVICE] Failed to parse response JSON: $e');
          throw const HttpException('Invalid response format from server.');
        }
        
        // Handle API response structure - may be nested
        final itemData = data['item'] as Map<String, dynamic>? ?? 
                       data['data'] as Map<String, dynamic>? ?? 
                       data;
        
        print('📦 Parsed item data keys: ${itemData.keys.toList()}');
        
        final itemId = itemData['id'] as String?;
        final itemTitle = itemData['title'] as String?;
        
        if (itemId == null || itemId.isEmpty) {
          print('❌ [PRODUCT_SERVICE] Missing product ID in response');
          print('   Available keys: ${itemData.keys.toList()}');
          throw const HttpException('Product ID is missing in response. Unable to fetch product data.');
        }
        if (itemTitle == null || itemTitle.isEmpty) {
          print('❌ [PRODUCT_SERVICE] Missing product title in response');
          print('   Available keys: ${itemData.keys.toList()}');
          throw const HttpException('Product title is missing in response. Unable to fetch product data.');
        }
        
        // Parse image using ImageUtils helper
        final imageUrl = ImageUtils.getItemImageUrl(itemData);
        
        // API uses 'url' for item link
        final itemUrl = itemData['url'] as String? ?? itemData['link'] as String? ?? '';

        return CollectionItem(
          id: itemId,
          title: itemTitle,
          price: itemData['price'] != null ? (itemData['price'] as num).toDouble() : null,
          link: itemUrl,
          imageUrl: imageUrl,
          category: itemData['category'] as String? ?? 'Shopping',
          hasNote: itemData['hasNote'] as bool? ?? (itemData['note'] != null && (itemData['note'] as String).isNotEmpty),
          shareLink: itemData['shareLink'] as String?,
        );
      } else if (response.statusCode == 400) {
        // Try to extract error message from response
        String errorMessage = 'Invalid product data. Please check your input.';
        try {
          final errorData = jsonDecode(response.body);
          print('🔍 [PRODUCT_SERVICE] Full error response: $errorData');
          
          if (errorData is Map<String, dynamic>) {
            // Check for message array (validation errors)
            if (errorData['message'] is List) {
              final messages = errorData['message'] as List;
              if (messages.isNotEmpty) {
                errorMessage = messages.join(', ');
                print('📋 [PRODUCT_SERVICE] Validation errors: $messages');
              }
            } else {
              // Check for string message
              final message = errorData['message'] as String? ?? 
                            errorData['error'] as String? ??
                            errorData['msg'] as String?;
              if (message != null && message.isNotEmpty) {
                errorMessage = message;
              }
            }
            
            // Log all error fields for debugging
            print('🔍 [PRODUCT_SERVICE] Error data keys: ${errorData.keys.toList()}');
            errorData.forEach((key, value) {
              print('   - $key: $value');
            });
          }
        } catch (e) {
          print('⚠️ [PRODUCT_SERVICE] Could not parse error response: $e');
          print('⚠️ [PRODUCT_SERVICE] Raw response body: ${response.body}');
        }
        print('❌ [PRODUCT_SERVICE] 400 Bad Request: $errorMessage');
        throw HttpException(errorMessage);
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          return await addProduct(
            collectionId: collectionId,
            listId: listId,
            title: title,
            link: link,
            imageUrl: imageUrl,
            price: price,
            category: category,
            description: description,
          );
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        // Try to extract error message from response
        String errorMessage = 'Failed to add product: ${response.statusCode}';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map<String, dynamic>) {
            final message = errorData['message'] as String? ?? 
                          errorData['error'] as String? ??
                          errorData['msg'] as String?;
            if (message != null && message.isNotEmpty) {
              errorMessage = message;
            }
          }
        } catch (e) {
          print('⚠️ Could not parse error response: $e');
        }
        print('❌ [PRODUCT_SERVICE] Error ${response.statusCode}: $errorMessage');
        throw HttpException(errorMessage);
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error adding product: ${e.toString()}');
    }
  }

  /// Update/edit a product
  static Future<CollectionItem> updateProduct({
    required String productId,
    String? title,
    String? link,
    String? imageUrl,
    double? price,
    String? category,
    String? description,
  }) async {
    print('🚀 [PRODUCT_SERVICE] Updating product: $productId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/update/$productId');
      print('🌐 Request URL: $url');

      final requestBody = <String, dynamic>{};
      
      // API only accepts 'title' for item updates
      // All other fields are rejected:
      // - url: "property url should not exist"
      // - imageUrl: API extracts it from existing item
      // - price: API extracts it from existing item
      // - category: API determines it
      // - description: API extracts it from existing item
      
      if (title != null && title.trim().isNotEmpty) {
        requestBody['title'] = title.trim();
      }
      
      // Note: The API rejects url, imageUrl, price, category, and description fields
      // These are managed by the API and cannot be updated directly

      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.patch(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
        print('✅ Product updated successfully');
        
        // Handle API response structure - may be nested
        final itemData = data['item'] as Map<String, dynamic>? ?? data;
        
        final itemId = itemData['id'] as String?;
        final itemTitle = itemData['title'] as String?;
        if (itemId == null || itemId.isEmpty) {
          throw const HttpException('Product ID is missing in response.');
        }
        if (itemTitle == null || itemTitle.isEmpty) {
          throw const HttpException('Product title is missing in response.');
        }
        
        final itemLink = itemData['link'] as String? ?? itemData['url'] as String? ?? '';

        return CollectionItem(
          id: itemId,
          title: itemTitle,
          price: itemData['price'] != null ? (itemData['price'] as num).toDouble() : null,
          link: itemLink,
          imageUrl: ImageUtils.getItemImageUrl(itemData),
          category: itemData['category'] as String? ?? 'Shopping',
          hasNote: itemData['hasNote'] as bool? ?? itemData['note'] != null && (itemData['note'] as String).isNotEmpty,
        );
      } else if (response.statusCode == 400) {
        final errorMessage = ApiErrorParser.parseErrorMessage(
          response.body,
          fallback: ApiErrorParser.getDefaultMessage(400),
        );
        if (kDebugMode) {
          print('❌ [PRODUCT_SERVICE] 400 Bad Request: $errorMessage');
          print('📄 [PRODUCT_SERVICE] Full error response: ${response.body}');
        }
        throw HttpException(errorMessage);
      } else if (response.statusCode == 404) {
        throw const HttpException('Product not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          return await updateProduct(
            productId: productId,
            title: title,
            link: link,
            imageUrl: imageUrl,
            price: price,
            category: category,
            description: description,
          );
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to update product: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error updating product: ${e.toString()}');
    }
  }

  /// Delete a product
  static Future<void> deleteProduct(String productId) async {
    print('🚀 [PRODUCT_SERVICE] Deleting product: $productId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/delete/$productId');
      print('🌐 Request URL: $url');

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Product deleted successfully');
      } else if (response.statusCode == 404) {
        throw const HttpException('Product not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          await deleteProduct(productId);
          return;
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to delete product: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } catch (e) {
      throw HttpException('Error deleting product: ${e.toString()}');
    }
  }

  /// Move a product to another collection/list
  static Future<void> moveProduct({
    required String productId,
    required String targetCollectionId,
    required String targetListId,
  }) async {
    print('🚀 [PRODUCT_SERVICE] Moving product: $productId to collection: $targetCollectionId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/move/single/$productId/$targetListId');
      print('🌐 Request URL: $url');

      final requestBody = <String, dynamic>{};

      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: requestBody.isNotEmpty ? jsonEncode(requestBody) : null,
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 204) {
        print('✅ Product moved successfully');
      } else if (response.statusCode == 404) {
        throw const HttpException('Product or target collection not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          await moveProduct(
            productId: productId,
            targetCollectionId: targetCollectionId,
            targetListId: targetListId,
          );
          return;
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to move product: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } catch (e) {
      throw HttpException('Error moving product: ${e.toString()}');
    }
  }

  /// Add affiliate UTMs to a product
  static Future<void> addAffiliateUTMs({
    required String productId,
    required String utmSource,
    String? utmMedium,
    String? utmCampaign,
    String? utmTerm,
    String? utmContent,
  }) async {
    print('🚀 [PRODUCT_SERVICE] Adding affiliate UTMs to product: $productId');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // Use affiliate-links endpoint as per API docs: POST /api/affiliate-links/create/{itemId}
      final url = Uri.parse('${AppConstants.baseUrl}/api/affiliate-links/create/$productId');
      print('🌐 Request URL: $url');

      // API expects UTM parameters in request body
      final requestBody = {
        'utmSource': utmSource,
        if (utmMedium != null) 'utmMedium': utmMedium,
        if (utmCampaign != null) 'utmCampaign': utmCampaign,
        if (utmTerm != null) 'utmTerm': utmTerm,
        if (utmContent != null) 'utmContent': utmContent,
      };

      print('📦 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(requestBody),
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Affiliate UTMs added successfully');
      } else if (response.statusCode == 404) {
        throw const HttpException('Product not found.');
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          await addAffiliateUTMs(
            productId: productId,
            utmSource: utmSource,
            utmMedium: utmMedium,
            utmCampaign: utmCampaign,
            utmTerm: utmTerm,
            utmContent: utmContent,
          );
          return;
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to add affiliate UTMs: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } catch (e) {
      throw HttpException('Error adding affiliate UTMs: ${e.toString()}');
    }
  }

  /// Search products
  static Future<List<CollectionItem>> searchProducts({
    required String query,
    String? collectionId,
    String? category,
  }) async {
    print('🚀 [PRODUCT_SERVICE] Searching products with query: $query');

    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      final queryParams = <String, String>{
        'q': query,
        if (collectionId != null) 'collectionId': collectionId,
        if (category != null) 'category': category,
      };

      final url = Uri.parse('${AppConstants.baseUrl}/$_productsEndpoint/search').replace(
        queryParameters: queryParams,
      );
      print('🌐 Request URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body) as Map<String, dynamic>;
        // Handle different response structures
        final List<dynamic> products = data['items'] as List<dynamic>? ?? 
                                     data['products'] as List<dynamic>? ?? 
                                     (data['data'] as List<dynamic>? ?? []);
        print('✅ Found ${products.length} products');

        final List<CollectionItem> validProducts = [];
        
        for (final product in products) {
          final itemData = product as Map<String, dynamic>?;
          if (itemData == null) continue;
          
          final itemId = itemData['id'] as String?;
          final itemTitle = itemData['title'] as String?;
          if (itemId == null || itemId.isEmpty || itemTitle == null || itemTitle.isEmpty) {
            continue; // Skip invalid products
          }
          
          // Parse image using ImageUtils helper
          final imageUrl = ImageUtils.getItemImageUrl(itemData);
          
          // API uses 'url' for item link
          final itemUrl = itemData['url'] as String? ?? itemData['link'] as String? ?? '';
          
          validProducts.add(CollectionItem(
            id: itemId,
            title: itemTitle,
            price: itemData['price'] != null ? (itemData['price'] as num).toDouble() : null,
            link: itemUrl,
            imageUrl: imageUrl,
            category: itemData['category'] as String? ?? 'Shopping',
            hasNote: itemData['hasNote'] as bool? ?? (itemData['note'] != null && (itemData['note'] as String).isNotEmpty),
          ));
        }
        
        return validProducts;
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        print('⚠️ [PRODUCT_SERVICE] 401 Unauthorized - Attempting token refresh...');
        final refreshed = await AuthService.refreshTokens();
        
        if (refreshed) {
          print('✅ [PRODUCT_SERVICE] Token refresh successful! Retrying request...');
          // Retry the request with new token
          return await searchProducts(
            query: query,
            collectionId: collectionId,
            category: category,
          );
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else {
        throw HttpException('Failed to search products: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException('No internet connection. Please check your network.');
    } on http.ClientException catch (e) {
      throw HttpException('Network error: ${e.toString()}');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error searching products: ${e.toString()}');
    }
  }
}

