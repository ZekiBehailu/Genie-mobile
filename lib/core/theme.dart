import 'package:flutter/material.dart';

/// Global theme configuration for the Genie Mobile app
/// Contains colors, typography, and spacing constants matching Figma design
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // Primary Colors (from Figma)
  static const Color primaryColor = Color(0xFF7D54E3); // Purple from Figma
  static const Color primaryVariant = Color(0xFF6B46D1);
  static const Color secondaryColor = Color(0xFF1675FA); // Blue from Figma
  static const Color secondaryVariant = Color(0xFF0D5FCC);

  // Surface Colors
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color errorColor = Color(0xFFE30808); // Red from Figma

  // Text Colors (from Figma)
  static const Color onPrimaryColor = Color(0xFFFFFFFF);
  static const Color onSecondaryColor = Color(0xFFFFFFFF);
  static const Color onSurfaceColor = Color(0xFF121212); // Main text color
  static const Color onBackgroundColor = Color(0xFF121212);
  static const Color onErrorColor = Color(0xFFFFFFFF);

  // Neutral Colors (from Figma)
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF8F8F8); // Input background
  static const Color grey200 = Color(0xFFF3F3F3); // Button background
  static const Color grey300 = Color(0xFFE7E7E7); // Input border
  static const Color grey400 = Color(0xFFDADADA);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF121212);

  // Text Colors with Opacity (from Figma)
  static const Color textPrimary = Color(0xFF121212);
  static const Color textSecondary = Color(0xCC121212); // rgba(18, 18, 18, 0.8)
  static const Color textTertiary = Color(0x99121212); // rgba(18, 18, 18, 0.6)
  static const Color textDisabled = Color(0x66121212); // rgba(18, 18, 18, 0.4)

  // Semantic Colors
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);

  // Typography (Inter font from Figma)
  static const String fontFamily = 'Inter';
  static const String displayFontFamily = 'Inter';

  // Font Sizes (from Figma)
  static const double fontSizeDisplayLarge = 57.0;
  static const double fontSizeDisplayMedium = 45.0;
  static const double fontSizeDisplaySmall = 36.0;
  static const double fontSizeHeadlineLarge = 32.0;
  static const double fontSizeHeadlineMedium = 28.0;
  static const double fontSizeHeadlineSmall = 24.0; // H5 from Figma
  static const double fontSizeTitleLarge = 22.0;
  static const double fontSizeTitleMedium = 18.0; // Button G from Figma
  static const double fontSizeTitleSmall = 16.0; // Subtitle 2 from Figma
  static const double fontSizeBodyLarge = 16.0; // Body 1 from Figma
  static const double fontSizeBodyMedium = 14.0; // Body 3 from Figma
  static const double fontSizeBodySmall = 12.0; // Caption 1 from Figma
  static const double fontSizeLabelLarge = 14.0;
  static const double fontSizeLabelMedium = 12.0; // Button S from Figma
  static const double fontSizeLabelSmall = 11.0;

  // Font Weights
  static const FontWeight fontWeightLight = FontWeight.w300;
  static const FontWeight fontWeightRegular = FontWeight.w400;
  static const FontWeight fontWeightMedium = FontWeight.w500;
  static const FontWeight fontWeightSemiBold = FontWeight.w600;
  static const FontWeight fontWeightBold = FontWeight.w700;

  // Line Heights
  static const double lineHeightTight = 1.2;
  static const double lineHeightNormal = 1.4;
  static const double lineHeightRelaxed = 1.6;

  // Spacing (from Figma)
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 16.0;
  static const double spacingLG = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border Radius (from Figma)
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0; // Input fields
  static const double radiusMD = 12.0; // Buttons
  static const double radiusLG = 16.0; // Modal top corners
  static const double radiusXL = 24.0;
  static const double radiusFull = 100.0; // Circular elements

  // Elevation/Shadows
  static const double elevationNone = 0.0;
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationMax = 16.0;

  /// Light Theme Configuration
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        primaryContainer: primaryVariant,
        secondary: secondaryColor,
        secondaryContainer: secondaryVariant,
        surface: surfaceColor,
        error: errorColor,
        onPrimary: onPrimaryColor,
        onSecondary: onSecondaryColor,
        onSurface: onSurfaceColor,
        onError: onErrorColor,
      ),
      fontFamily: fontFamily,
      textTheme: _textTheme,
      appBarTheme: _appBarTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      outlinedButtonTheme: _outlinedButtonTheme,
      textButtonTheme: _textButtonTheme,
      inputDecorationTheme: _inputDecorationTheme,
      cardTheme: _cardTheme,
      bottomNavigationBarTheme: _bottomNavigationBarTheme,
    );
  }

  /// Dark Theme Configuration
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        primaryContainer: primaryVariant,
        secondary: secondaryColor,
        secondaryContainer: secondaryVariant,
        surface: grey800,
        error: errorColor,
        onPrimary: onPrimaryColor,
        onSecondary: onSecondaryColor,
        onSurface: grey100,
        onError: onErrorColor,
      ),
      fontFamily: fontFamily,
      textTheme: _textTheme,
      appBarTheme: _appBarTheme,
      elevatedButtonTheme: _elevatedButtonTheme,
      outlinedButtonTheme: _outlinedButtonTheme,
      textButtonTheme: _textButtonTheme,
      inputDecorationTheme: _inputDecorationTheme,
      cardTheme: _cardTheme,
      bottomNavigationBarTheme: _bottomNavigationBarTheme,
    );
  }

  /// Text Theme Configuration
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: fontSizeDisplayLarge,
      fontWeight: fontWeightRegular,
      letterSpacing: -0.25,
      height: lineHeightTight,
    ),
    displayMedium: TextStyle(
      fontSize: fontSizeDisplayMedium,
      fontWeight: fontWeightRegular,
      letterSpacing: 0,
      height: lineHeightTight,
    ),
    displaySmall: TextStyle(
      fontSize: fontSizeDisplaySmall,
      fontWeight: fontWeightRegular,
      letterSpacing: 0,
      height: lineHeightTight,
    ),
    headlineLarge: TextStyle(
      fontSize: fontSizeHeadlineLarge,
      fontWeight: fontWeightRegular,
      letterSpacing: 0,
      height: lineHeightTight,
    ),
    headlineMedium: TextStyle(
      fontSize: fontSizeHeadlineMedium,
      fontWeight: fontWeightRegular,
      letterSpacing: 0,
      height: lineHeightTight,
    ),
    headlineSmall: TextStyle(
      fontSize: fontSizeHeadlineSmall,
      fontWeight: fontWeightRegular,
      letterSpacing: 0,
      height: lineHeightTight,
    ),
    titleLarge: TextStyle(
      fontSize: fontSizeTitleLarge,
      fontWeight: fontWeightMedium,
      letterSpacing: 0,
      height: lineHeightNormal,
    ),
    titleMedium: TextStyle(
      fontSize: fontSizeTitleMedium,
      fontWeight: fontWeightMedium,
      letterSpacing: 0.15,
      height: lineHeightNormal,
    ),
    titleSmall: TextStyle(
      fontSize: fontSizeTitleSmall,
      fontWeight: fontWeightMedium,
      letterSpacing: 0.1,
      height: lineHeightNormal,
    ),
    bodyLarge: TextStyle(
      fontSize: fontSizeBodyLarge,
      fontWeight: fontWeightRegular,
      letterSpacing: 0.5,
      height: lineHeightRelaxed,
    ),
    bodyMedium: TextStyle(
      fontSize: fontSizeBodyMedium,
      fontWeight: fontWeightRegular,
      letterSpacing: 0.25,
      height: lineHeightRelaxed,
    ),
    bodySmall: TextStyle(
      fontSize: fontSizeBodySmall,
      fontWeight: fontWeightRegular,
      letterSpacing: 0.4,
      height: lineHeightRelaxed,
    ),
    labelLarge: TextStyle(
      fontSize: fontSizeLabelLarge,
      fontWeight: fontWeightMedium,
      letterSpacing: 0.1,
      height: lineHeightNormal,
    ),
    labelMedium: TextStyle(
      fontSize: fontSizeLabelMedium,
      fontWeight: fontWeightMedium,
      letterSpacing: 0.5,
      height: lineHeightNormal,
    ),
    labelSmall: TextStyle(
      fontSize: fontSizeLabelSmall,
      fontWeight: fontWeightMedium,
      letterSpacing: 0.5,
      height: lineHeightNormal,
    ),
  );

  /// AppBar Theme
  static const AppBarTheme _appBarTheme = AppBarTheme(
    centerTitle: true,
    elevation: elevationNone,
    scrolledUnderElevation: elevationLow,
    backgroundColor: surfaceColor,
    foregroundColor: onSurfaceColor,
    titleTextStyle: TextStyle(
      fontSize: fontSizeTitleLarge,
      fontWeight: fontWeightMedium,
      color: onSurfaceColor,
    ),
  );

  /// Elevated Button Theme
  static final ElevatedButtonThemeData _elevatedButtonTheme =
      ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: elevationLow,
      padding: const EdgeInsets.symmetric(
        horizontal: spacingLG,
        vertical: spacingMD,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusSM),
      ),
      textStyle: const TextStyle(
        fontSize: fontSizeLabelLarge,
        fontWeight: fontWeightMedium,
      ),
    ),
  );

  /// Outlined Button Theme
  static final OutlinedButtonThemeData _outlinedButtonTheme =
      OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingLG,
        vertical: spacingMD,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusSM),
      ),
      side: const BorderSide(color: primaryColor),
      textStyle: const TextStyle(
        fontSize: fontSizeLabelLarge,
        fontWeight: fontWeightMedium,
      ),
    ),
  );

  /// Text Button Theme
  static final TextButtonThemeData _textButtonTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      padding: const EdgeInsets.symmetric(
        horizontal: spacingLG,
        vertical: spacingMD,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusSM),
      ),
      textStyle: const TextStyle(
        fontSize: fontSizeLabelLarge,
        fontWeight: fontWeightMedium,
      ),
    ),
  );

  /// Input Decoration Theme
  static final InputDecorationTheme _inputDecorationTheme =
      InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusSM),
      borderSide: const BorderSide(color: grey300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusSM),
      borderSide: const BorderSide(color: grey300),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusSM),
      borderSide: const BorderSide(color: primaryColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusSM),
      borderSide: const BorderSide(color: errorColor),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusSM),
      borderSide: const BorderSide(color: errorColor, width: 2),
    ),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: spacingMD,
      vertical: spacingMD,
    ),
  );

  /// Card Theme
  static final CardThemeData _cardTheme = CardThemeData(
    elevation: elevationLow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMD),
    ),
    margin: const EdgeInsets.all(spacingSM),
  );

  /// Bottom Navigation Bar Theme
  static const BottomNavigationBarThemeData _bottomNavigationBarTheme =
      BottomNavigationBarThemeData(
    elevation: elevationMedium,
    backgroundColor: surfaceColor,
    selectedItemColor: primaryColor,
    unselectedItemColor: grey500,
    type: BottomNavigationBarType.fixed,
    selectedLabelStyle: TextStyle(
      fontSize: fontSizeLabelSmall,
      fontWeight: fontWeightMedium,
    ),
    unselectedLabelStyle: TextStyle(
      fontSize: fontSizeLabelSmall,
      fontWeight: fontWeightRegular,
    ),
  );
}

/// Extension to easily access theme colors
extension AppColors on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
