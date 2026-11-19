import 'package:flutter/material.dart';

class AmbientCarTheme {
  static const background = Color(0xff050505);
  static const panel = Color(0xff141414);
  static const gold = Color(0xfff2bc30);
  static const lightGold = Color(0xffffe69a);
  static const muted = Color(0xffa3a09a);
  static const outline = Color(0xff393226);

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: gold,
      onPrimary: background,
      secondary: lightGold,
      onSecondary: background,
      surface: panel,
      onSurface: Colors.white,
      error: Color(0xffe57373),
      onError: background,
    ),
    textTheme: ThemeData.dark().textTheme.copyWith(
          headlineSmall: const TextStyle(
            fontFamily: 'serif',
            fontSize: 32,
            height: 1.1,
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          titleLarge: const TextStyle(
            fontFamily: 'serif',
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          bodySmall: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: muted,
          ),
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: background,
      indicatorColor: gold.withOpacity(0.18),
      height: 76,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? gold : muted,
          )),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: panel,
      selectedColor: gold.withOpacity(0.18),
      side: const BorderSide(color: outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panel,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: gold, width: 1.5),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: outline,
      thickness: 1,
      space: 24,
    ),
    sliderTheme: const SliderThemeData(
      showValueIndicator: ShowValueIndicator.always,
    ),
  );
}
