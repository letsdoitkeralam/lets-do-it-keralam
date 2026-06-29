// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/dashboard/presentation/widgets/lifeflow_logo.dart';
import 'package:blood_group/features/donor_registration/data/models/donor_model.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';

/// The dark gradient "Digital Donor ID Card" shown on the Home tab.
///
/// Displays the donor's name, blood group, donor ID and a validity date.
class DonorIdCard extends StatelessWidget {
  final DonorModel donor;
  final VoidCallback? onTapStatus;

  const DonorIdCard({
    super.key,
    required this.donor,
    this.onTapStatus,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 210,
      decoration: BoxDecoration(
        gradient: AppColors.darkBloodGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepBloodRed.withOpacity(0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative waterdrop in background
          Positioned(
            right: -10,
            bottom: -20,
            child: Icon(
              Icons.water_drop,
              size: 160,
              color: Colors.white.withOpacity(0.06),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: logo + active badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: LifeFlowLogo(
                        fontSize: 15,
                        iconSize: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      // Handle tapping the status badge to toggle the donor's active/inactive availability
                      onTap: onTapStatus,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          // Dynamic background color based on donor availability
                          color: donor.isAvailable
                              ? Colors.white.withOpacity(0.15)
                              : Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          // Display status dynamically: ACTIVE DONOR if available, INACTIVE DONOR if offline/unavailable
                          donor.isAvailable ? 'ACTIVE DONOR' : 'INACTIVE DONOR',
                          style: AppTextStyles.cardBodySelected.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                            // Muted color text when inactive/offline
                            color: donor.isAvailable
                                ? Colors.white
                                : Colors.white.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Middle: name + blood group bubble
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            donor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitleSelected.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${donor.donorDisplayId}',
                            style: AppTextStyles.cardBodySelected.copyWith(
                              color: AppColors.creamBackground.withOpacity(0.7),
                              fontSize: 11,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Blood type bubble
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.creamBackground,
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 8),
                        ],
                      ),
                      child: Text(
                        donor.bloodGroup.isEmpty ? '?' : donor.bloodGroup,
                        style: AppTextStyles.cardTitleUnselected.copyWith(
                          fontSize: 20,
                          color: AppColors.deepBloodRed,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),

                // Footer: validity + NFC icon
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VALID TILL',
                          style: AppTextStyles.cardBodySelected.copyWith(
                            fontSize: 9,
                            color: AppColors.creamBackground.withOpacity(0.5),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          donor.validTill,
                          style: AppTextStyles.cardBodySelected.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.nfc_rounded,
                      color: AppColors.creamBackground.withOpacity(0.4),
                      size: 22,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
