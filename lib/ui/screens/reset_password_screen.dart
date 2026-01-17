import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/navigation_service.dart';
import '../../data/services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/keyboard_aware_scroll_view.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final String? resetToken;

  const ResetPasswordScreen({
    super.key,
    this.resetToken,
  });

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _tokenController = TextEditingController();

  bool _isLoading = false;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _tokenError;

  @override
  void initState() {
    super.initState();
    // If token passed as argument, use it
    if (widget.resetToken != null && widget.resetToken!.isNotEmpty) {
      _tokenController.text = widget.resetToken!;
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _tokenController.text.isNotEmpty &&
        _passwordController.text == _confirmPasswordController.text &&
        _passwordController.text.length >= 8;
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Reset Password',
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
              'Enter a new password to secure your account.',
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
        // Token field (visible if no token provided)
        if (widget.resetToken == null || widget.resetToken!.isEmpty)
          Column(
            children: [
              CustomInputField(
                label: 'Reset Token',
                placeholder: 'Enter token from email',
                controller: _tokenController,
                errorText: _tokenError,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Reset token is required';
                  }
                  return null;
                },
                onChanged: (value) {
                  if (_tokenError != null) {
                    setState(() {
                      _tokenError = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),

        // Password field
        CustomInputField(
          label: 'New Password',
          placeholder: 'Enter new password',
          obscureText: true,
          controller: _passwordController,
          errorText: _passwordError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            }
            if (value.length < 8) {
              return 'Password must be at least 8 characters';
            }
            // Check for uppercase
            if (!value.contains(RegExp(r'[A-Z]'))) {
              return 'Must contain at least one uppercase letter';
            }
            // Check for lowercase
            if (!value.contains(RegExp(r'[a-z]'))) {
              return 'Must contain at least one lowercase letter';
            }
            // Check for number
            if (!value.contains(RegExp(r'[0-9]'))) {
              return 'Must contain at least one number';
            }
            // Check for special character
            if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
              return 'Must contain at least one special character';
            }
            return null;
          },
          onChanged: (value) {
            if (_passwordError != null) {
              setState(() {
                _passwordError = null;
              });
            }
          },
        ),

        const SizedBox(height: 16),

        // Confirm Password field
        CustomInputField(
          label: 'Confirm New Password',
          placeholder: 'Re-enter new password',
          obscureText: true,
          controller: _confirmPasswordController,
          errorText: _confirmPasswordError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please confirm your password';
            }
            if (value != _passwordController.text) {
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
            // Reset button
            CustomButton(
              text: 'Reset Password',
              onPressed:
                  _isLoading || !_isFormValid ? null : _handleResetPassword,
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

  void _handleResetPassword() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Clear any previous errors
    setState(() {
      _passwordError = null;
      _confirmPasswordError = null;
      _tokenError = null;
      _isLoading = true;
    });

    // Additional validation
    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _confirmPasswordError = 'Passwords do not match';
        _isLoading = false;
      });
      return;
    }

    // Validate password strength
    final passwordError =
        AuthService.validatePassword(_passwordController.text);
    if (passwordError != null) {
      setState(() {
        _passwordError = passwordError;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(passwordError),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    try {
      print('🚀 Starting password reset process...');

      // Call the reset password API
      final success = await AuthService.resetPassword(
        token: _tokenController.text.trim(),
        newPassword: _passwordController.text,
      );

      if (!success) {
        throw Exception('Password reset failed');
      }

      print('✅ Password reset successful!');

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
                    'Password updated successfully. You can now log in.',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        print('🎉 Success! Navigating to login screen in 2 seconds...');

        // Wait 2 seconds for user to see the message
        await Future.delayed(const Duration(seconds: 2));

        // Navigate to login screen and clear navigation stack
        if (mounted) {
          NavigationService.navigateAndClear(AppRoutes.login);
        }
      }
    } on HttpException catch (e) {
      // Handle specific HTTP exceptions from our auth service
      print('❌ HTTP Exception: ${e.toString()}');

      if (mounted) {
        setState(() {
          // Set field-specific errors if possible
          if (e.message.toLowerCase().contains('token')) {
            _tokenError = e.message;
          }
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    e.message,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      // Handle any other exceptions
      print('❌ Unexpected error: ${e.toString()}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Invalid or expired token. Please request again.',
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
        print('✅ Password reset process completed!');
      }
    }
  }
}
