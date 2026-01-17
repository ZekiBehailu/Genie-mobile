import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/constants.dart';
import '../../core/navigation_service.dart';
import '../../data/models/user_model.dart';
import '../../state/app_providers.dart';
import '../../state/user_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize app state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appStateProvider.notifier).setInitialized(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final userState = ref.watch(userStateProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              NavigationService.navigateTo(AppRoutes.settings);
            },
          ),
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  themeMode == ThemeMode.dark
                      ? ThemeMode.light
                      : ThemeMode.dark;
            },
          ),
        ],
      ),
      body: _buildBody(appState, userState),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showDemoDialog();
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(AppState appState, UserState userState) {
    if (appState.isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (appState.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Error: ${appState.error}',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.read(appStateProvider.notifier).clearError();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLG),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome to ${AppConstants.appName}!',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppTheme.spacingSM),
                  Text(
                    'Your Flutter app with Riverpod state management is ready to go.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingMD),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: AppTheme.spacingSM),
                      const Text('Riverpod State Management'),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: AppTheme.spacingSM),
                      const Text('Global Theme System'),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.successColor,
                        size: 20,
                      ),
                      const SizedBox(width: AppTheme.spacingSM),
                      const Text('Organized Folder Structure'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingLG),

          // User State Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLG),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User State',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTheme.spacingMD),
                  Row(
                    children: [
                      Icon(
                        userState.isAuthenticated
                            ? Icons.person
                            : Icons.person_outline,
                        color: userState.isAuthenticated
                            ? AppTheme.primaryColor
                            : AppTheme.grey500,
                      ),
                      const SizedBox(width: AppTheme.spacingSM),
                      Text(
                        userState.isAuthenticated
                            ? 'Authenticated'
                            : 'Not Authenticated',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: userState.isAuthenticated
                                  ? AppTheme.primaryColor
                                  : AppTheme.grey600,
                            ),
                      ),
                    ],
                  ),
                  if (userState.user != null) ...[
                    const SizedBox(height: AppTheme.spacingSM),
                    Text(
                      'User: ${userState.user!.fullName}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Text(
                      'Email: ${userState.user!.email}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingLG),

          // Demo Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    _simulateLogin();
                  },
                  child: const Text('Simulate Login'),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSM),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    _simulateLogout();
                  },
                  child: const Text('Logout'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _simulateLogin() {
    final user = UserModel(
      id: '1',
      email: 'demo@genie.com',
      username: 'demouser',
      firstName: 'Demo',
      lastName: 'User',
    );

    ref.read(userStateProvider.notifier).setUser(user);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo user logged in successfully!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _simulateLogout() {
    ref.read(userStateProvider.notifier).logout();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('User logged out successfully!'),
      ),
    );
  }

  void _showDemoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demo Dialog'),
        content: const Text(
          'This is a demo dialog showing that the app is working correctly with Riverpod state management.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
