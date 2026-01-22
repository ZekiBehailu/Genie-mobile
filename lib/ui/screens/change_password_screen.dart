import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:genie_mobile/ui/widgets/custom_button.dart';
import 'package:genie_mobile/ui/widgets/custom_input_field.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  String? _newPasswordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _newPasswordController.text.length >= 8 &&
        _newPasswordController.text == _confirmPasswordController.text &&
        _newPasswordError == null &&
        _confirmPasswordError == null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Background blur effect
          _buildBlurBackground(),

          // Main content
          SafeArea(
            child: KeyboardAwareScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),

                    // Header section
                    _buildHeaderSection(),

                    const SizedBox(height: 40),

                    // Form section
                    _buildFormSection(),

                    const SizedBox(height: 100), // Space for bottom button
                  ],
                ),
              ),
            ),
          ),

          // Bottom section with button
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildBlurBackground() {
    return Stack(
      children: [
        // Purple blur circle
        Positioned(
          left: -76,
          top: -142,
          child: Container(
            width: 526,
            height: 196,
            decoration: BoxDecoration(
              color: const Color(0xFF7D54E3),
              borderRadius: BorderRadius.circular(263), // 526/2
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
        ),

        // Overlay layer
        Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0x9CF8F7FC), // rgba(248, 247, 252, 0.6)
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Back button
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            width: 24,
            height: 24,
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

        const SizedBox(height: 12),

        // Title and subtitle
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter a new password',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 28 / 24, // line-height: 28px
                color: Color(0xFF121212),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please enter your new password',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                height: 20 / 14, // line-height: 20px
                color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormSection() {
    return Column(
      children: [
        // New password field
        CustomInputField(
          label: 'New password',
          placeholder: 'New password',
          obscureText: true,
          controller: _newPasswordController,
          errorText: _newPasswordError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'New password is required';
            }
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            return null;
          },
          onChanged: (value) {
            if (_newPasswordError != null) {
              setState(() {
                _newPasswordError = null;
              });
            }
            // Also validate confirm password when new password changes
            _validateConfirmPassword();
          },
        ),

        const SizedBox(height: 16),

        // Confirm password field
        CustomInputField(
          label: 'Confirm new password',
          placeholder: 'Confirm new password',
          obscureText: true,
          controller: _confirmPasswordController,
          errorText: _confirmPasswordError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _newPasswordController.text) {
              return 'Passwords do not match';
            }
            return null;
          },
          onChanged: (value) {
            if (_confirmPasswordError != null) {
              setState(() {
                _confirmPasswordError = null;
              });
            }
            _validateConfirmPassword();
          },
        ),
      ],
    );
  }

  Widget _buildBottomSection() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Column(
          children: [
            // Create button
            CustomButton(
              text: 'Create',
              onPressed:
                  _isLoading || !_isFormValid ? null : _handleCreatePassword,
            ),

            const SizedBox(height: 20),

            // Home indicator
            _buildHomeIndicator(),
          ],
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

  void _validateConfirmPassword() {
    if (_confirmPasswordController.text.isNotEmpty &&
        _newPasswordController.text.isNotEmpty &&
        _confirmPasswordController.text != _newPasswordController.text) {
      setState(() {
        _confirmPasswordError = 'Passwords do not match';
      });
    } else if (_confirmPasswordError == 'Passwords do not match') {
      setState(() {
        _confirmPasswordError = null;
      });
    }
  }

  Future<void> _handleCreatePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Additional validation
    if (_newPasswordController.text.length < 8) {
      setState(() {
        _newPasswordError = 'Password must be at least 8 characters';
      });
      return;
    }

    if (_newPasswordController.text != _confirmPasswordController.text) {
      setState(() {
        _confirmPasswordError = 'Passwords do not match';
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simulate API call with 2s delay
      await Future.delayed(const Duration(seconds: 2));

      // Mock successful password change
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password successfully changed'),
            backgroundColor: Colors.green,
          ),
        );

        // Navigate back to login screen
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to change password: ${e}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
