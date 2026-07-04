import 'package:flutter/material.dart';
import 'package:blood_group/core/constants/colors.dart';

class ThemedSnackBar {
  ThemedSnackBar._();

  static void show(
    BuildContext context,
    String message, {
    required bool isSuccess,
    required bool isWarning,
  }) {
    IconData icon;
    Color backgroundColor;
    Color textColor;
    Color borderColor;

    if (isWarning) {
      icon = Icons.warning_amber_rounded;
      backgroundColor = const Color(0xFFFEF3C7); // Premium warning yellow
      textColor = AppColors.darkCrimson;        // Dark blood red text
      borderColor = AppColors.deepBloodRed;      // Deep blood red border
    } else if (isSuccess) {
      icon = Icons.check_circle_outline_rounded;
      backgroundColor = const Color(0xFFE6F4EA); // Premium soft green
      textColor = const Color(0xFF137333);       // Premium dark green
      borderColor = const Color(0xFF137333);
    } else {
      icon = Icons.error_outline_rounded;
      backgroundColor = AppColors.softRose;      // Soft rose background
      textColor = AppColors.darkCrimson;        // Dark blood red text
      borderColor = AppColors.deepBloodRed;      // Deep blood red border
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: 1.5),
        ),
      ),
    );
  }
}
