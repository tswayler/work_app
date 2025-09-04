import 'package:flutter/material.dart';

class WorkAbroadTextStyles {
  // ColorScheme-driven text (auto-contrasts in light/dark)
  static TextTheme light(ColorScheme cs) => _base(cs);
  static TextTheme dark(ColorScheme cs)  => _base(cs);

  static TextTheme _base(ColorScheme cs) {
    return TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Cocogoose',
        fontSize: 32.0,
        fontWeight: FontWeight.bold,
        color: cs.onSurface,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Cocogoose',
        fontSize: 24.0,
        fontWeight: FontWeight.bold,
        color: cs.onSurface,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'CreatoDisplay',
        fontSize: 16.0,
        fontWeight: FontWeight.normal,
        color: cs.onSurface,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'CreatoDisplay',
        fontSize: 14.0,
        fontWeight: FontWeight.normal,
        color: cs.onSurface.withOpacity(0.72), // muted
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14.0,
        fontWeight: FontWeight.w700,
        color: cs.primary, // brand blue for emphasis
      ),
    );
  }
}
