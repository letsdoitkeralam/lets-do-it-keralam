import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// "Don't have an account? Register Now" row shown at the bottom of the
/// login screen.
///
/// [onRegisterTap] is called when the user taps "Register Now".
class LoginRegisterPrompt extends StatelessWidget {
  final VoidCallback onRegisterTap;

  const LoginRegisterPrompt({super.key, required this.onRegisterTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: AppTextStyles.screenSubtitle.copyWith(
            color: AppColors.textMedium,
          ),
        ),
        GestureDetector(
          onTap: onRegisterTap,
          child: Text(
            'Register Now',
            style: AppTextStyles.screenSubtitle.copyWith(
              color: AppColors.deepBloodRed,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}
