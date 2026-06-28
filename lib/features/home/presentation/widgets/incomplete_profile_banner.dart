// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// Shown on the Home tab when the logged-in user has NOT yet registered
/// as a donor (i.e. no document in the `donors` Firestore collection).
///
/// Tapping [onRegister] opens the Donor Registration form.
class RegisterAsDonorBanner extends StatelessWidget {
  final VoidCallback onRegister;

  const RegisterAsDonorBanner({super.key, required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.deepBloodRed.withOpacity(0.08),
            AppColors.softRose.withOpacity(0.18),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.bloodRed.withOpacity(0.25),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + description row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.deepBloodRed.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: AppColors.deepBloodRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Become a Donor',
                      style: AppTextStyles.cardTitleUnselected.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkCrimson,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Register your blood group, age & location to start saving lives.',
                      style: AppTextStyles.cardBodyUnselected.copyWith(
                        fontSize: 12,
                        color: AppColors.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Benefit chips
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              _Chip(label: '🩸 Save lives'),
              _Chip(label: '📍 Be found nearby'),
              _Chip(label: '✅ Free & easy'),
            ],
          ),
          const SizedBox(height: 16),

          // CTA button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepBloodRed,
                foregroundColor: AppColors.creamBackground,
                elevation: 4,
                shadowColor: AppColors.deepBloodRed.withOpacity(0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onRegister,
              icon: const Icon(Icons.app_registration_rounded, size: 18),
              label: Text(
                'REGISTER AS DONOR',
                style: AppTextStyles.primaryButtonText.copyWith(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.softRose.withOpacity(0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.bloodRed.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: AppTextStyles.cardBodyUnselected.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.darkCrimson,
        ),
      ),
    );
  }
}
