import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF21295C);
  static const Color secondary = Color(0xFF1B3B6F);
  static const Color accent = Color(0xFF065A82);
  static const Color support = Color(0xFF1C7293);
  static const Color soft = Color(0xFF9EB3C2);
  static const Color actionBlue = Color(0xFF1E88E5);
  static const Color success = Color(0xFF43A047);
  static const Color surfaceMuted = Color(0xFFE0E0E0);
  static const Color textPrimary = Color(0xFF424242);
  static const Color surfaceAlt = Color(0xFFFAFAFA);
  static const Color brandBrown = Color(0xFF6D4C41);
  static const Color brandChipBg = Color(0xFFEFE8DC);
  static const Color brandRowSelected = Color(0xFFF5F0E8);

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      Color(0xFFE8EEF3),
      Color(0xFFF5F8FA),
    ],
  );
}
