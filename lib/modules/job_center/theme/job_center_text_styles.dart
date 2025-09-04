import 'package:flutter/material.dart';
import 'job_center_colors.dart';

class TextStyles {
  // Light Theme Text Styles
  static const TextTheme lightTextTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: 'Cocogoose',
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: AppColors.text,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Cocogoose',
      fontSize: 24.0,
      fontWeight: FontWeight.bold,
      color: AppColors.text,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'CreatoDisplay',
      fontSize: 16.0,
      fontWeight: FontWeight.normal,
      color: AppColors.text,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'CreatoDisplay',
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: AppColors.mutedText,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Roboto',
      fontSize: 14.0,
      fontWeight: FontWeight.bold,
      color: AppColors.text,
    ),
  );

  // Dark Theme Text Styles
  static const TextTheme darkTextTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: 'Cocogoose',
      fontSize: 32.0,
      fontWeight: FontWeight.bold,
      color: AppColors.darkText,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Cocogoose',
      fontSize: 24.0,
      fontWeight: FontWeight.bold,
      color: AppColors.darkText,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'CreatoDisplay',
      fontSize: 16.0,
      fontWeight: FontWeight.normal,
      color: AppColors.darkText,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'CreatoDisplay',
      fontSize: 14.0,
      fontWeight: FontWeight.normal,
      color: AppColors.darkMutedText,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Roboto',
      fontSize: 14.0,
      fontWeight: FontWeight.bold,
      color: AppColors.darkText,
    ),
  );
}
