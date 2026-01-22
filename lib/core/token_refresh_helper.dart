import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/data/services/auth_service.dart';

/// Helper class for token refresh that also updates SessionNotifier state
/// This ensures state stays in sync after token refresh
class TokenRefreshHelper {
  TokenRefreshHelper._();

  /// Refresh tokens and update SessionNotifier state
  ///
  /// This is the recommended way to refresh tokens as it ensures
  /// SessionNotifier state is updated after successful refresh
  static Future<bool> refreshTokensAndUpdateState(WidgetRef ref) async {
    try {
      final refreshed = await AuthService.refreshTokens();

      if (refreshed) {
        // Update SessionNotifier state with new tokens
        final sessionNotifier = ref.read(sessionProvider.notifier);
        await sessionNotifier.reloadSession();
        return true;
      } else {
        // Refresh failed - clear state
        final sessionNotifier = ref.read(sessionProvider.notifier);
        await sessionNotifier.logout();
        return false;
      }
    } on Exception catch (e) {
      // On error, don't clear state if it's a network/server error
      // Only clear if it's an auth error (handled in refreshTokens)
      AppLogger.e('[TOKEN_REFRESH_HELPER] Error: $e', e);
      return false;
    }
  }

  /// Refresh tokens without updating state (for use in services without ref)
  /// Callers should manually reload session if needed
  static Future<bool> refreshTokensOnly() async {
    return AuthService.refreshTokens();
  }
}
