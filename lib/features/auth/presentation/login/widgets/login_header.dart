// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// The brand header shown at the top of the Login screen.
///
/// Shows the water-drop icon, the "LifeFlow" logo, and a subtitle.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Water-drop icon badge
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.softRose,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.bloodRed.withOpacity(0.15),
              width: 2,
            ),
          ),
          child: const Icon(
            Icons.water_drop_rounded,
            size: 48,
            color: AppColors.deepBloodRed,
          ),
        ),
        const SizedBox(height: 16),

        // App name
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Lets do it ',
              style: AppTextStyles.splashTitle.copyWith(
                fontSize: 32,
                color: AppColors.darkCrimson,
              ),
            ),
            Text(
              'keralam',
              style: AppTextStyles.splashTitle.copyWith(
                fontSize: 32,
                color: AppColors.bloodRed,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Subtitle
        Text(
          'Login to continue saving lives',
          textAlign: TextAlign.center,
          style: AppTextStyles.screenSubtitle,
        ),
      ],
    );
  }
}
