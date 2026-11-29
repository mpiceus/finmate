import 'package:flutter/material.dart';

abstract final class FinMateColors {
  static const babyBlue = Color(0xFF90CAF9);
  static const lighterBlue = Color(0xFFE3F2FD);
  static const surfaceMint = Color(0xFFF1FFF3);
  static const darkSurface = Color(0xFF052224);
  static const darkSurfaceDeep = Color(0xFF031314);
  static const textPrimary = Color(0xFF093030);
  static const textMuted = Color(0xFF4D5C61);
  static const primaryBlue = Color(0xFF3299FF);
  static const oceanBlue = Color(0xFF0D47A1);
  static const success = Color(0xFF00D09E);
  static const warning = Color(0xFFF4B5A4);
  static const error = Color(0xFFBA1A1A);
}

abstract final class FinMateSpacing {
  static const xs = 6.0,
      sm = 8.0,
      md = 12.0,
      lg = 16.0,
      xl = 20.0,
      xxl = 24.0,
      xxxl = 32.0;
}

abstract final class FinMateRadii {
  static const input = 18.0, card = 22.0, button = 30.0, sheet = 58.0;
}

abstract final class FinMateLayout {
  static const minTouchTarget = 48.0, maxContentWidth = 600.0;
}
