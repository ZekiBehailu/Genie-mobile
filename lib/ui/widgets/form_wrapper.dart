import 'package:flutter/material.dart';
import 'package:genie_mobile/ui/widgets/keyboard_aware_scroll_view.dart';

/// A reusable form wrapper widget that provides consistent form layout
/// with keyboard-aware scrolling and proper padding
class FormWrapper extends StatelessWidget {
  const FormWrapper({
    super.key,
    this.formKey,
    required this.children,
    this.padding,
    this.physics,
    this.controller,
    this.showKeyboardPadding = true,
    this.bottomPadding,
  });
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final bool showKeyboardPadding;
  final double? bottomPadding;

  @override
  Widget build(BuildContext context) {
    return KeyboardAwareScrollView(
      padding: padding ?? _getDefaultPadding(context),
      physics: physics,
      controller: controller,
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  EdgeInsetsGeometry _getDefaultPadding(BuildContext context) {
    const basePadding = EdgeInsets.symmetric(horizontal: 16);

    if (showKeyboardPadding) {
      final viewInsets = MediaQuery.of(context).viewInsets;
      final keyboardHeight = viewInsets.bottom;
      final extraBottomPadding = bottomPadding ?? 24.0;

      return EdgeInsets.only(
        left: basePadding.horizontal / 2,
        right: basePadding.horizontal / 2,
        top: basePadding.vertical,
        bottom: keyboardHeight + extraBottomPadding,
      );
    }

    return basePadding;
  }
}

/// Form wrapper specifically for modal bottom sheets
class ModalFormWrapper extends StatelessWidget {
  const ModalFormWrapper({
    super.key,
    this.formKey,
    required this.children,
    this.padding,
    this.physics,
    this.controller,
  });
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final keyboardHeight = viewInsets.bottom;

    return KeyboardAwareScrollView(
      padding: padding ??
          EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: keyboardHeight + 16,
          ),
      physics: physics,
      controller: controller,
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }
}

/// Form wrapper for full-screen forms with app bar
class FullScreenFormWrapper extends StatelessWidget {
  const FullScreenFormWrapper({
    super.key,
    this.formKey,
    required this.children,
    this.padding,
    this.physics,
    this.controller,
    this.bottomPadding,
  });
  final GlobalKey<FormState>? formKey;
  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;
  final double? bottomPadding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FormWrapper(
        formKey: formKey,
        padding: padding ?? const EdgeInsets.symmetric(horizontal: 16),
        physics: physics,
        controller: controller,
        bottomPadding: bottomPadding,
        children: children,
      ),
    );
  }
}
