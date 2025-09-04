import 'package:flutter/material.dart';

class BMUColors {
  // Brand seed (primary)
  static const Color primary = Color(0xFFEF3D3D); // Red

  // Legacy accents (still available if you need them)
  static const Color accent = Color(0xFFFFF8C5); // Soft yellow

  // Legacy neutrals (fallbacks; prefer ColorScheme in widgets)
  static const Color background = Color(0xFFFFF4E6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF616161);
  static const Color border = Color(0xFFE0E0E0);

  // Dark fallbacks (prefer ColorScheme in widgets)
  static const Color darkBackground = Color(0xFF1E1E1E);
  static const Color darkSurface = Color(0xFF2C2C2C);
  static const Color darkText = Color(0xFFE0E0E0);
  static const Color darkMutedText = Color(0xFFA0A0A0);
}
