/// Image utility functions for handling image URLs from API
class ImageUtils {
  ImageUtils._();

  /// Construct full image URL from API image object or direct URL
  /// 
  /// API returns image as:
  /// {
  ///   "image": {
  ///     "key": "images/abc.png",
  ///     "width": 800,
  ///     "height": 600
  ///   }
  /// }
  /// 
  /// Or direct imageUrl string
  static String getImageUrl(dynamic imageData, {String? fallbackUrl}) {
    if (imageData == null) {
      return fallbackUrl ?? '';
    }

    // If it's already a string URL, return it
    if (imageData is String) {
      return imageData;
    }

    // If it's a Map (image object from API)
    if (imageData is Map<String, dynamic>) {
      // Try 'key' first (relative path from API)
      final key = imageData['key'] as String?;
      if (key != null && key.isNotEmpty) {
        // Construct full URL - images are served from API base URL
        // If key starts with http, it's already a full URL
        if (key.startsWith('http://') || key.startsWith('https://')) {
          return key;
        }
        // Otherwise, construct from base URL
        return 'https://api.heygenie.com/$key';
      }

      // Try 'url' field
      final url = imageData['url'] as String?;
      if (url != null && url.isNotEmpty) {
        return url;
      }

      // Try 'imageUrl' field
      final imageUrl = imageData['imageUrl'] as String?;
      if (imageUrl != null && imageUrl.isNotEmpty) {
        return imageUrl;
      }
    }

    return fallbackUrl ?? '';
  }

  /// Get image URL from item data (handles both nested and flat structures)
  static String getItemImageUrl(Map<String, dynamic> itemData) {
    // Try nested image object first
    if (itemData['image'] != null) {
      final imageUrl = getImageUrl(itemData['image']);
      if (imageUrl.isNotEmpty) {
        return imageUrl;
      }
    }

    // Fallback to direct imageUrl
    return getImageUrl(itemData['imageUrl'] as String?);
  }
}

