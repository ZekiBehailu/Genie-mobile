import 'package:flutter/material.dart';

/// A scrollable widget that automatically adjusts padding when keyboard appears
/// Use this instead of SingleChildScrollView in forms to prevent keyboard overlap
class KeyboardAwareScrollView extends StatelessWidget {
  const KeyboardAwareScrollView({
    super.key,
    required this.child,
    this.padding,
    this.physics,
    this.controller,
  });
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final ScrollPhysics? physics;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    final keyboardHeight = viewInsets.bottom;

    return SingleChildScrollView(
      controller: controller,
      physics: physics,
      padding: padding != null
          ? EdgeInsets.only(
              bottom: (padding! as EdgeInsets).bottom + keyboardHeight,
              top: (padding! as EdgeInsets).top,
              left: (padding! as EdgeInsets).left,
              right: (padding! as EdgeInsets).right,
            )
          : EdgeInsets.only(bottom: keyboardHeight),
      child: child,
    );
  }
}
