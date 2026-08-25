import 'package:flutter/material.dart';

ThemeData hospitalGuideTheme(ThemeData baseTheme) {
  final isDark = baseTheme.brightness == Brightness.dark;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1B7F7A),
    brightness: baseTheme.brightness,
    primary: isDark ? const Color(0xFF79D7CF) : const Color(0xFF0B6F6A),
    onPrimary: isDark ? const Color(0xFF062C2A) : Colors.white,
    secondary: isDark ? const Color(0xFFB8C7FF) : const Color(0xFF356AC3),
    tertiary: isDark ? const Color(0xFFFFC7A8) : const Color(0xFFB65D3A),
    surface: isDark ? const Color(0xFF071615) : const Color(0xFFF3FAF8),
    onSurface: isDark ? const Color(0xFFEAF6F3) : const Color(0xFF10201F),
  );

  return baseTheme.copyWith(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorScheme.surface,
    cardTheme: baseTheme.cardTheme.copyWith(
      color: colorScheme.surface,
      shadowColor: colorScheme.shadow.withValues(alpha: 0.14),
      surfaceTintColor: colorScheme.primary.withValues(alpha: 0.04),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: 0.72),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
      ),
    ),
  );
}
