import 'package:flutter/material.dart';

class AppTheme {
  static const Color espresso = Color(0xFF2C1810);
  static const Color espressoDark = Color(0xFF1A1412);
  static const Color crema = Color(0xFFC89B6E);
  static const Color creamBackground = Color(0xFFFAF6F0);
  static const Color cardSurface = Color(0xFFFFFDF9);
  static const Color warmBorder = Color(0xFFE6DDD2);
  static const Color mutedText = Color(0xFF6B5B53);

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: espresso,
      brightness: Brightness.light,
      primary: espresso,
      onPrimary: Colors.white,
      secondary: crema,
      onSecondary: espressoDark,
      surface: creamBackground,
      onSurface: espressoDark,
      surfaceContainerLowest: cardSurface,
      surfaceContainerLow: const Color(0xFFF5EFE6),
      surfaceContainer: const Color(0xFFEFE6DA),
      outline: warmBorder,
      outlineVariant: warmBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: creamBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: creamBackground,
        foregroundColor: espressoDark,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: warmBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: warmBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: warmBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: espresso, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: espresso,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        indicatorColor: crema.withValues(alpha: 0.28),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? espresso : mutedText,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface,
        indicatorColor: crema.withValues(alpha: 0.28),
        selectedIconTheme: const IconThemeData(color: espresso),
        unselectedIconTheme: const IconThemeData(color: mutedText),
      ),
    );
  }
}
