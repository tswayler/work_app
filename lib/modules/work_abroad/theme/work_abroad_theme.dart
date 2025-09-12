import 'package:flutter/material.dart';
import 'work_abroad_colors.dart';
import 'work_abroad_text_styles.dart';

/// Extra brand colors that aren't part of Material's ColorScheme.
/// Use this for special surfaces like dark-mode Sliver headers.
@immutable
class WorkAbroadExtraColors extends ThemeExtension<WorkAbroadExtraColors> {
  final Color darkHeaderBlue; // deep, high-contrast blue for dark mode headers
  final Color lightHeaderBlend; // subtle blend for light mode headers

  const WorkAbroadExtraColors({
    required this.darkHeaderBlue,
    required this.lightHeaderBlend,
  });

  @override
  WorkAbroadExtraColors copyWith({
    Color? darkHeaderBlue,
    Color? lightHeaderBlend,
  }) {
    return WorkAbroadExtraColors(
      darkHeaderBlue: darkHeaderBlue ?? this.darkHeaderBlue,
      lightHeaderBlend: lightHeaderBlend ?? this.lightHeaderBlend,
    );
  }

  @override
  WorkAbroadExtraColors lerp(ThemeExtension<WorkAbroadExtraColors>? other, double t) {
    if (other is! WorkAbroadExtraColors) return this;
    return WorkAbroadExtraColors(
      darkHeaderBlue: Color.lerp(darkHeaderBlue, other.darkHeaderBlue, t) ?? darkHeaderBlue,
      lightHeaderBlend: Color.lerp(lightHeaderBlend, other.lightHeaderBlend, t) ?? lightHeaderBlend,
    );
  }
}

class WorkAbroadTheme {
  /// Light theme — locked to brand blue + cyan, avoids Material's purple seed bug
  static ThemeData get lightTheme {
    final cs = ColorScheme.fromSeed(
      seedColor: WorkAbroadColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: WorkAbroadColors.primary,
      onPrimary: Colors.white,
      secondary: WorkAbroadColors.accent,
      onSecondary: Colors.black,
      background: WorkAbroadColors.background,
      surface: WorkAbroadColors.surface,
      error: WorkAbroadColors.error,
      outline: WorkAbroadColors.divider,
      surfaceVariant: WorkAbroadColors.background,
    );

    return _build(
      cs: cs,
      extras: const WorkAbroadExtraColors(
        lightHeaderBlend: Color(0x33234D9C), // 20% brand overlay
        darkHeaderBlue: WorkAbroadColors.darkAppBar,
      ),
    );
  }

  /// Dark theme — locked to brand dark blue + cyan
  static ThemeData get darkTheme {
    final cs = ColorScheme.fromSeed(
      seedColor: WorkAbroadColors.darkPrimary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: WorkAbroadColors.darkPrimary,
      onPrimary: Colors.white,
      secondary: WorkAbroadColors.darkAccent,
      onSecondary: Colors.black,
      background: WorkAbroadColors.darkBackground,
      surface: WorkAbroadColors.darkSurface,
      error: WorkAbroadColors.darkError,
      outline: WorkAbroadColors.darkDivider,
      surfaceVariant: WorkAbroadColors.darkSurface,
    );

    return _build(
      cs: cs,
      extras: const WorkAbroadExtraColors(
        darkHeaderBlue: WorkAbroadColors.darkAppBar,
        lightHeaderBlend: Color(0x33234D9C),
      ),
    );
  }

  static ThemeData _build({
    required ColorScheme cs,
    required WorkAbroadExtraColors extras,
  }) {
    final isDark = cs.brightness == Brightness.dark;
    final textTheme = isDark
        ? WorkAbroadTextStyles.dark(cs)
        : WorkAbroadTextStyles.light(cs);

    return ThemeData(
      useMaterial3: true,
      brightness: cs.brightness,
      colorScheme: cs,
      textTheme: textTheme,
      scaffoldBackgroundColor: cs.background,
      canvasColor: cs.surface,
      extensions: <ThemeExtension<dynamic>>[extras],

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        centerTitle: true,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: cs.onSurface),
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
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cs.primary,
          foregroundColor: cs.onPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          disabledBackgroundColor: cs.surfaceVariant,
          disabledForegroundColor: cs.onSurface.withOpacity(0.38),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: cs.secondary,
          foregroundColor: cs.onSecondary,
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

      // List & Divider
      listTileTheme: ListTileThemeData(
        iconColor: cs.onSurface,
        textColor: cs.onSurface,
      ),
      dividerTheme: DividerThemeData(
        color: cs.outlineVariant,
        thickness: .8,
      ),

      // SnackBar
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
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: cs.onSurface),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cs.onSurface),
      ),
    );
  }
}
