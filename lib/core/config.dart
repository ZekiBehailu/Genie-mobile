import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:genie_mobile/core/logger.dart';

/// Environment configuration for the app
/// Supports dev, staging, and production environments
class AppConfig {
  AppConfig._();

  static bool _initialized = false;

  /// Initialize configuration from .env file
  static Future<void> init() async {
    if (_initialized) return;

    try {
      // Load .env file based on flavor/build mode
      const envFile = String.fromEnvironment(
        'ENV_FILE',
        defaultValue: '.env',
      );

      await dotenv.load();
      _initialized = true;

      if (kDebugMode) {
        AppLogger.i('[CONFIG] Environment loaded: ${AppConfig.environment}');
        AppLogger.d('[CONFIG] API Base URL: ${AppConfig.baseUrl}');
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        AppLogger.w('[CONFIG] Failed to load .env file: $e', e);
        AppLogger.w('[CONFIG] Using default configuration');
      }
      // Use defaults if .env file not found
      _initialized = true;
    }
  }

  /// Get current environment (dev, staging, production)
  static String get environment {
    if (kDebugMode) {
      return dotenv.env['ENVIRONMENT'] ?? 'dev';
    }
    return dotenv.env['ENVIRONMENT'] ?? 'production';
  }

  /// Get API base URL from environment
  static String get baseUrl {
    return dotenv.env['API_BASE_URL'] ?? 'https://api.heygenie.com';
  }

  /// Get API timeout duration
  static Duration get apiTimeout {
    final timeoutSeconds = int.tryParse(
          dotenv.env['API_TIMEOUT_SECONDS'] ?? '30',
        ) ??
        30;
    return Duration(seconds: timeoutSeconds);
  }

  /// Check if running in production
  static bool get isProduction => environment == 'production';

  /// Check if running in development
  static bool get isDevelopment => environment == 'dev';

  /// Check if running in staging
  static bool get isStaging => environment == 'staging';

  /// Get Sentry DSN (if configured)
  static String? get sentryDsn {
    final dsn = dotenv.env['SENTRY_DSN'];
    return dsn != null && dsn.isNotEmpty ? dsn : null;
  }

  /// Get analytics tracking ID (if configured)
  static String? get analyticsTrackingId {
    final id = dotenv.env['ANALYTICS_TRACKING_ID'];
    return id != null && id.isNotEmpty ? id : null;
  }

  /// Get feature flags
  static bool getFeatureFlag(String flagName, {bool defaultValue = false}) {
    final value = dotenv.env['FEATURE_$flagName'];
    if (value == null) return defaultValue;
    return value.toLowerCase() == 'true';
  }
}
