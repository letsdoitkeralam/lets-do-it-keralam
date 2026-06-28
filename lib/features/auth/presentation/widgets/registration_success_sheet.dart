// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import 'auth_primary_button.dart';

/// The success bottom sheet shown after a user completes registration.
///
/// Call via [showModalBottomSheet] and pass [onGetStarted] to handle
/// navigation after the sheet is dismissed.
class RegistrationSuccessSheet extends StatelessWidget {
  final VoidCallback onGetStarted;

  const RegistrationSuccessSheet({super.key, required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      decoration: const BoxDecoration(
        color: AppColors.creamBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Pull handle
          Container(
            width: 48,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.creamDark,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 32),

          // Icon badge
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.softRose,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.bloodRed.withOpacity(0.2),
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              size: 48,
              color: AppColors.deepBloodRed,
            ),
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            'Registration Successful!',
            style: AppTextStyles.screenTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Subtitle
          Text(
            'Welcome to Lets do it keralam! Your account has been created. '
            'Please complete your profile — blood group, location, and age — '
            'so you can be found by those who need you.',
            style: AppTextStyles.screenSubtitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),

          // CTA
          AuthPrimaryButton(label: 'GET STARTED', onPressed: onGetStarted),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
