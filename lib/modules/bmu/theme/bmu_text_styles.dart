import 'package:flutter/material.dart';

class BMUTextStyles {
  // ColorScheme-first: always readable in light/dark
  static TextTheme light(ColorScheme cs) => _base(cs);
  static TextTheme dark(ColorScheme cs) => _base(cs);

  static TextTheme _base(ColorScheme cs) {
    return TextTheme(
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: cs.primary,
        fontFamily: 'Cocogoose',
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        color: cs.onSurface,
        fontFamily: 'CreatoDisplay',
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: cs.onSurface,
        fontFamily: 'Roboto',
      ),
    );
  }
}
