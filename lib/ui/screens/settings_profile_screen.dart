import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/core/logger.dart';
import 'package:genie_mobile/data/models/user_model.dart';
import 'package:genie_mobile/state/user_providers.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/ui/widgets/settings_item.dart';
import 'package:genie_mobile/ui/widgets/profile_header.dart';
import 'package:genie_mobile/ui/widgets/bottom_nav_bar.dart';
import 'package:genie_mobile/ui/widgets/logout_dialog.dart';
import 'package:genie_mobile/ui/widgets/delete_account_dialog.dart';
import 'package:genie_mobile/ui/widgets/saved_addresses_popup.dart';
import 'package:genie_mobile/ui/screens/edit_profile_screen.dart';

class SettingsProfileScreen extends ConsumerStatefulWidget {
  const SettingsProfileScreen({super.key});

  @override
  ConsumerState<SettingsProfileScreen> createState() =>
      _SettingsProfileScreenState();
}

class _SettingsProfileScreenState extends ConsumerState<SettingsProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load user profile on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserProfile();
    });
  }

  Future<void> _loadUserProfile() async {
    final userNotifier = ref.read(userStateProvider.notifier);
    await userNotifier.loadUserProfile();

    // Check if user data was loaded successfully
    final userState = ref.read(userStateProvider);
    if (userState.user == null && !userState.isLoading) {
      AppLogger.w('[SETTINGS_PROFILE] No user data - redirecting to login');
      if (mounted) {
        NavigationService.navigateAndClear(AppRoutes.login);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userStateProvider);
    final currentUser = userState.user;

    // Show error message if any
    if (userState.error != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(userState.error!),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
          // Clear error after showing
          ref.read(userStateProvider.notifier).clearError();
        }
      });
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: _loadUserProfile,
        color: const Color(0xFF7D54E3),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Main content
              Expanded(
                child: userState.isLoading && currentUser == null
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF7D54E3),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 24),

                          // Profile section
                          ProfileHeader(
                            user: currentUser,
                            onChangePhoto: _handleChangePhoto,
                          ),

                          const SizedBox(height: 24),

                          // Settings menu
                          _buildSettingsMenu(),

                          const SizedBox(height: 100), // Space for bottom nav
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(activeIndex: 2),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0x1A121212), // rgba(18, 18, 18, 0.1)
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => Navigator.of(context).pop(), // ignore: discarded_futures
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFF121212),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 16,
                color: Color(0xFF121212),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Title
          const Text(
            'Settings',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 24 / 16, // line-height: 24px
              color: Color(0xFF121212),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsMenu() {
    return Column(
      children: [
        SettingsItem(
          icon: Icons.edit,
          title: 'Edit profile',
          onTap: _handleEditProfile,
        ),
        SettingsItem(
          icon: Icons.auto_awesome,
          title: 'Chrome extension',
          onTap: _handleChromeExtension,
        ),
        SettingsItem(
          icon: Icons.location_on,
          title: 'Saved Addresses',
          onTap: _handleSavedAddresses,
        ),
        SettingsItem(
          icon: Icons.person_remove,
          title: 'Delete account',
          onTap: _handleDeleteAccount,
        ),
        SettingsItem(
          icon: Icons.logout,
          title: 'Log out',
          onTap: _handleLogout,
          showDivider: false,
        ),
      ],
    );
  }

  Future<void> _handleEditProfile() async {
    final currentUser = ref.read(currentUserProvider);

    // Navigate to edit profile and wait for result
    final updatedUser = await Navigator.of(context).push<UserModel>(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(currentUser: currentUser),
        fullscreenDialog: true,
      ),
    );

    // If user was updated, the provider already has the latest data
    if (updatedUser != null && mounted) {
      AppLogger.i('[SETTINGS_PROFILE] Profile updated successfully!');
    }
  }

  void _handleChromeExtension() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chrome extension page coming soon'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Future<void> _handleChangePhoto() async {
    // This will be implemented in the ProfileHeader widget
    // For now, show a message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please use Edit Profile to change your avatar'),
        backgroundColor: Colors.blue,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleSavedAddresses() async {
    final currentUser = ref.read(currentUserProvider);

    // Show addresses and wait for result
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SavedAddressesPopup(
        userAddresses: currentUser?.addresses ?? [],
      ),
    );

    // Reload user data after modal closes (in case addresses were modified)
    await _loadUserProfile();
  }

  void _handleDeleteAccount() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const DeleteAccountDialog(),
    );
  }

  void _handleLogout() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => const LogoutDialog(),
    );
  }
}
