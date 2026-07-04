import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Urbanist',
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.white,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w600, // SemiBold
          fontSize: 24,
          color: AppColors.dark,
        ),
        titleLarge: TextStyle(
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w600, // SemiBold
          fontSize: 20,
          color: AppColors.dark,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w500, // Medium
          fontSize: 16,
          color: AppColors.dark,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w500, // Medium
          fontSize: 14,
          color: AppColors.grey,
        ),
        bodySmall: TextStyle(
          fontFamily: 'Urbanist',
          fontWeight: FontWeight.w400, // Regular
          fontSize: 12,
          color: AppColors.grey,
        ),
      ),
    );
  }
}
