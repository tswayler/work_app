import 'package:flutter/material.dart';

class WorkAbroadColors {
  // Brand (seed) + accents
  static const Color primary = Color(0xFF234D9C);   // Deep brand blue
  static const Color accent  = Color(0xFF00B2E3);   // Cyan accent

  // Light fallbacks
  static const Color surface    = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF4F9FC);
  static const Color text       = Color(0xFF1A1A4B);
  static const Color mutedText  = Color(0xFF5F6C7B);
  static const Color divider    = Color(0xFFDBE3EC);
  static const Color error      = Color(0xFFEF5350);

  // Dark fallbacks
  static const Color darkPrimary    = Color(0xFF133563);   // Default dark blue
  static const Color darkAccent     = Color(0xFF00CFFF);
  static const Color darkSurface    = Color(0xFF1E1E1E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkText       = Color(0xFFE0E0E0);
  static const Color darkMutedText  = Color(0xFFB0BEC5);
  static const Color darkDivider    = Color(0xFF2A2A2A);
  static const Color darkError      = Color(0xFFEF9A9A);

  // 🔹 Extra: deeper blue for dark-mode AppBars / Sliver headers
  static const Color darkAppBar = Color(0xFF0D2A52); // Almost navy, stronger contrast
}

