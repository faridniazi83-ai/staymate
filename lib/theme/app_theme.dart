import 'package:flutter/material.dart';

/// Shared colors and light theme for StayMate.
///
/// Screens such as Welcome, Sign-In, and Explore Rooms read these values
/// so the app looks the same everywhere.
class AppTheme {
  // Utility class: screens use AppTheme.navy and AppTheme.lightTheme.
  AppTheme._();

  static const Color navy = Color(0xFF12304A);
  static const Color blue = Color(0xFF2670B8);
  static const Color paleBlue = Color(0xFFEEF5FB);
  static const Color background = Color(0xFFF3F6F9);
  static const Color ink = Color(0xFF1C2B39);
  static const Color muted = Color(0xFF637487);
  static const Color border = Color(0xFFDBE4EC);

  static const BorderRadius _fieldRadius = BorderRadius.all(Radius.circular(10));

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: blue,
        onPrimary: Colors.white,
        secondary: navy,
        onSecondary: Colors.white,
        surface: Colors.white,
        onSurface: ink,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: ink,
          fontSize: 28,
          fontWeight: FontWeight.bold,
          height: 1.2,
        ),
        titleLarge: TextStyle(
          color: ink,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: ink,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: ink,
          fontSize: 16,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          color: muted,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: TextStyle(color: muted),
        labelStyle: TextStyle(color: ink),
        border: OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: _fieldRadius,
          borderSide: BorderSide(color: blue, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: blue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: const RoundedRectangleBorder(borderRadius: _fieldRadius),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerColor: border,
    );
  }
}
