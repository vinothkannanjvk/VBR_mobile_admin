import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgDarkBottom,
      primaryColor: AppColors.goldPrimary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.goldPrimary,
        secondary: AppColors.cyanNeon,
        surface: AppColors.cardBgDark,
      ),
      fontFamily: 'Poppins',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  // Card Decorations
  static BoxDecoration cardDecoration({
    Color? borderColor,
    double borderWidth = 1.2,
    double radius = 16.0,
    bool hasGlow = false,
  }) {
    return BoxDecoration(
      gradient: AppColors.cardGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? AppColors.cardBorderBlue,
        width: borderWidth,
      ),
      boxShadow: [
        if (hasGlow)
          BoxShadow(
            color: (borderColor ?? AppColors.cyanNeon).withOpacity(0.25),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  static BoxDecoration goldCardDecoration({
    double radius = 16.0,
    bool glow = true,
  }) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0E1F47), Color(0xFF09142C)],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppColors.goldBorder,
        width: 1.5,
      ),
      boxShadow: [
        if (glow)
          BoxShadow(
            color: AppColors.goldPrimary.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        BoxShadow(
          color: Colors.black.withOpacity(0.4),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

