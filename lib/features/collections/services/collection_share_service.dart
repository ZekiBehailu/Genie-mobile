import 'dart:convert';
import 'dart:io' as io;

import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:http/http.dart' as http;

/// Service for getting share links for collections
class CollectionShareService {
  static const String _collectionsEndpoint = 'api/collections';

  static Future<String?> _getSessionToken() async {
    return SessionService.sessionToken;
  }

  /// Get collection share link
  static Future<String> getShareLink(String collectionId) async {
    AppLogger.d(
        '[COLLECTION_SHARE] Getting share link for collection: $collectionId',);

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
        final collectionData =
            data['collection'] as Map<String, dynamic>? ?? data;
        final shareLink = collectionData['shareLink'] as String?;

        if (shareLink != null && shareLink.isNotEmpty) {
          return shareLink;
        }
        throw const HttpException(
            'Share link not available for this collection.',);
      } else if (response.statusCode == 401) {
        // Attempt token refresh on 401
        AppLogger.w(
            '[COLLECTION_SHARE] 401 Unauthorized - Attempting token refresh...',);
        final refreshed = await AuthService.refreshTokens();

        if (refreshed) {
          AppLogger.i(
              '[COLLECTION_SHARE] Token refresh successful! Retrying request...',);
          // Retry the request with new token
          return await getShareLink(collectionId);
        } else {
          throw const HttpException('Session expired. Please login again.');
        }
      } else if (response.statusCode == 404) {
        throw const HttpException('Collection not found.');
      } else {
        throw HttpException('Failed to get share link: ${response.statusCode}');
      }
    } on io.SocketException {
      throw const HttpException(
          'No internet connection. Please check your network.',);
    } on http.ClientException catch (e) {
      throw HttpException('Network error: $e');
    } on FormatException {
      throw const HttpException('Invalid response from server.');
    } catch (e) {
      throw HttpException('Error getting share link: $e');
    }
  }
}
