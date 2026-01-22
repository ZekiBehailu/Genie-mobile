import 'package:flutter/material.dart';
import 'package:genie_mobile/core/asset_helper.dart';

class GoogleButton extends StatelessWidget {
  const GoogleButton({
    super.key,
    required this.onPressed,
  });
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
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
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Google logo placeholder
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: AssetHelper.safeAssetImage(
                    'assets/google_logo.png',
                    fit: BoxFit.contain,
                    placeholderColor: const Color(0xFF4285F4),
                    placeholderText: 'G',
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // Button text
              const Text(
                'Continue with Google',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 24 / 18, // line-height: 24px
                  color: Color(0xFF121212),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
