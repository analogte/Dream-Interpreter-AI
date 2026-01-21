import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors - Mystical Night Theme
  static const Color primary = Color(0xFF4A148C); // Deep Purple
  static const Color primaryLight = Color(0xFF7B1FA2);
  static const Color primaryDark = Color(0xFF311B92);

  // Secondary Colors - Gold Accent
  static const Color secondary = Color(0xFFFFD700); // Gold
  static const Color secondaryLight = Color(0xFFFFE066);
  static const Color secondaryDark = Color(0xFFFFB300);

  // Background Colors
  static const Color background = Color(0xFF0D0D1A);
  static const Color backgroundGradientStart = Color(0xFF1A0A2E);
  static const Color backgroundGradientEnd = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF1E1E2E);
  static const Color surfaceLight = Color(0xFF2A2A3E);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textMuted = Color(0xFF707070);
  static const Color textGold = Color(0xFFFFD700);

  // Accent Colors
  static const Color moonYellow = Color(0xFFFFF8E1);
  static const Color starWhite = Color(0xFFFFFFFD);
  static const Color mysticPurple = Color(0xFF9C27B0);
  static const Color dreamBlue = Color(0xFF3F51B5);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);

  // Card Colors
  static const Color cardBackground = Color(0xFF1E1E2E);
  static const Color cardBorder = Color(0xFF3A3A4A);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFF2A2A3E);
  static const Color shimmerHighlight = Color(0xFF3A3A4E);

  // Gradient for main background
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundGradientStart, backgroundGradientEnd],
  );

  // Gradient for cards
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A1B3D), Color(0xFF1E1E2E)],
  );

  // Gradient for buttons
  static const LinearGradient buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [secondary, secondaryDark],
  );
}
