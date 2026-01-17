import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../data/services/auth_service.dart';

/// Production-ready session management service using FlutterSecureStorage
///
/// This service manages user authentication state securely
class SessionService {
  static const _storage = FlutterSecureStorage();

  // Storage keys
  static const String _sessionTokenKey = 'session_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _isLoggedInKey = 'is_logged_in';

  /// Initialize the session service
  static Future<void> init() async {
    // FlutterSecureStorage doesn't need initialization
    print('✅ [SESSION_SERVICE] Initialized');
  }

  /// Check if user is logged in
  static Future<bool> get isLoggedIn async {
    try {
      final value = await _storage.read(key: _isLoggedInKey);
      return value == 'true';
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error checking login status: $e');
      return false;
    }
  }

  /// Get session token
  static Future<String?> get sessionToken async {
    try {
      return await _storage.read(key: _sessionTokenKey);
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error getting session token: $e');
      return null;
    }
  }

  /// Get refresh token
  static Future<String?> get refreshToken async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error getting refresh token: $e');
      return null;
    }
  }

  /// Save user session
  static Future<void> saveSession({
    required String sessionToken,
    required String refreshToken,
  }) async {
    try {
      print('💾 [SESSION_SERVICE] Saving session...');

      await _storage.write(key: _sessionTokenKey, value: sessionToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
      await _storage.write(key: _isLoggedInKey, value: 'true');

      print('✅ [SESSION_SERVICE] Session saved successfully!');
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error saving session: $e');
      throw Exception('Failed to save session: ${e.toString()}');
    }
  }

  /// Clear user session
  static Future<void> clearSession() async {
    try {
      print('🗑️ [SESSION_SERVICE] Clearing session...');

      await _storage.delete(key: _sessionTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _isLoggedInKey);

      print('✅ [SESSION_SERVICE] Session cleared successfully!');
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error clearing session: $e');
      throw Exception('Failed to clear session: ${e.toString()}');
    }
  }

  /// Check if session is valid (token exists)
  static Future<bool> isSessionValid() async {
    try {
      final token = await sessionToken;
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error validating session: $e');
      return false;
    }
  }

  /// Attempt to restore session or refresh tokens on app startup
  static Future<bool> restoreSession() async {
    print('🔄 [SESSION_SERVICE] Attempting to restore session...');

    try {
      // First check if we have a session token
      final hasSession = await isSessionValid();

      if (hasSession) {
        print(
            '✅ [SESSION_SERVICE] Session token found - user appears to be logged in');
        return true;
      }

      // No session token, try to refresh
      print(
          '⚠️ [SESSION_SERVICE] No session token, attempting token refresh...');
      final refreshed = await AuthService.refreshTokens();

      if (refreshed) {
        print('✅ [SESSION_SERVICE] Session restored via token refresh!');
        return true;
      } else {
        print('❌ [SESSION_SERVICE] Token refresh failed - user needs to login');
        return false;
      }
    } catch (e) {
      print('❌ [SESSION_SERVICE] Error restoring session: $e');
      return false;
    }
  }
}

/// Session state provider
final sessionProvider =
    StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier();
});

/// Session state model
class SessionState {
  final bool isLoggedIn;
  final String? sessionToken;
  final String? refreshToken;
  final bool isLoading;
  final String? error;

  const SessionState({
    this.isLoggedIn = false,
    this.sessionToken,
    this.refreshToken,
    this.isLoading = false,
    this.error,
  });

  SessionState copyWith({
    bool? isLoggedIn,
    String? sessionToken,
    String? refreshToken,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return SessionState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      sessionToken: sessionToken ?? this.sessionToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Session notifier
class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier() : super(const SessionState()) {
    _loadSession();
  }

  /// Load session from storage
  Future<void> _loadSession() async {
    state = state.copyWith(isLoading: true);

    try {
      await SessionService.init();

      final isLoggedIn = await SessionService.isLoggedIn;
      final sessionToken = await SessionService.sessionToken;
      final refreshToken = await SessionService.refreshToken;

      state = state.copyWith(
        isLoggedIn: isLoggedIn,
        sessionToken: sessionToken,
        refreshToken: refreshToken,
        isLoading: false,
        clearError: true,
      );

      print('✅ [SESSION_NOTIFIER] Session loaded: isLoggedIn=$isLoggedIn');
    } catch (e) {
      print('❌ [SESSION_NOTIFIER] Error loading session: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Login user
  Future<void> login({
    required String sessionToken,
    required String refreshToken,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      await SessionService.saveSession(
        sessionToken: sessionToken,
        refreshToken: refreshToken,
      );

      state = state.copyWith(
        isLoggedIn: true,
        sessionToken: sessionToken,
        refreshToken: refreshToken,
        isLoading: false,
        clearError: true,
      );

      print('✅ [SESSION_NOTIFIER] User logged in successfully');
    } catch (e) {
      print('❌ [SESSION_NOTIFIER] Login error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Logout user
  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    try {
      await SessionService.clearSession();

      state = const SessionState();

      print('✅ [SESSION_NOTIFIER] User logged out successfully');
    } catch (e) {
      print('❌ [SESSION_NOTIFIER] Logout error: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Clear error
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Reload session from storage (useful after token refresh)
  Future<void> reloadSession() async {
    print('🔄 [SESSION_NOTIFIER] Reloading session from storage...');
    
    try {
      final isLoggedIn = await SessionService.isLoggedIn;
      final sessionToken = await SessionService.sessionToken;
      final refreshToken = await SessionService.refreshToken;

      state = state.copyWith(
        isLoggedIn: isLoggedIn,
        sessionToken: sessionToken,
        refreshToken: refreshToken,
        clearError: true,
      );

      print('✅ [SESSION_NOTIFIER] Session reloaded: isLoggedIn=$isLoggedIn');
    } catch (e) {
      print('❌ [SESSION_NOTIFIER] Error reloading session: $e');
      // Don't update state on error, keep current state
    }
  }

  /// Attempt to restore session with token refresh if needed
  Future<bool> attemptSessionRestore() async {
    print('🔄 [SESSION_NOTIFIER] Attempting session restore...');
    state = state.copyWith(isLoading: true);

    try {
      final restored = await SessionService.restoreSession();

      if (restored) {
        // Reload session data from storage
        final isLoggedIn = await SessionService.isLoggedIn;
        final sessionToken = await SessionService.sessionToken;
        final refreshToken = await SessionService.refreshToken;

        state = state.copyWith(
          isLoggedIn: isLoggedIn,
          sessionToken: sessionToken,
          refreshToken: refreshToken,
          isLoading: false,
          clearError: true,
        );

        print('✅ [SESSION_NOTIFIER] Session restored successfully');
        return true;
      } else {
        // Session could not be restored
        state = const SessionState();

        print(
            '❌ [SESSION_NOTIFIER] Session restore failed - user needs to login');
        return false;
      }
    } catch (e) {
      print('❌ [SESSION_NOTIFIER] Error during session restore: $e');

      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      return false;
    }
  }
}
