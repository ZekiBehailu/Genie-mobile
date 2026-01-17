/// Collection Action Sheet
///
/// Displays collection actions in a modal bottom sheet:
/// - Edit collection
/// - Delete collection
///
/// Implements the exact Figma design with:
/// - Drag handle at top
/// - Rounded top corners (16px)
/// - Dimmed background overlay
/// - Light gray background for content area (#F8F7FC)
/// - Separator between options
/// - Red styling for delete option

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Show the collection action bottom sheet
Future<void> showCollectionActionSheet(
  BuildContext context, {
  required Future<void> Function() onEdit,
  required Future<void> Function() onDelete,
}) async {
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => CollectionActionSheet(
      onEdit: onEdit,
      onDelete: onDelete,
    ),
  );
}

class CollectionActionSheet extends StatelessWidget {
  final Future<void> Function() onEdit;
  final Future<void> Function() onDelete;

  const CollectionActionSheet({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 186,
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
            
            // Content area with light gray background
            Container(
              width: 343,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.fromLTRB(12, 12, 11, 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F7FC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Edit collection option
                  _buildActionOption(
                    icon: Icons.edit_outlined,
                    text: 'Edit collection',
                    textColor: const Color(0xFF000000),
                    iconColor: const Color(0xFF121212),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                      await onEdit();
                    },
                  ),
                  
                  // Divider
                  Container(
                    width: 321,
                    height: 0.5,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: const Color.fromRGBO(18, 18, 18, 0.1),
                  ),
                  
                  // Delete option
                  _buildActionOption(
                    icon: Icons.cancel_outlined,
                    text: 'Delete',
                    textColor: const Color(0xFFE30808),
                    iconColor: const Color(0xFFE30808),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                      _showDeleteConfirmation(context);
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
    required Future<void> Function() onTap,
  }) {
    return GestureDetector(
      onTap: () async {
        await onTap();
      },
      child: Container(
        width: 321,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: iconColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  height: 24 / 16, // line-height: 24px
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text(
            'Delete Collection?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF121212),
            ),
          ),
          content: const Text(
            'Are you sure you want to permanently delete this collection?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF121212),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF121212),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                HapticFeedback.mediumImpact();
                try {
                  await onDelete();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Collection deleted successfully'),
                        backgroundColor: Color(0xFF7D54E3),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete collection: ${e.toString()}'),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                }
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE30808),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

