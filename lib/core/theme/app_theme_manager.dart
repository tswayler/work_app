// themes/app_theme_manager.dart
import 'package:flutter/material.dart';
import '../../modules/bmu/theme/bmu_theme.dart';
import '../../modules/job_center/theme/job_center_theme.dart';
import '../../modules/work_abroad/theme/work_abroad_theme.dart';
import 'app_theme_type.dart';

class AppThemeManager {
  static ThemeData getLightTheme(AppThemeType type) {
    switch (type) {
      case AppThemeType.jobCenter:
        return JobCenterTheme.lightTheme;
      case AppThemeType.workAbroad:
        return WorkAbroadTheme.lightTheme; // Placeholder
      case AppThemeType.bmu:
        return BMUTheme.lightTheme; // Placeholder
    }
  }

  static ThemeData getDarkTheme(AppThemeType type) {
    switch (type) {
      case AppThemeType.jobCenter:
        return JobCenterTheme.darkTheme;
      case AppThemeType.workAbroad:
        return WorkAbroadTheme.darkTheme; // Placeholder
      case AppThemeType.bmu:
        return BMUTheme.darkTheme; // Placeholder
    }
  }
}
