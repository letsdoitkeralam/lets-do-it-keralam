// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// Informational banner explaining blood type compatibility.
/// Shown at the bottom of the Home tab for registered donors.
class BloodCompatBanner extends StatelessWidget {
  final String bloodGroup;

  const BloodCompatBanner({super.key, required this.bloodGroup});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.bloodGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.bloodRed.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: AppColors.creamBackground,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Blood Type Compatibility',
                  style:
                      AppTextStyles.cardTitleSelected.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'As a $bloodGroup donor, you can help people with compatible blood groups. View the About tab to see the match list.',
                  style:
                      AppTextStyles.cardBodySelected.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
