import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'core/constants.dart';
import 'core/navigation_service.dart';
import 'core/session_service.dart';
import 'core/asset_helper.dart';
import 'data/services/auth_service.dart';
import 'state/app_providers.dart';
import 'state/user_providers.dart';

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
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Verify critical assets exist
      print('🔍 [MAIN] Verifying assets...');
      final criticalAssets = [
        'assets/genie_logo.png',
        'assets/google_logo.png',
      ];
      
      for (final asset in criticalAssets) {
        final exists = await AssetHelper.assetExists(asset);
        if (exists) {
          final bytes = await AssetHelper.loadAssetBytes(asset);
          if (bytes == null || bytes.isEmpty) {
            print('⚠️ [MAIN] Asset $asset exists but is empty!');
          } else {
            print('✅ [MAIN] Asset $asset loaded (${bytes.length} bytes)');
          }
        } else {
          print('❌ [MAIN] Asset $asset not found in bundle!');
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
          (currentState.sessionToken != null || currentState.refreshToken != null)) {
        print('🔄 [MAIN] Found tokens but session not marked as logged in - attempting restore...');
        final restored = await sessionNotifier.attemptSessionRestore();
        
        if (restored) {
          print('✅ [MAIN] Session restored - loading user profile');
          final userNotifier = ref.read(userStateProvider.notifier);
          await userNotifier.loadUserProfile();
        }
      } else if (currentState.isLoggedIn) {
        print('✅ [MAIN] Session already loaded - loading user profile');
        final userNotifier = ref.read(userStateProvider.notifier);
        await userNotifier.loadUserProfile();
      } else {
        // Check if we have refresh token but no session token - try refresh
        final refreshToken = await SessionService.refreshToken;
        if (refreshToken != null && refreshToken.isNotEmpty) {
          print('🔄 [MAIN] Found refresh token but no session - attempting refresh...');
          final refreshed = await AuthService.refreshTokens();
          if (refreshed) {
            // Reload session state after successful refresh
            await sessionNotifier.reloadSession();
            final newState = ref.read(sessionProvider);
            if (newState.isLoggedIn) {
              print('✅ [MAIN] Session restored via refresh - loading user profile');
              final userNotifier = ref.read(userStateProvider.notifier);
              await userNotifier.loadUserProfile();
            }
          } else {
            print('❌ [MAIN] Refresh failed - user needs to login');
          }
        } else {
          print('ℹ️ [MAIN] No session found - user needs to login');
        }
      }
    } catch (e) {
      print('❌ [MAIN] Error during initialization: $e');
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
