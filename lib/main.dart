import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/core/constants.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/core/asset_helper.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:genie_mobile/state/app_providers.dart';
import 'package:genie_mobile/state/user_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize session service
  await SessionService.init();

  runApp(
    const ProviderScope(
      child: GenieApp(),
    ),
  );
}

class GenieApp extends ConsumerStatefulWidget {
  const GenieApp({super.key});

  @override
  ConsumerState<GenieApp> createState() => _GenieAppState();
}

class _GenieAppState extends ConsumerState<GenieApp> {
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    // Check session on app startup before showing UI
    unawaited(_initializeApp());
  }

  Future<void> _initializeApp() async {
    try {
      // Verify critical assets exist
      final criticalAssets = [
        'assets/genie_logo.png',
        'assets/google_logo.png',
      ];

      for (final asset in criticalAssets) {
        final exists = await AssetHelper.assetExists(asset);
        if (exists) {
          final bytes = await AssetHelper.loadAssetBytes(asset);
          if (bytes == null || bytes.isEmpty) {
            AppLogger.w('[MAIN] Asset $asset exists but is empty!');
          }
          // No logging for successful asset load - only log errors/warnings
        } else {
          AppLogger.e('[MAIN] Asset $asset not found in bundle!');
        }
      }

      // Wait for session to load from storage
      final sessionNotifier = ref.read(sessionProvider.notifier);

      // Wait a bit for the initial session load from constructor
      // The SessionNotifier constructor calls _loadSession() asynchronously
      await Future<void>.delayed(const Duration(milliseconds: 200));

      // Check current session state
      final currentState = ref.read(sessionProvider);

      // If we have tokens but session says not logged in, try to restore
      if (!currentState.isLoggedIn &&
          (currentState.sessionToken != null ||
              currentState.refreshToken != null)) {
        final restored = await sessionNotifier.attemptSessionRestore();

        if (restored) {
          final userNotifier = ref.read(userStateProvider.notifier);
          await userNotifier.loadUserProfile();
        }
        // No logging for routine session restore - only log errors
      } else if (currentState.isLoggedIn) {
        final userNotifier = ref.read(userStateProvider.notifier);
        await userNotifier.loadUserProfile();
        // No logging for routine profile load - only log errors
      } else {
        // Check if we have refresh token but no session token - try refresh
        final refreshToken = await SessionService.refreshToken;
        if (refreshToken != null && refreshToken.isNotEmpty) {
          final refreshed = await AuthService.refreshTokens();
          if (refreshed) {
            // Reload session state after successful refresh
            await sessionNotifier.reloadSession();
            final newState = ref.read(sessionProvider);
            if (newState.isLoggedIn) {
              final userNotifier = ref.read(userStateProvider.notifier);
              await userNotifier.loadUserProfile();
            }
            // No logging for successful refresh - only log failures
          } else {
            AppLogger.w('[MAIN] Refresh failed - user needs to login');
          }
        }
        // No logging for routine "no session" case - only log errors
      }
    } on Exception catch (e, stackTrace) {
      AppLogger.e('[MAIN] Error during initialization: $e', e, stackTrace);
    } finally {
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final sessionState = ref.watch(sessionProvider);

    // Show loading screen while checking session
    if (_isInitializing || sessionState.isLoading) {
      return MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    // Navigate to correct screen based on session state after initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navigator = NavigationService.navigatorKey.currentState;
      if (navigator != null) {
        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (sessionState.isLoggedIn) {
          // User is logged in - navigate to saves if not already there
          if (currentRoute != AppRoutes.saves &&
              currentRoute != AppRoutes.home &&
              currentRoute != '/') {
            NavigationService.navigateAndClear(AppRoutes.saves);
          }
        } else {
          // User is not logged in - navigate to welcome if not already there
          if (currentRoute != AppRoutes.welcome &&
              currentRoute != AppRoutes.login &&
              currentRoute != '/') {
            NavigationService.navigateAndClear(AppRoutes.welcome);
          }
        }
      }
    });

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      navigatorKey: NavigationService.navigatorKey,
      onGenerateRoute: AppRouter.generateRoute,
      initialRoute:
          sessionState.isLoggedIn ? AppRoutes.saves : AppRoutes.welcome,
    );
  }
}
