import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors.dart';
import '../../core/navigation_service.dart';
import '../../core/session_service.dart';
import '../../state/user_providers.dart';
import '../../data/services/auth_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/keyboard_aware_scroll_view.dart';
import '../widgets/custom_input_field.dart';
import '../widgets/google_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

                    const SizedBox(height: 20),

                    // Form section
                    _buildFormSection(),

                    const SizedBox(height: 100), // Space for bottom buttons
                  ],
                ),
              ),
            ),
          ),

          // Bottom section with buttons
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
          children: [
            const Text(
              'Log in',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 24,
                fontWeight: FontWeight.w600,
                height: 28 / 24, // line-height: 28px
                color: Color(0xFF121212),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Welcome back!',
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
        // Email field
        CustomInputField(
          label: 'Email',
          placeholder: 'Email',
          keyboardType: TextInputType.emailAddress,
          controller: _emailController,
          errorText: _emailError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Email is required';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
          onChanged: (value) {
            if (_emailError != null) {
              setState(() {
                _emailError = null;
              });
            }
          },
        ),

        const SizedBox(height: 16),

        // Password field
        CustomInputField(
          label: 'Password',
          placeholder: 'Password',
          obscureText: true,
          controller: _passwordController,
          errorText: _passwordError,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Password is required';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters';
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

        const SizedBox(height: 8),

        // Forgot password link
        GestureDetector(
          onTap: _handleForgotPassword,
          child: const Text(
            'Forgot the password?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 20 / 14,
              color: Color(0x99121212), // rgba(18, 18, 18, 0.6)
            ),
          ),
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
            // Login button
            CustomButton(
              text: 'Log in',
              onPressed: _isLoading ? null : _handleLogin,
            ),

            const SizedBox(height: 12),

            // Google button
            GoogleButton(
              onPressed: _handleGoogleLogin,
            ),

            const SizedBox(height: 16),

            // Sign up link
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Don't have an account? ",
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14,
                    color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
                  ),
                ),
                GestureDetector(
                  onTap: _handleSignup,
                  child: const Text(
                    'Sign up',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      height: 20 / 14,
                      decoration: TextDecoration.underline,
                      color: Color(0xFF121212),
                    ),
                  ),
                ),
              ],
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

  void _handleLogin() async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Clear any previous errors
    setState(() {
      _emailError = null;
      _passwordError = null;
      _isLoading = true;
    });

    // Additional validation
    if (!AuthService.isValidEmail(_emailController.text)) {
      setState(() {
        _emailError = 'Please enter a valid email address';
        _isLoading = false;
      });
      return;
    }

    try {
      print('🚀 Starting login process...');

      // Call the login API
      final response = await AuthService.loginUser(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      print('✅ Login API call successful!');
      print('📦 Response: $response');

      // Extract tokens from response
      final tokens = response['tokens'] as Map<String, dynamic>?;
      if (tokens == null) {
        throw Exception('Invalid response: missing tokens');
      }

      final sessionToken = tokens['sessionToken'] as String?;
      final refreshToken = tokens['refreshToken'] as String?;

      if (sessionToken == null || refreshToken == null) {
        throw Exception('Invalid response: missing session or refresh token');
      }

      print('🎫 Session Token received: ${sessionToken.substring(0, 20)}...');
      print('🔄 Refresh Token received: ${refreshToken.substring(0, 20)}...');

      // Save tokens securely using AuthService
      await AuthService.saveTokens(
        sessionToken: sessionToken,
        refreshToken: refreshToken,
      );

      print('💾 Tokens saved securely!');

      // Update session state
      final sessionNotifier = ref.read(sessionProvider.notifier);
      await sessionNotifier.login(
        sessionToken: sessionToken,
        refreshToken: refreshToken,
      );

      print('✅ Session state updated!');

      // Wait a bit to ensure session state is fully propagated
      await Future<void>.delayed(const Duration(milliseconds: 100));

      // Load user profile data
      final userNotifier = ref.read(userStateProvider.notifier);
      await userNotifier.loadUserProfile();

      print('✅ User profile loaded!');

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    (response['message'] as String?) ?? 'Login successful!',
                    style: const TextStyle(fontSize: 16),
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

        print('🎉 Success! Navigating to My Saves screen...');

        // Delay for smoother UX and to ensure tokens are fully saved
        await Future<void>.delayed(const Duration(milliseconds: 500));

        // Navigate to My Saves screen (main app screen) - use navigateAndClear to ensure clean stack
        if (mounted) {
          NavigationService.navigateAndClear(AppRoutes.saves);
        }
      }
    } on HttpException catch (e) {
      // Handle specific HTTP exceptions from our auth service
      print('❌ HTTP Exception: ${e.toString()}');

      if (mounted) {
        setState(() {
          // Set field-specific errors if possible
          if (e.message.toLowerCase().contains('email') ||
              e.message.toLowerCase().contains('credentials')) {
            _emailError = e.message;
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
                    'An unexpected error occurred: ${e.toString()}',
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
        print('✅ Login process completed!');
      }
    }
  }

  void _handleGoogleLogin() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google login not implemented yet'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _handleForgotPassword() {
    NavigationService.navigateTo(AppRoutes.forgotPassword);
  }

  void _handleSignup() {
    NavigationService.navigateToSignup();
  }
}
