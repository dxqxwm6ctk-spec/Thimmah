import 'package:flutter/material.dart';

class AppTheme {
  static const navy = Color(0xFF172C65);
  static const blue = Color(0xFF3157C8);
  static const mint = Color(0xFF16A085);
  static const coral = Color(0xFFE05E61);
  static const violet = Color(0xFF7654C8);
  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);
  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    const darkBase = Color(0xFF242424);
    const darkSecondary = Color(0xFF2D2D2D);
    final scheme = ColorScheme.fromSeed(seedColor: blue, brightness: brightness, primary: dark ? const Color(0xFF9EB2FF) : navy, surface: dark ? darkBase : const Color(0xFFF6F7FB));
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: 'Arial',
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? darkSecondary : Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      cardTheme: CardThemeData(
        color: dark ? darkSecondary : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    );
  }
}