// Optional: go_router template for future migration
// Current Navigator-based routing works great - this is for future enhancement

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/ui/screens/welcome_screen.dart';
import 'package:genie_mobile/ui/screens/login_screen.dart';
import 'package:genie_mobile/ui/screens/signup_screen.dart';
import 'package:genie_mobile/ui/screens/forgot_password_screen.dart';
import 'package:genie_mobile/ui/screens/reset_password_screen.dart';
import 'package:genie_mobile/ui/screens/home_screen.dart';
import 'package:genie_mobile/ui/screens/settings_profile_screen.dart';
import 'package:genie_mobile/ui/screens/edit_profile_screen.dart';
import 'package:genie_mobile/data/models/user_model.dart';
import 'package:genie_mobile/core/session_service.dart';

/// Router configuration with auth guards
///
/// To use: Replace MaterialApp with MaterialApp.router in main.dart
final goRouterProvider = Provider<GoRouter>((ref) {
  final sessionState = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/',

    // Redirect logic based on auth state
    redirect: (context, state) {
      final isAuthenticated = sessionState.sessionToken != null;
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      // If not authenticated and trying to access protected route
      if (!isAuthenticated && !isAuthRoute && state.matchedLocation != '/') {
        return '/auth/login';
      }

      // If authenticated and on auth route, go to My Saves
      if (isAuthenticated && isAuthRoute) {
        return '/saves';
      }

      return null; // No redirect needed
    },

    routes: [
      // Welcome/Landing
      GoRoute(
        path: '/',
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),

      // Auth routes
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/auth/reset-password',
        name: 'reset-password',
        builder: (context, state) {
          final token = state.uri.queryParameters['token'] ?? '';
          return ResetPasswordScreen(resetToken: token);
        },
      ),

      // Protected routes
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const SettingsProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: 'edit-profile',
            builder: (context, state) {
              final currentUser = state.extra as UserModel?;
              return EditProfileScreen(currentUser: currentUser);
            },
          ),
        ],
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.matchedLocation}'),
      ),
    ),
  );
});

/// Usage in main.dart:
///
/// ```dart
/// class MyApp extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final router = ref.watch(goRouterProvider);
///
///     return MaterialApp.router(
///       routerConfig: router,
///       theme: AppTheme.lightTheme,
///     );
///   }
/// }
/// ```

/// Navigation examples:
/// ```dart
/// // Go to route
/// context.go('/auth/login');
/// context.goNamed('profile');
///
/// // Push route
/// context.push('/profile/edit');
///
/// // With parameters
/// context.goNamed('reset-password', queryParameters: {'token': token});
///
/// // With extra data
/// context.push('/profile/edit', extra: currentUser);
///
/// // Go back
/// context.pop();
/// ```

/// Current Navigation (Works Great!):
/// ```dart
/// Navigator.push(context, MaterialPageRoute(...));
/// Navigator.pop(context);
/// Navigator.pushReplacement(context, ...);
///
/// // No need to change - keep using this!
/// ```
