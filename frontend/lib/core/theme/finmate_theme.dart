import 'package:flutter/material.dart';

import 'finmate_tokens.dart';

abstract final class FinMateTheme {
  static ThemeData light() =>
      _base(Brightness.light)
          .copyWith(scaffoldBackgroundColor: FinMateColors.babyBlue);
  static ThemeData dark() =>
      _base(Brightness.dark)
          .copyWith(scaffoldBackgroundColor: FinMateColors.darkSurfaceDeep);

  static ThemeData _base(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: FinMateColors.primaryBlue,
      brightness: brightness,
      primary: brightness == Brightness.light
          ? FinMateColors.oceanBlue
          : FinMateColors.babyBlue,
      surface: brightness == Brightness.light
          ? FinMateColors.surfaceMint
          : FinMateColors.darkSurface,
      error: brightness == Brightness.light
          ? FinMateColors.error
          : const Color(0xFFFFB4AB),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Poppins',
      textTheme: const TextTheme().copyWith(
        titleLarge: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 20,
          height: 1.1,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          height: 15 / 13,
          fontWeight: FontWeight.w300,
        ),
        bodySmall: const TextStyle(fontFamily: 'League Spartan', fontSize: 14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? FinMateColors.lighterBlue
            : FinMateColors.darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: _border(Colors.transparent),
        enabledBorder: _border(Colors.transparent),
        focusedBorder: _border(FinMateColors.primaryBlue, 2),
        errorBorder: _border(scheme.error),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(207, FinMateLayout.minTouchTarget),
          backgroundColor: FinMateColors.babyBlue,
          foregroundColor: FinMateColors.textPrimary,
          shape: const StadiumBorder(),
        ),
      ),
      cardTheme: CardThemeData(
        color: brightness == Brightness.light
            ? FinMateColors.lighterBlue
            : FinMateColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FinMateRadii.card),
        ),
      ),
    );
  }

  static OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(FinMateRadii.input),
        borderSide: BorderSide(color: color, width: width),
      );
}
