// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class AvailabilitySwitchCard extends StatelessWidget {
  final bool isAvailable;
  final ValueChanged<bool> onAvailabilityChanged;

  const AvailabilitySwitchCard({
    super.key,
    required this.isAvailable,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isAvailable
            ? AppColors.softRose.withOpacity(0.3)
            : AppColors.creamCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAvailable ? AppColors.softRose : AppColors.creamAccent,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isAvailable ? AppColors.deepBloodRed : AppColors.creamDark,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isAvailable ? Icons.check : Icons.close_rounded,
                    color: AppColors.creamBackground,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAvailable ? "Online & Ready" : "Offline / Resting",
                        style: AppTextStyles.cardTitleUnselected.copyWith(
                          fontSize: 16,
                          color: isAvailable ? AppColors.darkCrimson : AppColors.textMedium,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isAvailable
                            ? "You will appear in receiver searches."
                            : "You are hidden from receiver searches.",
                        style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: isAvailable,
            activeColor: AppColors.deepBloodRed,
            activeTrackColor: AppColors.softRose,
            onChanged: onAvailabilityChanged,
          ),
        ],
      ),
    );
  }
}
