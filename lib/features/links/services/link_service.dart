import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/features/links/models/link_model.dart';
import 'package:genie_mobile/features/products/services/product_service.dart';

/// Link service for handling link-related API calls
class LinkService {
  // Note: Links are created as items using /api/items/create
  // This endpoint handles metadata extraction automatically

  /// Get session token for authenticated requests
  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  /// Extract metadata from a URL
  /// Note: The API extracts metadata automatically when creating items
  /// This method is kept for preview purposes but metadata will be extracted by the API
  static Future<LinkMetadata> extractMetadata(String url) async {
    // Metadata extraction is handled by the API when creating items
    // For preview, we can return basic metadata from URL
    try {
      final uri = Uri.parse(url);
      return LinkMetadata(
        title: uri.host.replaceFirst('www.', ''),
      );
    } on Exception catch (e, stackTrace) {
      AppLogger.w('[LINK_SERVICE] Error parsing URL: $e', e, stackTrace);
      return const LinkMetadata();
    }
  }

  /// Add a new link to a collection
  static Future<Map<String, dynamic>> addLink({
    required String url,
    required String collectionId,
    required String listId,
    String? title,
    String? description,
    String? imageUrl,
    String? category,
  }) async {
    try {
      final token = await _getSessionToken();
      if (token == null) {
        throw const HttpException('Not authenticated. Please login again.');
      }

      // Use /api/items/create which automatically extracts metadata from the URL
      // The API handles scraping and metadata extraction
      final product = await ProductService.addProduct(
        collectionId: collectionId,
        listId: listId,
        title: title ?? _extractTitleFromUrl(url),
        link: url,
        imageUrl: imageUrl,
        category: category,
        description: description,
      );
      // No logging for routine link addition - only log errors

      return {
        'success': true,
        'product': product,
        'collectionId': collectionId,
        'listId': listId,
      };
    } on HttpException {
      rethrow;
    } on Exception catch (e) {
      throw HttpException('Error adding link: ${e}');
    }
  }

  /// Get link suggestions (recent links or similar links)
  /// Note: This feature may not be available in the API
  /// Returns empty list if not available
  static Future<List<LinkModel>> getSuggestions({String? query}) async {
    // Link suggestions endpoint may not exist in the API
    // Return empty list for now
    // TODO: Implement if API provides suggestions endpoint
    return [];
  }

  /// Extract a simple title from URL
  static String _extractTitleFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final host = uri.host;
      if (host.startsWith('www.')) {
        return host.substring(4);
      }
      return host;
    } on Exception catch (e) {
      return 'New Link';
    }
  }
}
