// -------------------- Colors --------------------
import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFFE61E8C);
  static const secondary = Color(0xFFC2187A);
  static const accentPurple = Color(0xFFA33AAE);
  static const peach = Color(0xFFF4A261);

  static const background = Color(0xFFFFF5F9);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF333333);
  static const textSecondary = Color(0xFF666666);
  static const border = Color(0xFFF2C6D9);
  static const periodColor = Color(0xFFFFB6B6);
static const fertileColor = Color(0xFFB6E1B6);
static const ovulationColor = Color(0xFF6FA3EF);

  static const primaryGradient = LinearGradient(
    colors: [primary, accentPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const softGradient = LinearGradient(
    colors: [Color(0xFFFF5DA8), Color(0xFFC84BD6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const lightPeach = Color(0xFFFFF1ED);
static const lightPink = Color(0xFFFFE9E0);
static const softWhite = Color(0xFFFFF6F0);

static const footerGradient = LinearGradient(
  colors: [accentPurple, Color(0xFF7B2C8C)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
}
