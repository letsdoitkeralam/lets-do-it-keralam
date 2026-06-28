import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Splash Screen Styles
  static TextStyle get splashTitle => GoogleFonts.outfit(
        fontSize: 40,
        fontWeight: FontWeight.w900,
        color: AppColors.deepBloodRed,
        letterSpacing: 3.5,
      );

  static TextStyle get splashSubtitle => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textMedium,
        letterSpacing: 4.0,
      );

  // Selection Screen Styles
  static TextStyle get screenTitle => GoogleFonts.outfit(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: AppColors.darkCrimson,
        height: 1.2,
      );

  static TextStyle get screenSubtitle => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.textMedium,
        height: 1.5,
      );

  // Card Options Styles
  static TextStyle get cardTitleSelected => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.textWhite,
      );

  static TextStyle get cardTitleUnselected => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppColors.darkCrimson,
      );

  static TextStyle get cardBodySelected => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.softRose,
        height: 1.4,
      );

  static TextStyle get cardBodyUnselected => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textMedium,
        height: 1.4,
      );

  // Button Styles
  static TextStyle get primaryButtonText => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.creamBackground,
        letterSpacing: 1.2,
      );

  static TextStyle get secondaryButtonText => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.deepBloodRed,
        letterSpacing: 1.2,
      );
}
