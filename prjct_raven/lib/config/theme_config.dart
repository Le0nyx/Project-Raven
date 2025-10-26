import 'package:flutter/material.dart';

/// Application theme configuration
class ThemeConfig {
  // Prevent instantiation
  ThemeConfig._();

  // ============================================================================
  // COLORS
  // ============================================================================

  /// Primary color for accents
  static const Color primaryColor = Colors.grey;

  /// Secondary color for accents
  static const Color secondaryColor = Colors.grey;

  /// Main dark background color
  static const Color backgroundColor = Color(0xFF121212);

  /// Slightly lighter dark for surfaces (app bar, cards)
  static const Color surfaceColor = Color(0xFF1E1E1E);

  /// Gray background for text fields
  static const Color inputBackgroundColor = Color(0xFF2C2C2C);

  /// Text color on surfaces
  static const Color textColor = Colors.white;

  /// Gray text for hints/placeholders
  static const Color hintTextColor = Colors.grey;

  /// Secondary text color for less important text
  static const Color secondaryTextColor = Colors.grey;

  /// Orange accent color for warnings and highlights
  static const Color orangeAccent = Colors.orange;

  /// Accent color for interactive elements
  static const Color accentColor = Colors.grey;

  /// Dialog background color
  static const Color dialogBackgroundColor = Color(0xFF1E1E1E);

  /// Card background color (slightly lighter)
  static const Color cardBackgroundColor = Color(0xFF2E2E2E);

  /// Navigation menu colors
  static const Color navigationItemBackground = Color(0xFF1E1E1E);

  // ============================================================================
  // OPACITIES
  // ============================================================================

  /// Floating action button opacity
  static const double fabOpacity = 0.9;

  /// Navigation item background opacity
  static const double navigationItemOpacity = 0.1;

  /// Navigation item border opacity
  static const double navigationItemBorderOpacity = 0.2;

  /// Icon background opacity
  static const double iconBackgroundOpacity = 0.2;

  // ============================================================================
  // SIZES & SPACING
  // ============================================================================

  /// Card elevation
  static const double cardElevation = 4.0;

  /// App bar elevation
  static const double appBarElevation = 0.0;

  /// Border radius for bottom sheet
  static const double bottomSheetBorderRadius = 24.0;

  /// Border radius for cards/containers
  static const double cardBorderRadius = 16.0;

  /// Border radius for small containers
  static const double smallBorderRadius = 12.0;

  /// Border radius for handle bar
  static const double handleBarBorderRadius = 3.0;

  /// Handle bar dimensions
  static const double handleBarWidth = 50.0;
  static const double handleBarHeight = 5.0;

  /// Focused border width
  static const double focusedBorderWidth = 2.0;

  // ============================================================================
  // THEME DATA
  // ============================================================================

  /// Dark theme configuration for the app
  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary: primaryColor,
          secondary: secondaryColor,
          surface: backgroundColor,
          onPrimary: textColor,
          onSecondary: textColor,
          onSurface: textColor,
        ),
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: surfaceColor,
          foregroundColor: textColor,
          elevation: appBarElevation,
        ),
        cardTheme: const CardTheme(
          color: surfaceColor,
          elevation: cardElevation,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: inputBackgroundColor,
          hintStyle: TextStyle(color: hintTextColor),
          labelStyle: TextStyle(color: hintTextColor),
          border: OutlineInputBorder(
            borderSide: BorderSide(color: hintTextColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: hintTextColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: textColor, width: focusedBorderWidth),
          ),
        ),
        useMaterial3: true,
      );
}
