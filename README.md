# Genie Mobile App

A modern Flutter e-commerce/collection management mobile application with Riverpod 3.x state management, comprehensive code quality improvements, and responsive design.

> **Last Updated**: January 17, 2026

---

## 📱 Project Overview

Genie Mobile App is a feature-rich Flutter application for managing collections, products, and lists with modern best practices including:

- ✅ **Production-Ready Code Quality** (85% complete improvement phase)
- ✅ **Riverpod 3.x State Management** - Modern, performant reactive programming
- ✅ **Structured Logging** - AppLogger with multiple levels (no production debug logs)
- ✅ **Comprehensive Theme System** - Global colors, typography, and spacing
- ✅ **Type-Safe API Layer** - Dio with error handling and logging
- ✅ **Secure Storage** - SharedPreferences & Flutter Secure Storage
- ✅ **Image Caching & Loading** - Optimized image handling
- ✅ **Environment Configuration** - Flutter Dotenv for multiple environments
- ✅ **Error Tracking** - Sentry integration for crash reporting
- ✅ **Clean Architecture** - Organized folder structure with separation of concerns

---

## 🛠️ System Requirements

| Component | Version | Status |
|-----------|---------|--------|
| **Flutter SDK** | ≥3.1.4, <4.0.0 | ✅ Required |
| **Dart SDK** | ≥3.1.4, <4.0.0 | ✅ Required |
| **Android** | API 21+ | ✅ Supported |
| **iOS** | 11.0+ | ✅ Supported |
| **macOS** | 10.14+ | ✅ Supported |
| **Windows** | Windows 7+ | ✅ Supported |

### Verify Installation

```bash
# Check Flutter version
flutter --version

# Check Dart version
dart --version

# Verify environment setup
flutter doctor -v
```

---

## 📦 Key Dependencies & Versions

### State Management
```yaml
flutter_riverpod: ^3.2.0      # ⭐ Upgraded from 2.x to 3.x (January 2026)
hooks_riverpod: ^3.2.0        # Riverpod hooks integration
```

**Major Update**: Riverpod was migrated from 2.4.9 to 3.2.0 to use modern reactive patterns and improved performance.

### HTTP Client & Networking
```yaml
dio: ^5.4.0                   # HTTP client with interceptors
http: ^1.1.0                  # Fallback HTTP client
http_parser: ^4.0.2           # Multipart file upload support
pretty_dio_logger: ^1.3.1     # Request/response logging
```

### Storage & Preferences
```yaml
shared_preferences: ^2.2.2           # User preferences
flutter_secure_storage: ^10.0.0      # Secure credential storage
```

### Image Handling
```yaml
image_picker: ^1.1.0                 # Camera & gallery picker
cached_network_image: ^3.3.0         # Network image caching
```

### Utilities & Tools
```yaml
freezed_annotation: ^2.4.4           # Code generation for models
json_annotation: ^4.8.1              # JSON serialization
share_plus: ^12.0.1                  # Share functionality
url_launcher: ^6.2.2                 # URL launching
logger: ^2.0.0                       # Structured logging (replaces print)
flutter_dotenv: ^6.0.0               # Environment variables
sentry_flutter: ^9.10.0              # Crash reporting & error tracking
```

### Routing & Navigation
```yaml
go_router: ^17.0.1                   # Modern declarative routing
```

### Dev Dependencies
```yaml
build_runner: ^2.5.4                 # Code generation runner
freezed: ^2.5.8                      # Model generation
json_serializable: ^6.9.5            # JSON serialization
very_good_analysis: ^10.0.0          # Comprehensive linting (very_good_analysis)
mocktail: ^1.0.1                     # Testing mocks
```

---

## 🚀 Getting Started

### 1. Clone Repository

```bash
git clone https://github.com/yourusername/genie-app.git
cd genie-app-master
```

### 2. Install Dependencies

```bash
# Get all Flutter packages
flutter pub get

# Run code generation (if needed)
flutter pub run build_runner build
```

### 3. Configure Environment (Optional)

Create a `.env` file in the project root:

```env
# API Configuration
API_BASE_URL=https://api.example.com
API_TIMEOUT=30000

# Feature Flags
ENABLE_CRASH_REPORTING=true
ENABLE_ANALYTICS=true

# Sentry DSN for crash reporting
SENTRY_DSN=https://your-sentry-dsn@sentry.io/project-id
```

### 4. Run the Application

```bash
# Run on default device
flutter run

# Run in release mode (faster, better performance)
flutter run --release

# Run on specific device
flutter run -d <device-id>

# List available devices
flutter devices
```

---

## 📁 Project Structure

```
lib/
├── main.dart                           # App entry point with Riverpod setup
├── core/                               # Core utilities and constants
│   ├── theme.dart                     # Global theme (colors, typography, spacing)
│   ├── constants.dart                 # App-wide constants
│   ├── logger.dart                    # Structured AppLogger (replaces print)
│   ├── asset_helper.dart              # Asset image loading helpers
│   └── placeholder_image.dart         # Custom placeholder image provider
├── data/                               # Data layer
│   ├── models/                        # Data models (with Freezed)
│   ├── services/                      # API & business logic services
│   └── repositories/                  # Data repositories
├── state/                              # Riverpod state management
│   ├── providers.dart                 # Global app providers
│   └── [feature]_providers.dart       # Feature-specific providers
├── features/                           # Feature-specific modules
│   ├── collections/                   # Collection management
│   ├── products/                      # Product management
│   ├── lists/                         # List management
│   ├── saves/                         # Saved items
│   └── links/                         # Link management
└── ui/                                 # User interface layer
    ├── screens/                       # Full-page widgets
    ├── widgets/                       # Reusable UI components
    └── styles/                        # UI constants and styles
```

---

## 🎨 Theme System

The app includes a comprehensive theme system accessible via `AppTheme`:

### Colors
```dart
// Primary & Secondary
AppTheme.primaryColor      // Main brand color
AppTheme.secondaryColor    // Secondary brand color

// Semantic Colors
AppTheme.successColor      // Success state
AppTheme.warningColor      // Warning state
AppTheme.errorColor        // Error state

// Neutral
AppTheme.textPrimary       // Main text color
AppTheme.textSecondary     // Secondary text color
AppTheme.grey100 - grey900 // Grey scale palette
```

### Typography
```dart
// Text Styles
AppTheme.displayStyle      // Large display text
AppTheme.headlineStyle     // Headlines
AppTheme.titleStyle        // Section titles
AppTheme.bodyStyle         // Body text
AppTheme.captionStyle      // Small captions

// Font
AppTheme.fontFamily        // Primary font (Inter)
AppTheme.fontSizeBody      // 14px
AppTheme.fontSizeHeadline  // 18px
```

### Spacing & Layout
```dart
// Border Radius
AppTheme.radiusSM          // 4px
AppTheme.radiusMD          // 8px
AppTheme.radiusLG          // 16px

// Elevation & Shadows
AppTheme.elevationLow      // Subtle shadow
AppTheme.elevationMedium   // Medium shadow
AppTheme.elevationHigh     // Strong shadow
```

---

## 🏗️ Architecture

### Riverpod State Management

The app uses **Riverpod 3.x** for state management with the following patterns:

#### Simple Provider
```dart
final userProvider = StateProvider<User?>((ref) => null);
```

#### Future Provider (Async Data)
```dart
final userDataProvider = FutureProvider<User>((ref) async {
  return await fetchUser();
});
```

#### State Notifier
```dart
class UserNotifier extends StateNotifier<User> {
  UserNotifier() : super(User.empty());
  
  void updateUser(User user) => state = user;
}

final userNotifierProvider = StateNotifierProvider<UserNotifier, User>(
  (ref) => UserNotifier(),
);
```

### API Service Layer

The app uses **Dio** for HTTP requests with comprehensive error handling:

```dart
// GET request
final response = await ApiService.get('/users/123');

// POST request with body
final response = await ApiService.post('/users', data: {
  'name': 'John Doe',
  'email': 'john@example.com',
});

// Error handling
try {
  await ApiService.get('/endpoint');
} on SocketException catch (e) {
  AppLogger.e('Network error', e);
} on FormatException catch (e) {
  AppLogger.e('Format error', e);
} on Exception catch (e) {
  AppLogger.e('Unexpected error', e);
}
```

### Logging

The app uses structured logging via **AppLogger** (replaces print statements):

```dart
import 'package:genie_mobile/core/logger.dart';

// Debug (only in debug mode)
AppLogger.d('Debug message');

// Info
AppLogger.i('User logged in');

// Warning
AppLogger.w('Cache miss for user data');

// Error
AppLogger.e('Failed to load data', exception, stackTrace);
```

---

## 🔍 Code Quality

### Status: 85% Complete
- ✅ **734 print() → AppLogger** (Replaced all debug logging)
- ✅ **27 BuildContext async gaps** (Fixed with context.mounted checks)
- ✅ **103 discarded futures** (Fixed with unawaited())
- ✅ **240 catch clauses** (Added specific exception types)
- ✅ **50 deprecated APIs** (Migrated to modern alternatives)
- ✅ **~80/102 const instances** (78% complete)
- ⏳ **128 no-op expressions** (Pending)
- ⏳ **361 line length issues** (Pending)
- ⏳ **623 documentation instances** (Pending)

### Run Analysis

```bash
# Static analysis
flutter analyze

# Format code
dart format lib/

# Run tests
flutter test

# Code generation (if needed)
flutter pub run build_runner build
```

### Linting Rules

The project uses `very_good_analysis` which enforces strict linting rules for code quality.

**Documentation**: See `documents/` folder for detailed analysis reports:
- `CODE_QUALITY_REPORT.md` - Complete quality analysis
- `CODE_QUALITY_ACTION_PLAN.md` - Improvement tracking
- `LAYOUT_ISSUES.md` - UI/layout analysis

---

## 🎯 Development Workflow

### Building Features

1. **Create Feature Folder** in `lib/features/`
2. **Add Providers** in `state/` folder
3. **Create Models** in `data/models/`
4. **Build Screens** in `ui/screens/`
5. **Add Widgets** in `ui/widgets/`

### Code Generation

When using Freezed models or code generation:

```bash
# Build generated files
flutter pub run build_runner build

# Watch for changes
flutter pub run build_runner watch
```

### Hot Reload & Testing

```bash
# Run with hot reload
flutter run

# Hot reload shortcut: Press 'r' in terminal
# Full restart: Press 'R' in terminal

# Run tests
flutter test

# Run specific test file
flutter test test/unit/logger_test.dart
```

---

## 📲 Deployment

### Build Android APK

```bash
# Debug APK
flutter build apk --debug

# Release APK (optimized)
flutter build apk --release

# Split APK by architecture
flutter build apk --split-per-abi --release
```

### Build iOS App

```bash
# Debug IPA
flutter build ios --debug

# Release IPA
flutter build ios --release
```

### Build Web

```bash
flutter build web --release
```

---

## 🐛 Troubleshooting

### Issues & Solutions

#### "Flutter version not compatible"
```bash
# Upgrade Flutter to required version
flutter upgrade

# Check version
flutter --version
```

#### "Packages not found"
```bash
# Clean and reinstall
flutter clean
flutter pub get
```

#### "Build cache issues"
```bash
# Clean build
flutter clean
rm -rf .dart_tool
flutter pub get
```

#### "Code generation not working"
```bash
# Rebuild generated files
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## 📚 Resources

### Documentation
- [Flutter Official Docs](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Dio Documentation](https://pub.dev/packages/dio)
- [Material Design 3](https://m3.material.io)

### Project Documentation
- `documents/README.md` - Project documentation index
- `documents/CODE_QUALITY_REPORT.md` - Detailed code quality analysis
- `documents/LAYOUT_ISSUES.md` - UI/layout improvements needed
- `documents/TIME_TRACKING.md` - Development time log

### Useful Commands

```bash
# Check Flutter setup
flutter doctor -v

# List devices
flutter devices

# Clean build
flutter clean

# Get latest packages
flutter pub upgrade

# Run tests with coverage
flutter test --coverage

# Analyze code
flutter analyze --no-fatal-infos
```

---

## 👥 Team & Development

### Environment
- **IDE**: Android Studio / VS Code with Flutter extensions
- **Source Control**: Git
- **Code Style**: Dart formatting via `dart format`

### Development Setup
1. Install Flutter SDK (≥3.1.4)
2. Run `flutter pub get`
3. Run `flutter pub run build_runner build` (if needed)
4. Start coding!

### Code Style Guide
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)
- Use `very_good_analysis` for linting
- Format code with `dart format`
- Write meaningful commit messages

---

## 📝 Version History

### Current Version: 1.0.0
- ✅ Modern Riverpod 3.x state management
- ✅ Production-grade code quality improvements
- ✅ Structured logging system
- ✅ Comprehensive theme system
- ✅ Error tracking with Sentry

### Recent Updates (January 2026)
- 🔄 Code quality improvements (Phase 1-3)
- 🔄 Deprecation migrations
- 🔄 Async safety improvements
- 🔄 Layout analysis & optimization planning

---

## 📞 Support & Questions

For issues, questions, or contributions:
1. Check existing issues/PRs
2. Review documentation in `documents/` folder
3. Check code comments and inline documentation
4. Reach out to the development team

---

## 📄 License

This project is licensed under the MIT License - see LICENSE file for details.

---

**Happy coding! 🚀**

*For detailed development guides and analysis reports, see the `documents/` folder.*
