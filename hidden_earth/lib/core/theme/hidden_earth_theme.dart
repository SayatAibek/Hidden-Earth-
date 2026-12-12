import 'package:flutter/material.dart';

/// Colors used throughout Hidden Earth.
class HiddenEarthPalette {
  static const forest = Color(0xFF244B31);
  static const cream = Color(0xFFF8F3E9);
  static const ink = Color(0xFF202A20);
  static const sage = Color(0xFFDDE8CB);
  static const outline = Color(0xFF52765A);
}

/// Theme is built from system fonts, so it also works in offline Fake Mode.
class HiddenEarthTheme {
  const HiddenEarthTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final colors =
        ColorScheme.fromSeed(
          seedColor: HiddenEarthPalette.forest,
          brightness: brightness,
        ).copyWith(
          primary: isDark ? const Color(0xFFB7D2AA) : HiddenEarthPalette.forest,
          onPrimary: isDark ? HiddenEarthPalette.ink : Colors.white,
          primaryContainer: isDark
              ? const Color(0xFF38543D)
              : HiddenEarthPalette.sage,
          onPrimaryContainer: isDark
              ? const Color(0xFFF8F3E9)
              : HiddenEarthPalette.forest,
          surface: isDark ? const Color(0xFF18241C) : HiddenEarthPalette.cream,
          onSurface: isDark ? const Color(0xFFF6F0E6) : HiddenEarthPalette.ink,
          outline: isDark
              ? const Color(0xFF91B098)
              : HiddenEarthPalette.outline,
        );

    final base = ThemeData(useMaterial3: true, brightness: brightness);
    final serif = base.textTheme;

    return base.copyWith(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'serif',
          fontSize: 23,
          fontWeight: FontWeight.w700,
          color: colors.primary,
        ),
      ),
      textTheme: serif.copyWith(
        headlineLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 39,
          fontWeight: FontWeight.w600,
          height: 1.07,
          color: colors.onSurface,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'serif',
          fontSize: 27,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 23,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
        titleMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 19,
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outline, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.primaryContainer,
        height: 76,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.outline, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(24),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
    );
  }
}
