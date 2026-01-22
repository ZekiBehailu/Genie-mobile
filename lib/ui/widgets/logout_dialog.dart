import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:genie_mobile/core/errors.dart';
import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/core/session_service.dart';
import 'package:genie_mobile/state/user_providers.dart';
import 'package:genie_mobile/data/services/auth_service.dart';

class LogoutDialog extends ConsumerWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          _buildDragHandle(),

          // Content
          _buildContent(context, ref),

          // Home indicator
          _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0x33121212), // rgba(18, 18, 18, 0.2)
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Icon and text section
          _buildIconAndText(),

          const SizedBox(height: 24),

          // Buttons section
          _buildButtons(context, ref),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildIconAndText() {
    return Column(
      children: [
        // Icon
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x1AE30808), // rgba(227, 8, 8, 0.1)
            borderRadius: BorderRadius.circular(100),
          ),
          child: const Icon(
            Icons.logout,
            size: 20,
            color: Color(0xFFE30808),
          ),
        ),

        const SizedBox(height: 16),

        // Title and subtitle
        const Column(
          children: [
            Text(
              'Log out?',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 28 / 24, // line-height: 28px
                color: Color(0xFF121212),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Are you sure you want to log out?',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 20 / 14, // line-height: 20px
                color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Cancel button
        _buildCancelButton(context),

        const SizedBox(height: 10),

        // Logout button
        _buildLogoutButton(context, ref),
      ],
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Navigator.of(context).pop(), // ignore: discarded_futures
          child: const Center(
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 24 / 18, // line-height: 24px
                color: Color(0xFF121212),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFE30808),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
            offset: Offset(0, 5),
            blurRadius: 15,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _handleLogout(context, ref),
          child: const Center(
            child: Text(
              'Log out',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 24 / 18, // line-height: 24px
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return SizedBox(
      width: double.infinity,
      height: 34,
      child: Center(
        child: Container(
          width: 134,
          height: 5,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    // Close the modal first
    if (context.mounted) {
      Navigator.of(context).pop();
    }

    // Show loading indicator
    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE30808)),
        ),
      ),
    );

    try {
      // Call the real logout API with timeout
      final success = await AuthService.logoutUser().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          AppLogger.w(
              '[LOGOUT_DIALOG] Logout timeout - proceeding with local logout');
          return false;
        },
      );

      if (!success) {
        AppLogger.w(
            '[LOGOUT_DIALOG] Logout API returned false - proceeding with local logout');
      }

      // Always clear state, even if API call failed
      try {
        // Clear user state
        final userNotifier = ref.read(userStateProvider.notifier);
        await userNotifier.logout();

        // Update session state
        final sessionNotifier = ref.read(sessionProvider.notifier);
        await sessionNotifier.logout();
      } catch (e, stackTrace) {
        AppLogger.e('[LOGOUT_DIALOG] Error clearing state: $e', e, stackTrace);
        // Continue anyway
      }

      // Close loading dialog - ensure it's closed
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Small delay to ensure dialog is closed
      await Future.delayed(const Duration(milliseconds: 100));

      // Navigate to login screen and clear navigation stack
      if (context.mounted) {
        NavigationService.navigateAndClear(AppRoutes.login);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Logged out successfully',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } on HttpException catch (e) {
      // Handle specific HTTP exceptions from our auth service
      AppLogger.e('[LOGOUT_DIALOG] HTTP Exception: ${e.message}', e);

      // Still clear state even on HTTP error
      try {
        final userNotifier = ref.read(userStateProvider.notifier);
        await userNotifier.logout();
        final sessionNotifier = ref.read(sessionProvider.notifier);
        await sessionNotifier.logout();
      } catch (clearError, stackTrace) {
        AppLogger.e('[LOGOUT_DIALOG] Error clearing state: $clearError',
            clearError, stackTrace);
      }

      // Close loading dialog
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Navigate to login even on error (state is cleared)
      if (context.mounted) {
        NavigationService.navigateAndClear(AppRoutes.login);
      }

      // Show warning message (not error, since we still logged out)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Logged out (${e.message})',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e, stackTrace) {
      // Handle any other exceptions
      AppLogger.e('[LOGOUT_DIALOG] Unexpected error: $e', e, stackTrace);

      // Always clear state even on error
      try {
        final userNotifier = ref.read(userStateProvider.notifier);
        await userNotifier.logout();
        final sessionNotifier = ref.read(sessionProvider.notifier);
        await sessionNotifier.logout();
      } catch (clearError, stackTrace2) {
        AppLogger.e('[LOGOUT_DIALOG] Error clearing state: $clearError',
            clearError, stackTrace2);
      }

      // Close loading dialog - ensure it's closed
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Small delay to ensure dialog is closed
      await Future.delayed(const Duration(milliseconds: 100));

      // Navigate to login even on error (state is cleared)
      if (context.mounted) {
        NavigationService.navigateAndClear(AppRoutes.login);
      }

      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Logged out (some errors occurred).',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }
}
