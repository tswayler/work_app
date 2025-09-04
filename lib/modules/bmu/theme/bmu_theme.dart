import 'package:flutter/material.dart';
import 'bmu_colors.dart';
import 'bmu_text_styles.dart';

class BMUTheme {
  /// Light theme (Material 3 + exact brand red)
  static ThemeData get lightTheme {
    final base = ColorScheme.fromSeed(
      seedColor: BMUColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      // keep the exact brand red (avoid washed-out tonal shift)
      primary: BMUColors.primary,
      onPrimary: Colors.white,

      // keep your soft yellow as secondary
      secondary: BMUColors.accent,
      onSecondary: Colors.black, // good contrast on pale yellow
    );

    return _build(base);
  }

  /// Dark theme (Material 3 + exact brand red)
  static ThemeData get darkTheme {
    final base = ColorScheme.fromSeed(
      seedColor: BMUColors.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: BMUColors.primary,
      onPrimary: Colors.white,

      // still use accent in dark; text stays dark for contrast on light chip
      secondary: BMUColors.accent,
      onSecondary: Colors.black,
      background: BMUColors.darkBackground,
      surface: BMUColors.darkSurface,
    );

    return _build(base);
  }

  static ThemeData _build(ColorScheme cs) {
    final isDark = cs.brightness == Brightness.dark;
    final textTheme = isDark ? BMUTextStyles.dark(cs) : BMUTextStyles.light(cs);

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.background,
      canvasColor: cs.surface,
      textTheme: textTheme,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: cs.onSurface),
        surfaceTintColor: Colors.transparent, // prevent subtle wash/tint
        titleTextStyle: textTheme.titleMedium?.copyWith(color: cs.onSurface),
      ),

      // Cards
      cardTheme: CardTheme(
        color: cs.surface,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: cs.outlineVariant),
        ),
        surfaceTintColor: Colors.transparent, // prevent faded look
        elevation: 0,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,      // exact brand red
          foregroundColor: cs.onPrimary,    // white text on red
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          disabledBackgroundColor: cs.surfaceVariant,
          disabledForegroundColor: cs.onSurface.withOpacity(0.38),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.secondary,    // soft yellow
          foregroundColor: cs.onSecondary,  // black on yellow
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.outline),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: cs.primary),
      ),

      // Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? cs.surfaceVariant.withOpacity(.35) : cs.surfaceVariant,
        hintStyle: TextStyle(color: cs.onSurface.withOpacity(0.6)),
        labelStyle: TextStyle(color: cs.onSurface.withOpacity(0.9)),
        helperStyle: TextStyle(color: cs.onSurfaceVariant),
        errorStyle: TextStyle(color: cs.error),
        prefixIconColor: cs.onSurface.withOpacity(0.8),
        suffixIconColor: cs.onSurface.withOpacity(0.8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
      ),

      // Chips
      chipTheme: ChipThemeData(
        backgroundColor: cs.surfaceVariant,
        selectedColor: cs.secondaryContainer,
        labelStyle: TextStyle(color: cs.onSurface),
        secondaryLabelStyle: TextStyle(color: cs.onSecondaryContainer),
        side: BorderSide(color: cs.outlineVariant),
      ),

      // Lists & Dividers
      listTileTheme: ListTileThemeData(
        iconColor: cs.onSurface,
        textColor: cs.onSurface,
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant,
        thickness: .8,
      ),

      // SnackBars
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? cs.inverseSurface : cs.surface,
        contentTextStyle: TextStyle(
          color: isDark ? cs.onInverseSurface : cs.onSurface,
        ),
        actionTextColor: cs.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // BottomSheet / Dialog
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cs.surface,
        modalBackgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent, // avoid tint wash
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent, // avoid tint wash
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: cs.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
      ),
    );
  }
}
