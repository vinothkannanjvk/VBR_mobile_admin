import 'package:flutter/material.dart';

class AppColors {
  // Background
  static const Color bgDarkTop = Color(0xFF040A1E);
  static const Color bgDarkMid = Color(0xFF07112C);
  static const Color bgDarkBottom = Color(0xFF020612);

  // Cards & Containers
  static const Color cardBgDark = Color(0xFF0D1B3E);
  static const Color cardBgDarker = Color(0xFF08142A);
  static const Color cardBorderBlue = Color(0xFF1E3D75);
  static const Color cardBorderGlow = Color(0xFF00E5FF);

  // Gold Accents
  static const Color goldLight = Color(0xFFFFE082);
  static const Color goldPrimary = Color(0xFFFFC107);
  static const Color goldDark = Color(0xFFD48B00);
  static const Color goldBorder = Color(0xFFE5A919);
  static const Color goldText = Color(0xFFFFD54F);

  // Neon & Electric Blue
  static const Color cyanNeon = Color(0xFF00E5FF);
  static const Color blueAccent = Color(0xFF007BFF);
  static const Color blueGlow = Color(0xFF1E88E5);
  static const Color blueDark = Color(0xFF0D47A1);

  // Text
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFF8CA3C7);
  static const Color textLightMuted = Color(0xFFC7D7F0);

  // Functional
  static const Color success = Color(0xFF00E676);
  static const Color danger = Color(0xFFFF5252);
  static const Color warning = Color(0xFFFFB300);

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgDarkTop, bgDarkMid, bgDarkBottom],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardBgDark, cardBgDarker],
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
}

