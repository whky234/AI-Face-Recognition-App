import 'package:flutter/material.dart';

class AppTheme {
  static const _primary = Color(0xFF4F8CFF);
  static const _bg = Color(0xFF1A1D23);
  static const _surface = Color(0xFF242830);
  static const _sidebar = Color(0xFF14171C);

  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      colorScheme: const ColorScheme.dark(
        primary: _primary,
        surface: _surface,
        onSurface: Color(0xFFE8EAED),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _sidebar,
        foregroundColor: Color(0xFFE8EAED),
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: _surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF2D323B)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF2D323B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: _sidebar,
        selectedIconTheme: IconThemeData(color: _primary),
        selectedLabelTextStyle: TextStyle(color: _primary),
      ),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: _primary),
    );
  }
}
