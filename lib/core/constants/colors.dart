import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Cream White theme colors
  static const Color creamBackground = Color(0xFFFAF8F5); // Premium warm cream white
  static const Color creamCard = Color(0xFFFFFFFF);       // Clean white for cards
  static const Color creamAccent = Color(0xFFF4EFE6);     // Deeper cream for borders and shading
  static const Color creamDark = Color(0xFFEBE4D8);       // Warm grey/cream shadow borders

  // Blood Red theme colors
  static const Color bloodRed = Color(0xFFD32F2F);        // Vibrant primary blood red
  static const Color deepBloodRed = Color(0xFF9E1B1B);    // Deep premium crimson red
  static const Color darkCrimson = Color(0xFF4A0E17);     // Rich dark blood red for text/depth
  static const Color coralRed = Color(0xFFE57373);        // Bright blood-red accent for highlights
  static const Color softRose = Color(0xFFFFEBEE);         // Very soft pinkish rose for light containers

  // General UI text colors
  static const Color textDark = Color(0xFF212121);        // Near black for readable text
  static const Color textMedium = Color(0xFF666666);      // Dark grey for subtitles
  static const Color textLight = Color(0xFF9E9E9E);       // Light grey for captions
  static const Color textWhite = Color(0xFFFAFAFA);       // Near white for text on dark backgrounds

  // Gradient definitions
  static const Gradient bloodGradient = LinearGradient(
    colors: [
      deepBloodRed,
      bloodRed,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Gradient darkBloodGradient = LinearGradient(
    colors: [
      darkCrimson,
      deepBloodRed,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const Gradient creamGradient = LinearGradient(
    colors: [
      creamBackground,
      creamAccent,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
