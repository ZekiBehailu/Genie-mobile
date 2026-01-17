# Genie Mobile

A Flutter mobile application scaffold with Riverpod state management, organized folder structure, and global theme system.

## Features

- ✅ **Riverpod State Management** - Lightweight and performant state management
- ✅ **Global Theme System** - Comprehensive color and typography constants
- ✅ **Organized Folder Structure** - Clean separation of concerns
- ✅ **API Service Layer** - Ready-to-use HTTP client with error handling
- ✅ **User Management** - Complete user state management
- ✅ **Dark/Light Theme** - Built-in theme switching support
- ✅ **Utility Functions** - Common helper functions and validators

## Project Structure

```
lib/
├── main.dart                 # App entry point with Riverpod setup
├── core/                     # Core utilities and constants
│   ├── theme.dart           # Global theme configuration
│   ├── constants.dart       # App constants and configurations
│   └── utils.dart           # Utility functions
├── data/                     # Data layer
│   ├── models/              # Data models
│   │   └── user_model.dart
│   └── services/            # API services
│       ├── api_service.dart
│       └── user_service.dart
├── state/                    # Riverpod state management
│   ├── app_providers.dart   # Global app providers
│   └── user_providers.dart  # User-related providers
└── ui/                       # User interface
    ├── screens/             # App screens
    │   └── home_screen.dart
    └── widgets/             # Reusable widgets
```

## Getting Started

### Prerequisites

- Flutter SDK (>=3.1.4)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. Clone the repository:

   ```bash
   git clone <repository-url>
   cd genie_mobile
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Dependencies

### Main Dependencies

- `flutter_riverpod: ^2.4.9` - State management
- `http: ^1.1.0` - HTTP client for API calls

### Dev Dependencies

- `build_runner: ^2.4.7` - Code generation
- `riverpod_generator: ^2.3.9` - Riverpod code generation
- `custom_lint: ^0.6.2` - Custom linting rules
- `riverpod_lint: ^2.3.7` - Riverpod-specific linting

## Theme System

The app includes a comprehensive theme system with:

### Colors

- Primary, secondary, and surface colors
- Semantic colors (success, warning, error, info)
- Neutral grey palette (50-900)
- Dark and light theme variants

### Typography

- Display, headline, title, body, and label text styles
- Consistent font weights and line heights
- Material Design 3 typography scale

### Spacing & Layout

- Consistent spacing system (XS to XXL)
- Border radius constants
- Elevation/shadow values

## State Management

### Providers

- `themeModeProvider` - Theme switching (light/dark)
- `appStateProvider` - Global app state
- `userStateProvider` - User authentication and data

### Usage Example

```dart
// Watch a provider
final userState = ref.watch(userStateProvider);

// Read a provider
final user = ref.read(userStateProvider.notifier);

// Update state
ref.read(userStateProvider.notifier).setUser(newUser);
```

## API Service

The `ApiService` class provides:

- GET, POST, PUT, DELETE HTTP methods
- Automatic error handling
- Request timeout configuration
- Header management

### Usage Example

```dart
// GET request
final data = await ApiService.get('/users',
  headers: {'Authorization': 'Bearer $token'}
);

// POST request
final result = await ApiService.post('/users',
  body: {'name': 'John', 'email': 'john@example.com'}
);
```

## Utility Functions

The `AppUtils` class provides common utilities:

- Network connectivity checking
- Snackbar and dialog helpers
- Date/time formatting
- Input validation
- String manipulation
- Debouncing

## Development

### Code Generation

Run code generation when using Riverpod annotations:

```bash
flutter packages pub run build_runner build
```

### Linting

The project uses custom linting rules for Riverpod:

```bash
flutter analyze
```

### Testing

Run the test suite:

```bash
flutter test
```

## Customization

### Adding New Screens

1. Create screen in `lib/ui/screens/`
2. Add route in `lib/core/constants.dart`
3. Update navigation logic

### Adding New Providers

1. Create provider in `lib/state/`
2. Export in relevant files
3. Use in UI components

### Extending Theme

1. Add colors/typography to `lib/core/theme.dart`
2. Update light/dark theme configurations
3. Use in UI components

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
