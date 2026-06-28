// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../screens/donor_details_screen.dart';

class DonorListItem extends StatelessWidget {
  final DonorModel donor;

  const DonorListItem({
    super.key,
    required this.donor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DonorDetailsScreen(donor: donor),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: donor.isAvailable ? AppColors.softRose : AppColors.creamAccent,
            width: donor.isAvailable ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Blood Group circular badge
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: donor.isAvailable
                    ? AppColors.darkBloodGradient
                    : LinearGradient(
                        colors: [
                          AppColors.creamDark,
                          AppColors.creamAccent,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                shape: BoxShape.circle,
                boxShadow: donor.isAvailable
                    ? [
                        BoxShadow(
                          color: AppColors.deepBloodRed.withOpacity(0.25),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              alignment: Alignment.center,
              child: Text(
                donor.bloodGroup,
                style: AppTextStyles.cardTitleSelected.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: donor.isAvailable ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Donor details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          donor.name,
                          style: AppTextStyles.cardTitleUnselected.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Availability capsule
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: donor.isAvailable
                              ? const Color(0xFF10B981).withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          donor.isAvailable ? "Available" : "Away",
                          style: AppTextStyles.cardBodyUnselected.copyWith(
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                            color: donor.isAvailable ? const Color(0xFF10B981) : Colors.grey,
                        ),
                      ),
                    ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 12, color: AppColors.textMedium),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          donor.location,
                          style: AppTextStyles.cardBodyUnselected.copyWith(
                            fontSize: 11,
                            color: AppColors.textMedium,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Age: ${donor.age} • Last: ${donor.lastDonationDate}",
                    style: AppTextStyles.cardBodyUnselected.copyWith(
                      fontSize: 10,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Minimal arrow indicator showing clickability
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textLight,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
