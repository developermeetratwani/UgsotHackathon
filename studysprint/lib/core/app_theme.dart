import 'package:flutter/material.dart';

/// Brand tokens and WCAG 2.1 AA compliant Material 3 theme for StudySprint (Orange & White).
class AppTheme {
  AppTheme._();

  // Decorative accent orange (bars, borders, progress tracks).
  static const Color primaryOrange = Color(0xFFF97316);
  // WCAG AA compliant deep orange (5.76:1 on white, 5.43:1 on softPeach).
  static const Color deepOrange = Color(0xFFB83A06);
  static const Color heroDarkOrange = Color(0xFF9A3412);
  static const Color softPeach = Color(0xFFFFF7ED);
  static const Color warmBorder = Color(0xFFFED7AA);
  static const Color canvasBg = Color(0xFFFFFBF7);
  static const Color cardBorder = Color(0xFFEBDACC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF0F172A);
  // 7.58:1 on white, 7.14:1 on softPeach.
  static const Color mutedInk = Color(0xFF475569);
  // WCAG AA compliant semantic status tokens (>= 5.2:1 on white & light tints).
  static const Color success = Color(0xFF166534);
  static const Color warning = Color(0xFF92400E);
  static const Color danger = Color(0xFFB91C1C);

  static ThemeData buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryOrange,
        primary: deepOrange,
        onPrimary: white,
        secondary: primaryOrange,
        onSecondary: white,
        surface: white,
        onSurface: ink,
        error: danger,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: canvasBg,
    );

    return base.copyWith(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: const AppBarTheme(
        backgroundColor: white,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 1,
        surfaceTintColor: white,
      ),
      cardTheme: CardThemeData(
        color: white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: deepOrange,
          foregroundColor: white,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: deepOrange,
          minimumSize: const Size(44, 44),
          side: const BorderSide(color: deepOrange, width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: deepOrange,
          minimumSize: const Size(44, 44),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: deepOrange, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: softPeach,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? deepOrange : mutedInk,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? deepOrange : mutedInk);
        }),
      ),
      chipTheme: base.chipTheme.copyWith(
        selectedColor: softPeach,
        side: const BorderSide(color: cardBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
