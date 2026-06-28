import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// Warning banner shown under availability switch when the donor has donated recently.
class RecentDonationWarningBanner extends StatelessWidget {
  final int remainingDays;

  const RecentDonationWarningBanner({super.key, required this.remainingDays});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.softRose,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.coralRed.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: AppColors.deepBloodRed,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Donation Cool-off Active',
                  style: AppTextStyles.cardTitleUnselected.copyWith(
                    fontSize: 14,
                    color: AppColors.darkCrimson,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'You donated blood recently. Please wait $remainingDays more days before donating again to protect your health.',
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
