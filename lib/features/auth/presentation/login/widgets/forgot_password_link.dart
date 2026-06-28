import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// Right-aligned "Forgot Password?" text button shown below the password field.
///
/// [onTap] is called when the user taps the link.
class ForgotPasswordLink extends StatelessWidget {
  final VoidCallback onTap;

  const ForgotPasswordLink({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepBloodRed,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          'Forgot Password?',
          style: AppTextStyles.screenSubtitle.copyWith(
            color: AppColors.deepBloodRed,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
