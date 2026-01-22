/// Product Action Sheet
///
/// Displays product actions in a modal bottom sheet:
/// - Edit
/// - Share
/// - Add affiliate utms
/// - Move
/// - Delete
///
/// Implements the exact iOS-style design with:
/// - Drag handle at top
/// - Rounded top corners (16px)
/// - Dimmed background overlay
/// - White background for content area
/// - Separator between options
/// - Red styling for delete option
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:genie_mobile/features/saves/presentation/share_bottom_sheet.dart';
import 'package:genie_mobile/features/collections/services/collection_service.dart';

/// Show the product action bottom sheet
Future<void> showProductActionSheet(
  BuildContext context, {
  required CollectionItem item,
  required VoidCallback onEdit,
  required VoidCallback onAddAffiliateUtms,
  required VoidCallback onMove,
  required VoidCallback onDelete,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => ProductActionSheet(
      item: item,
      onEdit: onEdit,
      onAddAffiliateUtms: onAddAffiliateUtms,
      onMove: onMove,
      onDelete: onDelete,
    ),
  );
}

class ProductActionSheet extends StatelessWidget {
  const ProductActionSheet({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onAddAffiliateUtms,
    required this.onMove,
    required this.onDelete,
  });
  final CollectionItem item;
  final VoidCallback onEdit;
  final VoidCallback onAddAffiliateUtms;
  final VoidCallback onMove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 6),

            // Drag handle
            Center(
              child: Container(
                width: 32,
                height: 6,
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      width: 3,
                      color: const Color(0xFF121212).withOpacity(0.2),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Content area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Edit option
                  _buildActionOption(
                    icon: Icons.edit_outlined,
                    text: 'Edit',
                    textColor: const Color(0xFF000000),
                    iconColor: const Color(0xFF121212),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop(); // ignore: discarded_futures
                      onEdit();
                    },
                  ),

                  // Divider
                  _buildDivider(),

                  // Share option
                  _buildActionOption(
                    icon: Icons.share_outlined,
                    text: 'Share',
                    textColor: const Color(0xFF000000),
                    iconColor: const Color(0xFF121212),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop(); // ignore: unawaited_futures
                      // Show share bottom sheet with item shareLink
                      await showShareBottomSheet(
                        context,
                        shareLink: item.shareLink,
                        title: item.title,
                      );
                    },
                  ),

                  // Divider
                  _buildDivider(),

                  // Add affiliate utms option
                  _buildActionOption(
                    icon: Icons.add_circle_outline,
                    text: 'Add affiliate utms',
                    textColor: const Color(0xFF000000),
                    iconColor: const Color(0xFF121212),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop(); // ignore: discarded_futures
                      onAddAffiliateUtms();
                    },
                  ),

                  // Divider
                  _buildDivider(),

                  // Move option
                  _buildActionOption(
                    icon: Icons.drag_handle,
                    text: 'Move',
                    textColor: const Color(0xFF000000),
                    iconColor: const Color(0xFF121212),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop(); // ignore: discarded_futures
                      onMove();
                    },
                  ),

                  // Divider
                  _buildDivider(),

                  // Delete option
                  _buildActionOption(
                    icon: Icons.cancel_outlined,
                    text: 'Delete',
                    textColor: const Color(0xFFE30808),
                    iconColor: const Color(0xFFE30808),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop(); // ignore: discarded_futures
                      onDelete();
                    },
                  ),
                ],
              ),
            ),

            // Bottom padding for home indicator
            SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
          ],
        ),
      ),
    );
  }

  Widget _buildActionOption({
    required IconData icon,
    required String text,
    required Color textColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 24 / 16,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: double.infinity,
      height: 0.5,
      color: const Color.fromRGBO(18, 18, 18, 0.1),
    );
  }
}
