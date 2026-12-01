import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary dark background colors
  static const Color bgDarkTop = Color(0xFF040A1E);
  static const Color bgDarkMid = Color(0xFF07112C);
  static const Color bgDarkBottom = Color(0xFF020612);

  // Card background
  static const Color cardBgDark = Color(0xFF0B1736);
  static const Color cardBgLight = Color(0xFF10224D);
  static const Color cardBorderBlue = Color(0xFF1E3D75);
  static const Color cardBorderGlow = Color(0xFF00E5FF);

  // Gold colors
  static const Color goldLight = Color(0xFFFFE082);
  static const Color goldPrimary = Color(0xFFFFC107);
  static const Color goldDark = Color(0xFFD48B00);
  static const Color goldBorder = Color(0xFFE5A919);
  static const Color goldText = Color(0xFFFFD54F);

  // Neon Blue / Cyan
  static const Color cyanNeon = Color(0xFF00E5FF);
  static const Color blueAccent = Color(0xFF007BFF);
  static const Color blueGlow = Color(0xFF1E88E5);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDarkTop, bgDarkMid, bgDarkBottom],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D1B3E), Color(0xFF081229)],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFE57F), Color(0xFFFFC107), Color(0xFFD48B00)],
  );

  static const LinearGradient goldHorizontalGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFFFE57F), Color(0xFFFFC107), Color(0xFFD48B00)],
  );

  static const LinearGradient blueButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF0288D1)],
  );

  static const LinearGradient vipGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFEA79), Color(0xFFFFB800), Color(0xFFB87700)],
  );

  // Box Decorations
  static BoxDecoration cardDecoration({
    Color? borderColor,
    double borderWidth = 1.2,
    double radius = 16.0,
    bool hasGlow = false,
  }) {
    return BoxDecoration(
      gradient: cardGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? cardBorderBlue,
        width: borderWidth,
      ),
      boxShadow: [
        if (hasGlow)
          BoxShadow(
            color: (borderColor ?? cyanNeon).withOpacity(0.25),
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
        color: goldBorder,
        width: 1.5,
      ),
      boxShadow: [
        if (glow)
          BoxShadow(
            color: goldPrimary.withOpacity(0.2),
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

  // Text Styles
  static TextStyle headlineGold({double fontSize = 20, FontWeight fontWeight = FontWeight.bold}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: goldLight,
      shadows: [
        Shadow(
          color: goldPrimary.withOpacity(0.5),
          blurRadius: 8,
        ),
      ],
    );
  }

  static TextStyle titleWhite({double fontSize = 16, FontWeight fontWeight = FontWeight.w600}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: Colors.white,
    );
  }

  static TextStyle subtitleMuted({double fontSize = 12}) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: FontWeight.normal,
      color: const Color(0xFF90A4AE),
    );
  }

  static TextStyle numberDisplay({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.bold,
    Color color = goldLight,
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
}

