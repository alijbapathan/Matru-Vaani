import 'package:flutter/material.dart';

/// Approved Matru-Vaani colour palette (Master Build Specification v2.0, Sec 5).
class AppColors {
  AppColors._();

  static const primary = Color(0xFF7255A5);
  static const primaryDark = Color(0xFF4C3B78);
  static const lavender = Color(0xFFEDE7F8);
  static const secondaryLavender = Color(0xFFB69AE8);
  static const background = Color(0xFFF8F6FC);
  static const surface = Color(0xFFFFFFFF);
  static const primaryText = Color(0xFF30283B);
  static const secondaryText = Color(0xFF766B82);
  static const border = Color(0xFFE6E0ED);

  // Risk categories — always pair with text labels & icons, never colour alone.
  static const red = Color(0xFFB52B35);
  static const redBg = Color(0xFFFCE4E4);
  static const yellow = Color(0xFF895600);
  static const yellowBg = Color(0xFFFFF0D6);
  static const green = Color(0xFF23663B);
  static const greenBg = Color(0xFFE1F3E7);
}
