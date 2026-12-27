import 'package:flutter/material.dart';

// dark theme buat app tuntask

class TuntaskColors {
  TuntaskColors._();

  // background & surface
  static const Color background = Color(0xFF0B1120);
  static const Color surface = Color(0xFF131C31);
  static const Color surfaceElevated = Color(0xFF1A2640);
  static const Color border = Color(0xFF26334D);

  // Brand accent -biru
  static const Color primary = Color(0xFF1591DC);
  static const Color primaryLight = Color(0xFF4BB8FA);
  static const Color primaryDeep = Color(0xFF2C5EAD);
  static const Color primarySoft = Color(0x261591DC);

  // Typography
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // semantic / priority
  static const Color high = Color(0xFFF87171);
  static const Color highSoft = Color(0x26F87171);
  static const Color medium = Color(0xFFFBBF24);
  static const Color mediumSoft = Color(0x26FBBF24);
  static const Color low = Color(0xFF34D399);
  static const Color lowSoft = Color(0x2634D399);
  static const Color danger = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: TuntaskColors.primary,
      onPrimary: Colors.white,
      secondary: TuntaskColors.primaryLight,
      onSecondary: TuntaskColors.background,
      surface: TuntaskColors.surface,
      onSurface: TuntaskColors.textPrimary,
      error: TuntaskColors.danger,
      onError: Colors.white,
      outline: TuntaskColors.border
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: TuntaskColors.background,
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: TuntaskColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: TuntaskColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: TuntaskColors.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: TuntaskColors.primarySoft,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states){
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: TuntaskColors.primaryLight,
              fontSize: 12,
              fontWeight: FontWeight.w600
            );
          }
          return const TextStyle(
            color: TuntaskColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w500
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(
              color: TuntaskColors.primaryLight,
              size: 24,
            );
          }
          return const IconThemeData(
            color: TuntaskColors.textMuted,
            size: 24
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: TuntaskColors.surfaceElevated,
        hintStyle: const TextStyle(color: TuntaskColors.textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: TuntaskColors.border)
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: TuntaskColors.border)
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: TuntaskColors.primary, width: 1.5)
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: TuntaskColors.high),
        ),
      ),  
      snackBarTheme: SnackBarThemeData(
        backgroundColor: TuntaskColors.surfaceElevated,
        contentTextStyle: const TextStyle(
          color: TuntaskColors.textPrimary,
          fontSize: 14,
        ),
        actionTextColor: TuntaskColors.primaryLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(12),
          side: const BorderSide(color: TuntaskColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: TuntaskColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}