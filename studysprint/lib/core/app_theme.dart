import 'package:flutter/material.dart';

/// StudySprint dark forest & lime high-contrast WCAG 2.1 AA theme.
class AppTheme {
  AppTheme._();

  static const Color canvasBlack = Color(0xFF050505);
  static const Color cardDark = Color(0xFF111111);
  static const Color surfaceDark = Color(0xFF171817);
  static const Color surfaceHigh = Color(0xFF20211F);
  static const Color surfaceHigher = Color(0xFF2C2E2B);
  static const Color forestDark = Color(0xFF113601);
  static const Color mossyTint = Color(0xFF162312);
  static const Color brandLime = Color(0xFF83D65C);
  static const Color brandLimeBright = Color(0xFFA3E882);
  static const Color crispWhite = Color(0xFFFCFFFA);
  static const Color ctaInk = Color(0xFF0D0D0D);
  static const Color mutedGray = Color(0xFFA1A69F); // >= 6.7:1 on #171817
  static const Color lineBorder = Color(0xFF2B2E29);
  static const Color limeBorder = Color(0xFF335B22);
  static const Color starGold = Color(0xFFFCBB00);

  // Semantic aliases kept consistent across widgets
  static const Color primaryOrange = brandLime;
  static const Color deepOrange = brandLime;
  static const Color heroDarkOrange = forestDark;
  static const Color softPeach = mossyTint;
  static const Color warmBorder = limeBorder;
  static const Color canvasBg = canvasBlack;
  static const Color cardBorder = lineBorder;
  static const Color white = surfaceDark;
  static const Color ink = crispWhite;
  static const Color mutedInk = mutedGray;

  // High-contrast semantic status tokens (>= 7:1 on #171817 & #111111)
  static const Color success = Color(0xFF83D65C);
  static const Color warning = Color(0xFFFCBB00);
  static const Color danger = Color(0xFFFF7B7B);

  static ThemeData buildTheme() {
    const scheme = ColorScheme.dark(
      primary: brandLime,
      onPrimary: ctaInk,
      primaryContainer: mossyTint,
      onPrimaryContainer: brandLimeBright,
      secondary: brandLimeBright,
      onSecondary: ctaInk,
      secondaryContainer: surfaceHigh,
      onSecondaryContainer: crispWhite,
      surface: surfaceDark,
      onSurface: crispWhite,
      surfaceContainerLowest: canvasBlack,
      surfaceContainerLow: cardDark,
      surfaceContainer: surfaceDark,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainerHighest: surfaceHigher,
      onSurfaceVariant: mutedGray,
      outline: lineBorder,
      outlineVariant: Color(0xFF212420),
      error: danger,
      onError: ctaInk,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvasBlack,
      fontFamily: 'Inter',
    );

    return base.copyWith(
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      textTheme: base.textTheme.apply(
        bodyColor: crispWhite,
        displayColor: crispWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xEB0A0B0A),
        foregroundColor: crispWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lineBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: lineBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surfaceDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: lineBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandLime,
          foregroundColor: ctaInk,
          disabledBackgroundColor: surfaceHigher,
          disabledForegroundColor: mutedGray,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: crispWhite,
          minimumSize: const Size(44, 44),
          side: const BorderSide(color: Color(0x3DFCFFFA), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandLime,
          minimumSize: const Size(44, 44),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: crispWhite,
          minimumSize: const Size(44, 44),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceDark,
        labelStyle: const TextStyle(color: mutedGray),
        hintStyle: const TextStyle(color: Color(0xFF7D837B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lineBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lineBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandLime, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: danger, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardDark,
        indicatorColor: mossyTint,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? brandLime : mutedGray,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? brandLime : mutedGray);
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardDark,
        indicatorColor: mossyTint,
        selectedIconTheme: const IconThemeData(color: brandLime),
        unselectedIconTheme: const IconThemeData(color: mutedGray),
        selectedLabelTextStyle: const TextStyle(
          color: brandLime,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: mutedGray,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surfaceDark,
        selectedColor: mossyTint,
        checkmarkColor: brandLime,
        labelStyle: const TextStyle(color: crispWhite, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(color: brandLime, fontWeight: FontWeight.w700),
        side: const BorderSide(color: lineBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceHigh,
        contentTextStyle: const TextStyle(color: crispWhite, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: limeBorder),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: const DividerThemeData(color: lineBorder, thickness: 1),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? ctaInk : mutedGray,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? brandLime : surfaceHigher,
        ),
        trackOutlineColor: WidgetStateProperty.all(lineBorder),
      ),
    );
  }
}
