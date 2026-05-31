import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF2D3748);
  static const Color accent = Color(0xFF0D9488);
  static const Color accentWarm = Color(0xFFD97706);
  static const Color surface = Color(0xFFF8FAFC);
  static const Color card = Colors.white;
  static const Color dofZone = Color(0xFF99F6E4);
  static const Color dofFocus = Color(0xFF0D9488);

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        primary: primary,
        secondary: accent,
        surface: surface,
      ),
      scaffoldBackgroundColor: surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: card,
        foregroundColor: primary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: accent.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accent,
            );
          }
          return TextStyle(fontSize: 12, color: Colors.grey.shade600);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accent,
        thumbColor: accent,
        overlayColor: accent.withValues(alpha: 0.12),
      ),
    );
    return base;
  }
}
