import 'package:flutter/material.dart';

class MMSColors {
  // Brand
  static const Color navy = Color(0xFF78A5E8);
  static const Color ice = Color(0xFFDCE9FC);

  // Surfaces
  static const Color surface = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF6F7F8);

  // Text
  static const Color textPrimary = Color(0xFF252B33);
  static const Color textSecondary = Color(0xFF68717D);

  // UI
  static const Color border = Color(0xFFE2E6EB);

  // Status
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFB7791F);
  static const Color danger = Color(0xFFB42318);
}

class MMSTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: const ColorScheme.light(
        primary: MMSColors.navy,
        onPrimary: Colors.white,
        secondary: MMSColors.ice,
        onSecondary: MMSColors.textPrimary,
        surface: MMSColors.surface,
        onSurface: MMSColors.textPrimary,
        outline: MMSColors.border,
        error: MMSColors.danger,
      ),

      scaffoldBackgroundColor: MMSColors.background,

      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: MMSColors.surface,
        foregroundColor: MMSColors.textPrimary,
      ),

      cardTheme: CardThemeData(
        color: MMSColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: MMSColors.border),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: MMSColors.navy,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: MMSColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MMSColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MMSColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: MMSColors.navy, width: 1.5),
        ),
      ),

      dividerTheme: const DividerThemeData(
        color: MMSColors.border,
        thickness: 1,
        space: 1,
      ),

      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: MMSColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: MMSColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: MMSColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: MMSColors.textPrimary),
        bodyMedium: TextStyle(color: MMSColors.textSecondary),
        bodySmall: TextStyle(color: MMSColors.textSecondary),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: MMSColors.navy,
        brightness: Brightness.dark,
      ),
    );
  }
}

// Keep the original class name as a compatibility layer
// in case existing files still use AppTheme.lightTheme/darkTheme.
class AppTheme {
  static ThemeData get lightTheme => MMSTheme.lightTheme;
  static ThemeData get darkTheme => MMSTheme.darkTheme;
}
