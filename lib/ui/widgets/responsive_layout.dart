import 'package:flutter/material.dart';

/// Responsive layout helper for consistent spacing and sizing across devices
class ResponsiveLayout {
  static const double baseWidth = 375.0; // iPhone reference width
  static const double baseHeight = 812.0; // iPhone reference height

  /// Get responsive width based on screen width
  static double getResponsiveWidth(BuildContext context, double width) {
    final screenWidth = MediaQuery.of(context).size.width;
    return (width / baseWidth) * screenWidth;
  }

  /// Get responsive height based on screen height
  static double getResponsiveHeight(BuildContext context, double height) {
    final screenHeight = MediaQuery.of(context).size.height;
    return (height / baseHeight) * screenHeight;
  }

  /// Get responsive font size
  static double getResponsiveFontSize(BuildContext context, double fontSize) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scaleFactor = screenWidth / baseWidth;
    return fontSize * scaleFactor.clamp(0.8, 1.2); // Limit scaling
  }

  /// Check if device is small (iPhone SE, etc.)
  static bool isSmallDevice(BuildContext context) {
    return MediaQuery.of(context).size.width < 375;
  }

  /// Check if device is large (tablets, etc.)
  static bool isLargeDevice(BuildContext context) {
    return MediaQuery.of(context).size.width > 414;
  }

  /// Get responsive padding
  static EdgeInsets getResponsivePadding(
    BuildContext context, {
    double? all,
    double? horizontal,
    double? vertical,
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    final scaleFactor = MediaQuery.of(context).size.width / baseWidth;
    final scale = scaleFactor.clamp(0.8, 1.2);

    return EdgeInsets.only(
      top: (top ?? vertical ?? all ?? 0) * scale,
      bottom: (bottom ?? vertical ?? all ?? 0) * scale,
      left: (left ?? horizontal ?? all ?? 0) * scale,
      right: (right ?? horizontal ?? all ?? 0) * scale,
    );
  }

  /// Get responsive margin
  static EdgeInsets getResponsiveMargin(
    BuildContext context, {
    double? all,
    double? horizontal,
    double? vertical,
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    final scaleFactor = MediaQuery.of(context).size.width / baseWidth;
    final scale = scaleFactor.clamp(0.8, 1.2);

    return EdgeInsets.only(
      top: (top ?? vertical ?? all ?? 0) * scale,
      bottom: (bottom ?? vertical ?? all ?? 0) * scale,
      left: (left ?? horizontal ?? all ?? 0) * scale,
      right: (right ?? horizontal ?? all ?? 0) * scale,
    );
  }
}

/// Responsive container that adapts to screen size
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final BoxDecoration? decoration;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding,
    this.margin,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width != null
          ? ResponsiveLayout.getResponsiveWidth(context, width!)
          : null,
      height: height != null
          ? ResponsiveLayout.getResponsiveHeight(context, height!)
          : null,
      padding: padding != null
          ? ResponsiveLayout.getResponsivePadding(context, all: padding!.top)
          : null,
      margin: margin != null
          ? ResponsiveLayout.getResponsiveMargin(context, all: margin!.top)
          : null,
      decoration: decoration,
      child: child,
    );
  }
}

/// Responsive text that adapts font size to screen size
class ResponsiveText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const ResponsiveText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final responsiveStyle = style?.copyWith(
      fontSize: style!.fontSize != null
          ? ResponsiveLayout.getResponsiveFontSize(context, style!.fontSize!)
          : null,
    );

    return Text(
      text,
      style: responsiveStyle ?? style,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}
