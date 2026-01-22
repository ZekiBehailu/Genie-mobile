/// Create Collection Button Widget
///
/// Implements the exact Figma design with:
/// - Purple background (#7D54E3)
/// - White circle-plus icon
/// - White text with proper typography
/// - Rounded corners (12px) and shadow
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateCollectionButton extends StatelessWidget {
  const CreateCollectionButton({
    super.key,
    required this.onTap,
  });
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Add haptic feedback
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        width: 343,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF7D54E3),
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
              offset: Offset(0, 5),
              blurRadius: 15,
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),

            // Circle-plus icon
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add,
                size: 16,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 8),

            // Button text
            const Text(
              'Create new collection',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 24 / 16, // line-height: 24px
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
