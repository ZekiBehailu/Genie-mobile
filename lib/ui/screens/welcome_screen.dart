import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:genie_mobile/core/asset_helper.dart';
import 'package:genie_mobile/core/navigation_service.dart';
import 'package:genie_mobile/ui/widgets/custom_button.dart';
import 'package:genie_mobile/ui/widgets/product_grid.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Purple blur background
          _buildBlurBackground(),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Status bar area
                const SizedBox(height: 20),

                // Product grid
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Product grid
                        const ProductGrid(),

                        const SizedBox(height: 20),

                        // Branding section
                        _buildBrandingSection(),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),

                // Buttons section
                _buildButtonsSection(),

                // Home indicator
                _buildHomeIndicator(),
              ],
            ),
          ),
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
          top: -58,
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

  Widget _buildBrandingSection() {
    return SizedBox(
      width: 255,
      child: Column(
        children: [
          // Logo image
          Container(
            width: 195,
            height: 51,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AssetHelper.safeAssetImage(
                'assets/genie_logo.png',
                fit: BoxFit.contain,
                placeholderColor: const Color(0xFF7D54E3),
                placeholderText: 'GENIE',
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Welcome text
          const Text(
            'Welcome to Genie!',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.w600,
              height: 28 / 24, // line-height: 28px
              color: Color(0xFF121212),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildButtonsSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: const Column(
        children: [
          // Sign up button
          CustomButton(
            text: 'Sign up',
            onPressed: NavigationService.navigateToSignup,
          ),

          SizedBox(height: 10),

          // Log in button
          CustomButton.secondary(
            text: 'Log in',
            onPressed: NavigationService.navigateToLogin,
          ),

          SizedBox(height: 20),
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
}
