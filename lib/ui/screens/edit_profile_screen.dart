import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/models/user_model.dart';
import '../../state/user_providers.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/keyboard_aware_scroll_view.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final UserModel? currentUser;

  const EditProfileScreen({
    super.key,
    this.currentUser,
  });

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  bool _isUploadingAvatar = false;
  String? _firstNameError;
  String? _lastNameError;
  String? _usernameError;
  String? _currentAvatarKey; // Stores the avatar key

  @override
  void initState() {
    super.initState();
    // Pre-fill with current user data
    if (widget.currentUser != null) {
      _firstNameController.text = widget.currentUser!.firstName;
      _lastNameController.text = widget.currentUser!.lastName;
      _usernameController.text = widget.currentUser!.username;
      _currentAvatarKey = widget.currentUser!.avatar;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _firstNameController.text.isNotEmpty &&
        _lastNameController.text.isNotEmpty &&
        _usernameController.text.isNotEmpty &&
        _usernameController.text.length >= 3 &&
        _usernameController.text.length <= 20 &&
        RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(_usernameController.text) &&
        _firstNameError == null &&
        _lastNameError == null &&
        _usernameError == null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Drag handle
            _buildDragHandle(),

            // Main content
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: KeyboardAwareScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // Title
                        _buildTitle(),

                        const SizedBox(height: 32),

                        // Avatar section
                        _buildAvatarSection(),

                        const SizedBox(height: 32),

                        // Form fields
                        _buildFormFields(),

                        const SizedBox(height: 100), // Space for bottom button
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom section with save button
            _buildBottomSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: Container(
          width: 32,
          height: 6,
          decoration: BoxDecoration(
            color: const Color(0x33121212), // rgba(18, 18, 18, 0.2)
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Text(
      'Edit profile',
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 28 / 24, // line-height: 28px
        color: Color(0xFF121212),
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildFormFields() {
    return Column(
      children: [
        // First Name field
        CustomInputField(
          label: 'First Name',
          placeholder: 'First name',
          controller: _firstNameController,
          errorText: _firstNameError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'First name is required';
            }
            return null;
          },
          onChanged: (value) {
            if (_firstNameError != null) {
              setState(() {
                _firstNameError = null;
              });
            }
          },
        ),

        const SizedBox(height: 16),

        // Last Name field
        CustomInputField(
          label: 'Last Name',
          placeholder: 'Last name',
          controller: _lastNameController,
          errorText: _lastNameError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Last name is required';
            }
            return null;
          },
          onChanged: (value) {
            if (_lastNameError != null) {
              setState(() {
                _lastNameError = null;
              });
            }
          },
        ),

        const SizedBox(height: 16),

        // Username field
        CustomInputField(
          label: 'Username',
          placeholder: 'Username',
          controller: _usernameController,
          errorText: _usernameError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Username is required';
            }
            if (value.length < 3) {
              return 'Username must be at least 3 characters';
            }
            if (value.length > 20) {
              return 'Username must be less than 20 characters';
            }
            if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
              return 'Username must be alphanumeric (letters, numbers, underscore only)';
            }
            return null;
          },
          onChanged: (value) {
            if (_usernameError != null) {
              setState(() {
                _usernameError = null;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // Save button
          CustomButton(
            text: 'Save',
            onPressed: _isLoading || _isUploadingAvatar || !_isFormValid
                ? null
                : _handleSave,
          ),

          const SizedBox(height: 20),

          // Home indicator
          _buildHomeIndicator(),
        ],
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

  Widget _buildAvatarSection() {
    // Construct full avatar URL if we have a key
    final avatarUrl = _currentAvatarKey != null && _currentAvatarKey!.isNotEmpty
        ? 'https://api.heygenie.com/$_currentAvatarKey'
        : null;

    return Column(
      children: [
        // Avatar with camera icon overlay
        Stack(
          children: [
            // Avatar
            GestureDetector(
              onTap: _isUploadingAvatar ? null : _showImagePickerOptions,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  border: Border.all(
                    color: const Color(0xFFE0E0E0),
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: _isUploadingAvatar
                      ? _buildAvatarLoadingState()
                      : _buildAvatar(avatarUrl),
                ),
              ),
            ),

            // Camera icon overlay
            if (!_isUploadingAvatar)
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: _showImagePickerOptions,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 12),

        // "Change photo" text
        if (!_isUploadingAvatar)
          Text(
            'Tap to change photo',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ),

        if (_isUploadingAvatar)
          const Padding(
            padding: EdgeInsets.only(top: 8.0),
            child: Text(
              'Uploading...',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6C63FF),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatar(String? avatarUrl) {
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: avatarUrl,
        fit: BoxFit.cover,
        placeholder: (context, url) => _buildAvatarPlaceholder(),
        errorWidget: (context, url, error) => _buildAvatarFallback(),
      );
    } else {
      return _buildAvatarFallback();
    }
  }

  Widget _buildAvatarPlaceholder() {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade400),
        ),
      ),
    );
  }

  Widget _buildAvatarFallback() {
    // Show user initials if available
    final initials = widget.currentUser?.initials ?? '?';
    return Container(
      color: const Color(0xFF6C63FF).withOpacity(0.1),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 36,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6C63FF),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarLoadingState() {
    return Container(
      color: Colors.grey.shade100,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
        ),
      ),
    );
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),

                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                const SizedBox(height: 24),

                // Title
                const Text(
                  'Change Profile Photo',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF121212),
                  ),
                ),

                const SizedBox(height: 24),

                // Options
                ListTile(
                  leading:
                      const Icon(Icons.camera_alt, color: Color(0xFF6C63FF)),
                  title: const Text(
                    'Take Photo',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),

                ListTile(
                  leading:
                      const Icon(Icons.photo_library, color: Color(0xFF6C63FF)),
                  title: const Text(
                    'Choose from Gallery',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.close, color: Colors.grey),
                  title: const Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      print('📸 Picking image from $source...');

      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80, // Compress to 80% quality
        maxWidth: 1024, // Limit width to 1024px
        maxHeight: 1024, // Limit height to 1024px
      );

      if (pickedFile == null) {
        print('❌ No image selected');
        return;
      }

      print('✅ Image selected: ${pickedFile.path}');

      // Upload the avatar
      await _uploadAvatar(File(pickedFile.path));
    } catch (e) {
      print('❌ Error picking image: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Failed to pick image: ${e.toString()}',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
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

  Future<void> _uploadAvatar(File imageFile) async {
    setState(() {
      _isUploadingAvatar = true;
    });

    try {
      print('🚀 Starting avatar upload...');

      final userNotifier = ref.read(userStateProvider.notifier);
      final success = await userNotifier.uploadAvatar(imageFile);

      if (success) {
        // Get updated user data from provider
        final updatedUser = ref.read(currentUserProvider);
        print('✅ Avatar uploaded successfully: ${updatedUser?.avatar}');

        setState(() {
          _currentAvatarKey = updatedUser?.avatar;
          _isUploadingAvatar = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Profile photo updated.',
                      style: TextStyle(fontSize: 14),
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
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      print('❌ Upload error: $e');

      setState(() {
        _isUploadingAvatar = false;
      });

      // Get error from provider if available
      final userState = ref.read(userStateProvider);
      final errorMessage =
          userState.error ?? 'Upload failed. Please try again.';

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  void _handleSave() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Clear any previous errors
    setState(() {
      _firstNameError = null;
      _lastNameError = null;
      _usernameError = null;
      _isLoading = true;
    });

    // Close keyboard
    FocusScope.of(context).unfocus();

    // Additional validation for username
    final username = _usernameController.text.trim();
    if (username.length < 3 || username.length > 20) {
      setState(() {
        _usernameError = 'Username must be 3-20 characters';
        _isLoading = false;
      });
      return;
    }

    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
      setState(() {
        _usernameError =
            'Username must be alphanumeric (letters, numbers, underscore only)';
        _isLoading = false;
      });
      return;
    }

    try {
      print('🚀 Starting profile update...');

      // Call the update profile via provider
      final userNotifier = ref.read(userStateProvider.notifier);
      final success = await userNotifier.updateProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: username,
      );

      if (!success) {
        throw Exception('Failed to update profile');
      }

      // Get updated user from provider
      final updatedUser = ref.read(currentUserProvider);

      print('✅ Profile update successful!');

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Profile updated successfully.',
                    style: TextStyle(fontSize: 14),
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

        print('🎉 Success! Returning to profile screen with updated data...');

        // Wait a moment for user to see the success message
        await Future.delayed(const Duration(milliseconds: 500));

        // Navigate back and pass updated user data
        if (mounted) {
          Navigator.of(context).pop(updatedUser);
        }
      }
    } catch (e) {
      // Handle any exceptions
      print('❌ Update error: ${e.toString()}');

      // Get error from provider if available
      final userState = ref.read(userStateProvider);
      final errorMessage =
          userState.error ?? 'Failed to update profile. Please try again.';

      if (mounted) {
        // Set field-specific errors if possible
        if (errorMessage.toLowerCase().contains('username')) {
          setState(() {
            _usernameError = errorMessage;
          });
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    errorMessage,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('✅ Profile update process completed!');
      }
    }
  }
}
