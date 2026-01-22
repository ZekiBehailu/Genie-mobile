import 'package:flutter/material.dart';
import 'package:genie_mobile/core/theme.dart';

/// Custom button widget matching Figma design exactly
class CustomButton extends StatelessWidget {
  const CustomButton({
    required this.text, super.key,
    this.onPressed,
    this.isLoading = false,
    this.isSecondary = false,
    this.isDestructive = false,
    this.width,
    this.height,
    this.padding,
    this.backgroundColor,
    this.textColor,
    this.borderRadius,
    this.icon,
    this.alignment,
    this.hasShadow = true,
  });

  const CustomButton.secondary({
    required this.text, super.key,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height,
    this.padding,
    this.icon,
    this.alignment,
  })  : isSecondary = true,
        isDestructive = false,
        backgroundColor = null,
        textColor = null,
        borderRadius = null,
        hasShadow = false;
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSecondary;
  final bool isDestructive;
  final double? width;
  final double? height;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final Color? textColor;
  final double? borderRadius;
  final Widget? icon;
  final MainAxisAlignment? alignment;
  final bool hasShadow;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null && !isLoading;

    // Determine colors based on button type
    Color bgColor;
    Color txtColor;
    List<BoxShadow>? shadows;

    if (isDestructive) {
      bgColor = backgroundColor ?? AppTheme.errorColor;
      txtColor = textColor ?? Colors.white;
    } else if (isSecondary) {
      bgColor = backgroundColor ?? AppTheme.grey200;
      txtColor = textColor ?? AppTheme.textPrimary;
    } else {
      bgColor = backgroundColor ?? AppTheme.primaryColor;
      txtColor = textColor ?? Colors.white;
    }

    // Disabled state
    if (!isEnabled) {
      bgColor = bgColor.withValues(alpha:0.5);
      txtColor = txtColor.withValues(alpha:0.5);
    }

    // Shadow for primary buttons
    if (hasShadow && !isSecondary && !isDestructive) {
      shadows = const [
        BoxShadow(
          color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
          offset: Offset(0, 5),
          blurRadius: 15,
        ),
      ];
    } else if (hasShadow && isDestructive) {
      shadows = const [
        BoxShadow(
          color: Color(0x0D000000), // rgba(0, 0, 0, 0.05)
          offset: Offset(0, 5),
          blurRadius: 15,
        ),
      ];
    }

    return Container(
      width: width ?? double.infinity,
      height: height ?? 48,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusMD),
        boxShadow: shadows,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius:
              BorderRadius.circular(borderRadius ?? AppTheme.radiusMD),
          onTap: isEnabled ? onPressed : null,
          child: Container(
            padding: padding ??
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(txtColor),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: alignment ?? MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          icon!,
                          const SizedBox(width: 8),
                        ],
                        Text(
                          text,
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: AppTheme.fontSizeTitleMedium, // 18px
                            fontWeight: AppTheme.fontWeightSemiBold, // 600
                            height: 24 / 18, // line-height: 24px
                            color: txtColor,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
