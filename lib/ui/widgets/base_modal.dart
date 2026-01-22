import 'package:flutter/material.dart';
import 'package:genie_mobile/core/theme.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';

/// Base modal bottom sheet widget for consistent styling across all modals
class BaseModal extends StatelessWidget {
  const BaseModal({
    super.key,
    required this.child,
    this.height,
    this.showDragHandle = true,
    this.showHomeIndicator = true,
    this.isScrollable = false,
    this.padding,
  });
  final Widget child;
  final double? height;
  final bool showDragHandle;
  final bool showHomeIndicator;
  final bool isScrollable;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final keyboardHeight = viewInsets.bottom;

    return Container(
      height: height != null
          ? (height! + keyboardHeight).clamp(height!, double.infinity)
          : null,
      constraints: height == null
          ? BoxConstraints(
              maxHeight:
                  MediaQuery.of(context).size.height * 0.9 + keyboardHeight,
            )
          : null,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radiusLG), // 16px
          topRight: Radius.circular(AppTheme.radiusLG), // 16px
        ),
      ),
      child: Column(
        mainAxisSize: height == null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (showDragHandle) _buildDragHandle(),
          if (isScrollable)
            Expanded(
              child: KeyboardAwareScrollView(
                padding: padding,
                child: child,
              ),
            )
          else
            Expanded(child: child),
          if (showHomeIndicator) _buildHomeIndicator(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      child: Center(
        child: Container(
          width: 28,
          height: 3,
          decoration: BoxDecoration(
            color: const Color(0x33121212), // rgba(18, 18, 18, 0.2)
            borderRadius: BorderRadius.circular(AppTheme.radiusFull), // 100px
          ),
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
            borderRadius: BorderRadius.circular(AppTheme.radiusFull), // 100px
          ),
        ),
      ),
    );
  }
}

/// Helper function to show modal bottom sheet with consistent styling
Future<T?> showAppModalBottomSheet<T>({
  required BuildContext context,
  required Widget child,
  double? height,
  bool showDragHandle = true,
  bool showHomeIndicator = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => BaseModal(
      height: height,
      showDragHandle: showDragHandle,
      showHomeIndicator: showHomeIndicator,
      child: child,
    ),
  );
}
