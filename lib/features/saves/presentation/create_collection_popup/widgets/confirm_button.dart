/// Confirm Button Widget
///
/// Implements the exact Figma design with:
/// - Purple background (#7D54E3)
/// - White text with proper typography
/// - Rounded corners (12px) and shadow
/// - Full width button
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConfirmButton extends StatelessWidget {
  const ConfirmButton({
    required this.label, super.key,
    this.onPressed,
    this.isEnabled = true,
  });
  final VoidCallback? onPressed;
  final bool isEnabled;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (isEnabled && onPressed != null)
          ? () {
              HapticFeedback.mediumImpact();
              onPressed!();
            }
          : null,
      child: Container(
        width: 343,
        height: 48,
        decoration: BoxDecoration(
          color: isEnabled
              ? const Color(0xFF7D54E3)
              : const Color(0xFF7D54E3).withValues(alpha:0.5),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
              offset: Offset(0, 5),
              blurRadius: 15,
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              height: 24 / 18, // line-height: 24px
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
