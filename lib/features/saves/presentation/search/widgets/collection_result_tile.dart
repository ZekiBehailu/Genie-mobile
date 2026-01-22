/// Collection Result Tile Widget
///
/// Implements the exact Figma design with:
/// - White rounded card (12px radius)
/// - Collection title on the left
/// - List count on the right
/// - Proper tap handling with InkWell
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:genie_mobile/features/saves/domain/models/collection.dart';

class CollectionResultTile extends StatelessWidget {
  const CollectionResultTile({
    super.key,
    required this.item,
    required this.onTap,
  });
  final CollectionSummary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 343,
      height: 48,
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () {
            // Add haptic feedback
            HapticFeedback.lightImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                // Collection title
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 24 / 16, // line-height: 24px
                      color: Color(0xFF121212),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                const SizedBox(width: 10),

                // List count
                Text(
                  '${item.listsCount} lists',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 20 / 14, // line-height: 20px
                    color: Color(0xCC121212), // rgba(18, 18, 18, 0.8)
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
