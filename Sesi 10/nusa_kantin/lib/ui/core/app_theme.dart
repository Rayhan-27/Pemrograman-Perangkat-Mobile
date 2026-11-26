import 'package:flutter/material.dart';

/// Tema "Warm Archipelago Canteen" (diambil dari DESIGN.md).
class AppTheme {
  AppTheme._();

  static const ColorScheme _scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF9C3F00),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFC45100),
    onPrimaryContainer: Color(0xFFFFFBFF),
    secondary: Color(0xFF1B6D24),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFA0F399),
    onSecondaryContainer: Color(0xFF217128),
    tertiary: Color(0xFF845000),
    onTertiary: Colors.white,
    tertiaryContainer: Color(0xFFA26817),
    onTertiaryContainer: Color(0xFFFFFBFF),
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFFF8F4),
    onSurface: Color(0xFF1F1B17),
    onSurfaceVariant: Color(0xFF594237),
    outline: Color(0xFF8D7165),
    outlineVariant: Color(0xFFE1C0B2),
    inverseSurface: Color(0xFF352F2B),
    onInverseSurface: Color(0xFFF9EFE8),
    inversePrimary: Color(0xFFFFB693),
    surfaceTint: Color(0xFFA04100),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFCF2EA),
    surfaceContainer: Color(0xFFF6ECE5),
    surfaceContainerHigh: Color(0xFFF1E6DF),
    surfaceContainerHighest: Color(0xFFEBE1DA),
  );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: _scheme,
        scaffoldBackgroundColor: _scheme.surface,
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _scheme.surface,
          indicatorColor: _scheme.primary.withAlpha(30),
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: _scheme.surface,
          indicatorColor: _scheme.primary.withAlpha(30),
        ),
      );
}
