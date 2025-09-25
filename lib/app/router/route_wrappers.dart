import 'package:flutter/material.dart';
import 'package:adaptive_theme/adaptive_theme.dart';

import '../../core/theme/app_theme_manager.dart';
import '../../core/theme/app_theme_type.dart';

/// Wraps a subtree in the correct module theme while respecting AdaptiveTheme.
Widget wrapWithModuleTheme(BuildContext context, AppThemeType module, Widget child) {
  final mode = AdaptiveTheme.of(context).mode;
  final isDark = mode == AdaptiveThemeMode.dark ||
      (mode == AdaptiveThemeMode.system &&
          MediaQuery.of(context).platformBrightness == Brightness.dark);

  final theme = isDark
      ? AppThemeManager.getDarkTheme(module)
      : AppThemeManager.getLightTheme(module);

  return Theme(data: theme, child: child);
}
