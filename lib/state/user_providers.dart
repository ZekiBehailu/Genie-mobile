import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors.dart';
import '../data/models/user_model.dart';
import '../data/services/user_service.dart';
import '../data/services/auth_service.dart';

/// User state model with comprehensive state management
class UserState {
  final UserModel? user;
  final bool isLoading;
  final bool isAuthenticated;
  final String? error;

  const UserState({
    this.user,
    this.isLoading = false,
    this.isAuthenticated = false,
    this.error,
  });

  UserState copyWith({
    UserModel? user,
    bool? isLoading,
    bool? isAuthenticated,
    String? error,
    bool clearError = false,
  }) {
    return UserState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserState &&
        other.user == user &&
        other.isLoading == isLoading &&
        other.isAuthenticated == isAuthenticated &&
        other.error == error;
  }

  @override
  int get hashCode {
    return user.hashCode ^
        isLoading.hashCode ^
        isAuthenticated.hashCode ^
        error.hashCode;
  }
}

/// User state notifier with all user-related operations
class UserStateNotifier extends StateNotifier<UserState> {
  UserStateNotifier() : super(const UserState());

  /// Load current user profile
  Future<void> loadUserProfile() async {
    print('🔄 [USER_PROVIDER] Loading user profile...');
    state = state.copyWith(isLoading: true);

    try {
      final user = await UserService.getCurrentUser();

      if (user == null) {
        print('❌ [USER_PROVIDER] No user data - session invalid');
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          user: null,
        );
        return;
      }

      print('✅ [USER_PROVIDER] User profile loaded: ${user.fullName}');
      state = state.copyWith(
        user: user,
        isAuthenticated: true,
        isLoading: false,
        clearError: true,
      );
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load profile: ${e.toString()}',
      );
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String username,
  }) async {
    print('🔄 [USER_PROVIDER] Updating profile...');
    state = state.copyWith(isLoading: true);

    try {
      final updatedUser = await UserService.updateUserProfile(
        firstName: firstName,
        lastName: lastName,
        username: username,
      );

      if (updatedUser == null) {
        throw const HttpException('Failed to update profile');
      }

      print('✅ [USER_PROVIDER] Profile updated: ${updatedUser.fullName}');
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update profile: ${e.toString()}',
      );
      return false;
    }
  }

  /// Upload user avatar
  Future<bool> uploadAvatar(File imageFile) async {
    print('🔄 [USER_PROVIDER] Uploading avatar...');
    state = state.copyWith(isLoading: true);

    try {
      final avatarKey = await UserService.uploadAvatar(imageFile);

      if (avatarKey == null) {
        throw const HttpException('Failed to upload avatar');
      }

      print('✅ [USER_PROVIDER] Avatar uploaded: $avatarKey');

      // Update user with new avatar key
      final updatedUser = state.user?.copyWith(avatar: avatarKey);
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        clearError: true,
      );

      // Reload full user profile to get latest data
      await loadUserProfile();
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to upload avatar: ${e.toString()}',
      );
      return false;
    }
  }

  /// Add new address
  Future<bool> addAddress({
    required String title,
    required String address,
    required String additionalInfo,
    required String zipCode,
    required String city,
    required String state,
    required String country,
    required bool isDefault,
  }) async {
    print('🔄 [USER_PROVIDER] Adding address...');
    this.state = this.state.copyWith(isLoading: true);

    try {
      final updatedUser = await UserService.addUserAddress(
        title: title,
        address: address,
        additionalInfo: additionalInfo,
        zipCode: zipCode,
        city: city,
        state: state,
        country: country,
        isDefault: isDefault,
      );

      if (updatedUser == null) {
        throw const HttpException('Failed to add address');
      }

      print(
          '✅ [USER_PROVIDER] Address added. Total addresses: ${updatedUser.addresses.length}');
      this.state = this.state.copyWith(
            user: updatedUser,
            isLoading: false,
            clearError: true,
          );
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      this.state = this.state.copyWith(
            isLoading: false,
            error: e.message,
          );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      this.state = this.state.copyWith(
            isLoading: false,
            error: 'Failed to add address: ${e.toString()}',
          );
      return false;
    }
  }

  /// Update existing address
  Future<bool> updateAddress({
    required String addressId,
    required String title,
    required String address,
    required String additionalInfo,
    required String zipCode,
    required String city,
    required String state,
    required String country,
    required bool isDefault,
  }) async {
    print('🔄 [USER_PROVIDER] Updating address...');
    this.state = this.state.copyWith(isLoading: true);

    try {
      final updatedUser = await UserService.updateUserAddress(
        addressId: addressId,
        title: title,
        address: address,
        additionalInfo: additionalInfo,
        zipCode: zipCode,
        city: city,
        state: state,
        country: country,
        isDefault: isDefault,
      );

      if (updatedUser == null) {
        throw const HttpException('Failed to update address');
      }

      print('✅ [USER_PROVIDER] Address updated successfully');
      this.state = this.state.copyWith(
            user: updatedUser,
            isLoading: false,
            clearError: true,
          );
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      this.state = this.state.copyWith(
            isLoading: false,
            error: e.message,
          );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      this.state = this.state.copyWith(
            isLoading: false,
            error: 'Failed to update address: ${e.toString()}',
          );
      return false;
    }
  }

  /// Delete address
  Future<bool> deleteAddress(String addressId) async {
    print('🔄 [USER_PROVIDER] Deleting address...');
    state = state.copyWith(isLoading: true);

    try {
      final updatedUser = await UserService.deleteUserAddress(addressId);

      if (updatedUser == null) {
        throw const HttpException('Failed to delete address');
      }

      print(
          '✅ [USER_PROVIDER] Address deleted. Remaining addresses: ${updatedUser.addresses.length}');
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to delete address: ${e.toString()}',
      );
      return false;
    }
  }

  /// Set address as default
  Future<bool> setDefaultAddress(String addressId) async {
    print('🔄 [USER_PROVIDER] Setting default address...');
    state = state.copyWith(isLoading: true);

    try {
      final updatedUser = await UserService.setDefaultAddress(addressId);

      if (updatedUser == null) {
        throw const HttpException('Failed to set default address');
      }

      print('✅ [USER_PROVIDER] Default address set successfully');
      state = state.copyWith(
        user: updatedUser,
        isLoading: false,
        clearError: true,
      );
      return true;
    } on HttpException catch (e) {
      print('❌ [USER_PROVIDER] HTTP Error: ${e.message}');
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      print('❌ [USER_PROVIDER] Unexpected error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to set default address: ${e.toString()}',
      );
      return false;
    }
  }

  /// Clear user state and logout
  Future<void> logout() async {
    print('🔄 [USER_PROVIDER] Logging out...');
    state = state.copyWith(isLoading: true);

    try {
      await AuthService.logoutUser();
      print('✅ [USER_PROVIDER] Logout successful');

      // Clear all state
      state = const UserState();
    } catch (e) {
      print('❌ [USER_PROVIDER] Logout error (clearing state anyway): $e');
      // Still clear state even if API call fails
      state = const UserState();
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Set user from login/signup
  void setUser(UserModel user) {
    print('✅ [USER_PROVIDER] Setting user: ${user.fullName}');
    state = state.copyWith(
      user: user,
      isAuthenticated: true,
      clearError: true,
    );
  }
}

/// User state provider
final userStateProvider =
    StateNotifierProvider<UserStateNotifier, UserState>((ref) {
  return UserStateNotifier();
});

/// Current user provider
final currentUserProvider = Provider<UserModel?>((ref) {
  return ref.watch(userStateProvider).user;
});

/// Authentication status provider
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(userStateProvider).isAuthenticated;
});

/// User addresses provider
final userAddressesProvider = Provider<List<Address>>((ref) {
  return ref.watch(userStateProvider).user?.addresses ?? [];
});

/// Default address provider
final defaultAddressProvider = Provider<Address?>((ref) {
  final addresses = ref.watch(userAddressesProvider);
  try {
    return addresses.firstWhere((addr) => addr.isDefault);
  } catch (e) {
    return null;
  }
});
