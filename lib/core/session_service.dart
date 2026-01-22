import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/data/services/auth_service.dart';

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
    // No logging needed for routine initialization
  }

  /// Check if user is logged in
  static Future<bool> get isLoggedIn async {
    try {
      final value = await _storage.read(key: _isLoggedInKey);
      return value == 'true';
    } on Exception catch (e) {
      AppLogger.e('[SESSION_SERVICE] Error checking login status: $e', e);
      return false;
    }
  }

  /// Get session token
  static Future<String?> get sessionToken async {
    try {
      return await _storage.read(key: _sessionTokenKey);
    } on Exception catch (e) {
      AppLogger.e('[SESSION_SERVICE] Error getting session token: $e', e);
      return null;
    }
  }

  /// Get refresh token
  static Future<String?> get refreshToken async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } on Exception catch (e) {
      AppLogger.e('[SESSION_SERVICE] Error getting refresh token: $e', e);
      return null;
    }
  }

  /// Save user session
  static Future<void> saveSession({
    required String sessionToken,
    required String refreshToken,
  }) async {
    try {
      await _storage.write(key: _sessionTokenKey, value: sessionToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
      await _storage.write(key: _isLoggedInKey, value: 'true');
      // No logging for routine session save - only log errors
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[SESSION_SERVICE] Error saving session: $e', e, stackTrace);
      throw Exception('Failed to save session: $e');
    }
  }

  /// Clear user session
  static Future<void> clearSession() async {
    try {
      await _storage.delete(key: _sessionTokenKey);
      await _storage.delete(key: _refreshTokenKey);
      await _storage.delete(key: _isLoggedInKey);
      // No logging for routine session clear - only log errors
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SESSION_SERVICE] Error clearing session: $e', e, stackTrace,);
      throw Exception('Failed to clear session: $e');
    }
  }

  /// Check if session is valid (token exists)
  static Future<bool> isSessionValid() async {
    try {
      final token = await sessionToken;
      return token != null && token.isNotEmpty;
    } on Exception catch (e) {
      AppLogger.e('[SESSION_SERVICE] Error validating session: $e', e);
      return false;
    }
  }

  /// Attempt to restore session or refresh tokens on app startup
  static Future<bool> restoreSession() async {
    try {
      // First check if we have a session token
      final hasSession = await isSessionValid();

      if (hasSession) {
        return true;
      }

      // No session token, try to refresh
      final refreshed = await AuthService.refreshTokens();

      if (refreshed) {
        return true;
      } else {
        AppLogger.w(
            '[SESSION_SERVICE] Token refresh failed - user needs to login',);
        return false;
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SESSION_SERVICE] Error restoring session: $e', e, stackTrace,);
      return false;
    }
  }
}

/// Session state provider
final sessionProvider =
    NotifierProvider<SessionNotifier, SessionState>(SessionNotifier.new);

/// Session state model
class SessionState {
  const SessionState({
    this.isLoggedIn = false,
    this.sessionToken,
    this.refreshToken,
    this.isLoading = false,
    this.error,
  });
  final bool isLoggedIn;
  final String? sessionToken;
  final String? refreshToken;
  final bool isLoading;
  final String? error;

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
class SessionNotifier extends Notifier<SessionState> {
  @override
  SessionState build() {
    unawaited(_loadSession());
    return const SessionState();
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

      // No logging for routine session load - only log errors
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SESSION_NOTIFIER] Error loading session: $e', e, stackTrace,);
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

      AppLogger.i('[SESSION_NOTIFIER] User logged in'); // Critical event - keep
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[SESSION_NOTIFIER] Login error: $e', e, stackTrace);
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

      AppLogger.i(
          '[SESSION_NOTIFIER] User logged out',); // Critical event - keep
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[SESSION_NOTIFIER] Logout error: $e', e, stackTrace);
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
      // No logging for routine reload - only log errors
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SESSION_NOTIFIER] Error reloading session: $e', e, stackTrace,);
      // Don't update state on error, keep current state
    }
  }

  /// Attempt to restore session with token refresh if needed
  Future<bool> attemptSessionRestore() async {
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
        // No logging for successful restore - only log failures
        return true;
      } else {
        // Session could not be restored
        state = const SessionState();
        AppLogger.w(
            '[SESSION_NOTIFIER] Session restore failed - user needs to login',);
        return false;
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e(
          '[SESSION_NOTIFIER] Error during session restore: $e', e, stackTrace,);

      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      return false;
    }
  }
}
