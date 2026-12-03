import 'package:flutter/material.dart';

const appName = String.fromEnvironment(
  'APP_NAME',
  defaultValue: 'TrackCal',
);

abstract final class FitnessColors {
  static const ink = Color(0xff0f172a);
  static const green = Color(0xff006b2c);
  static const emerald = Color(0xff16a34a);
  static const teal = Color(0xff0d9488);
  static const sky = Color(0xff0ea5e9);
  static const lime = Color(0xff7ffc97);
  static const protein = Color(0xff3b82f6);
  static const carbs = Color(0xfff59e0b);
  static const fat = Color(0xffa855f7);
  static const surface = Color(0xfffaf8ff);
  static const surfaceLow = Color(0xfff2f3ff);
  static const surfaceContainer = Color(0xffeaedff);
  static const secondary = Color(0xff006a61);
  static const secondaryContainer = Color(0xff86f2e4);
  static const tertiary = Color(0xff00628d);
}

ThemeData journalTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(
    seedColor: FitnessColors.green,
    brightness: brightness,
  );
  final colors = base.copyWith(
    primary: dark ? const Color(0xffa8f0b2) : FitnessColors.green,
    onPrimary: dark ? const Color(0xff00210b) : Colors.white,
    primaryContainer: dark
        ? const Color(0xff183a22)
        : base.primaryContainer,
    onPrimaryContainer: dark
        ? const Color(0xffd0f8d3)
        : base.onPrimaryContainer,
    secondary: dark ? const Color(0xff91d8ce) : FitnessColors.secondary,
    tertiary: dark ? const Color(0xffa1c9ff) : FitnessColors.tertiary,
    secondaryContainer: dark
        ? const Color(0xff183a36)
        : FitnessColors.secondaryContainer,
    onSecondaryContainer: dark
        ? const Color(0xffc7fff5)
        : const Color(0xff006f66),
    surface: dark ? const Color(0xff000000) : FitnessColors.surface,
    onSurface: dark ? const Color(0xfff2f2f2) : FitnessColors.ink,
    surfaceContainerLowest: dark ? const Color(0xff000000) : Colors.white,
    surfaceContainerLow: dark
        ? const Color(0xff111316)
        : FitnessColors.surfaceLow,
    surfaceContainer: dark
        ? const Color(0xff191c20)
        : FitnessColors.surfaceContainer,
    surfaceContainerHigh: dark ? const Color(0xff22262b) : base.surfaceContainerHigh,
    surfaceContainerHighest: dark
        ? const Color(0xff2b3036)
        : base.surfaceContainerHighest,
    surfaceDim: dark ? const Color(0xff000000) : base.surfaceDim,
    surfaceBright: dark ? const Color(0xff383c42) : base.surfaceBright,
    onSurfaceVariant: dark
        ? const Color(0xffc2c6cd)
        : base.onSurfaceVariant,
    outline: dark ? const Color(0xff858b93) : const Color(0xff6e7b6c),
    outlineVariant: dark ? const Color(0xff34383e) : const Color(0xffdfe3f4),
    primaryFixed: dark ? const Color(0xffd0f8d3) : base.primaryFixed,
    primaryFixedDim: dark ? const Color(0xffa8f0b2) : base.primaryFixedDim,
    onPrimaryFixed: dark ? const Color(0xff00210b) : base.onPrimaryFixed,
    onPrimaryFixedVariant: dark
        ? const Color(0xff174d26)
        : base.onPrimaryFixedVariant,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: colors,
    scaffoldBackgroundColor: colors.surface,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w800,
        fontSize: 36,
        height: 44 / 36,
        letterSpacing: -0.6,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w800,
        fontSize: 28,
        height: 36 / 28,
        letterSpacing: -0.4,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w700,
        fontSize: 20,
        height: 28 / 20,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 24 / 16,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 24 / 16),
      bodyMedium: TextStyle(fontSize: 14, height: 20 / 14),
      bodySmall: TextStyle(fontSize: 12, height: 16 / 12),
      labelSmall: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 10,
        height: 14 / 10,
        fontWeight: FontWeight.w700,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: dark ? colors.primaryContainer : const Color(0xffe6f4e9),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        );
      }),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Plus Jakarta Sans',
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: dark ? 0 : 1,
      color: dark ? colors.surfaceContainerLow : Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}
