/// Global constants for the Genie Mobile app
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // App Information
  static const String appName = 'Genie Mobile';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'https://api.heygenie.com';
  static const String apiVersion = 'v1';
  static const Duration apiTimeout = Duration(seconds: 30);

  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 128;
  static const int minUsernameLength = 3;
  static const int maxUsernameLength = 50;

  // File Upload
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  static const List<String> allowedImageTypes = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
  ];
  static const List<String> allowedDocumentTypes = [
    'pdf',
    'doc',
    'docx',
    'txt',
  ];

  // Cache
  static const Duration cacheExpiry = Duration(hours: 24);
  static const int maxCacheSize = 100;
}

/// Legacy route names (moved to navigation_service.dart)
class LegacyRoutes {
  // Private constructor to prevent instantiation
  LegacyRoutes._();

  static const String splash = '/';
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String search = '/search';
  static const String details = '/details';
}

/// Error messages
class ErrorMessages {
  // Private constructor to prevent instantiation
  ErrorMessages._();

  static const String networkError =
      'Network connection error. Please check your internet connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError =
      'An unknown error occurred. Please try again.';
  static const String timeoutError = 'Request timeout. Please try again.';
  static const String unauthorizedError =
      'Unauthorized access. Please log in again.';
  static const String forbiddenError =
      "Access forbidden. You don't have permission to perform this action.";
  static const String notFoundError = 'The requested resource was not found.';
  static const String validationError =
      'Please check your input and try again.';
}

/// Success messages
class SuccessMessages {
  // Private constructor to prevent instantiation
  SuccessMessages._();

  static const String dataLoaded = 'Data loaded successfully';
  static const String dataSaved = 'Data saved successfully';
  static const String dataUpdated = 'Data updated successfully';
  static const String dataDeleted = 'Data deleted successfully';
  static const String operationCompleted = 'Operation completed successfully';
  static const String loginSuccess = 'Login successful';
  static const String logoutSuccess = 'Logout successful';
  static const String registrationSuccess = 'Registration successful';
  static const String passwordChanged = 'Password changed successfully';
  static const String profileUpdated = 'Profile updated successfully';
}
