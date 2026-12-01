import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTextStyles {
  static TextStyle headlineGold({double fontSize = 20, FontWeight fontWeight = FontWeight.bold}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.goldLight,
      shadows: [
        Shadow(
          color: AppColors.goldPrimary.withOpacity(0.5),
          blurRadius: 8,
        ),
      ],
    );
  }

  static TextStyle titleWhite({double fontSize = 16, FontWeight fontWeight = FontWeight.w600}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: AppColors.textWhite,
    );
  }

  static TextStyle subtitleMuted({double fontSize = 12}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.normal,
      color: AppColors.textMuted,
    );
  }

  static TextStyle numberDisplay({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.bold,
    Color color = AppColors.goldLight,
  }) {
    return GoogleFonts.rajdhani(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: 2.0,
      color: color,
      shadows: [
        Shadow(
          color: color.withOpacity(0.5),
          blurRadius: 6,
        ),
      ],
    );
  }

  static TextStyle bodyText({double fontSize = 13, Color color = AppColors.textLightMuted}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      color: color,
      height: 1.5,
    );
  }
}

