import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/core/services/donor_service.dart';
import 'package:blood_group/features/auth/data/models/registered_user_model.dart';
import 'package:blood_group/features/donor_registration/data/models/donor_model.dart';

class AdminUserDetailScreen extends StatelessWidget {
  final RegisteredUserModel user;

  const AdminUserDetailScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: AppColors.creamBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkCrimson,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "User Details",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Header Avatar/Intro Card
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: user.isDonor
                              ? AppColors.deepBloodRed
                              : AppColors.textLight.withOpacity(0.5),
                          width: 2.5,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: user.isDonor
                            ? AppColors.softRose
                            : AppColors.creamAccent,
                        child: Icon(
                          user.isDonor
                              ? Icons.water_drop_rounded
                              : Icons.person_rounded,
                          color: user.isDonor
                              ? AppColors.deepBloodRed
                              : AppColors.textMedium,
                          size: 40,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user.name,
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: user.isDonor
                            ? AppColors.deepBloodRed
                            : AppColors.textMedium.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        user.isDonor ? "DONOR" : "BASIC USER",
                        style: AppTextStyles.cardBodySelected.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: user.isDonor
                              ? Colors.white
                              : AppColors.textDark,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Basic Account Info Section
              Text(
                "ACCOUNT INFORMATION",
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMedium,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.creamCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.creamAccent, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.creamDark.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      context,
                      Icons.mail_outline_rounded,
                      "Email Address",
                      user.email,
                    ),
                    const Divider(height: 24, color: AppColors.creamAccent),
                    _buildDetailRow(
                      context,
                      Icons.phone_outlined,
                      "Phone Number",
                      user.phone,
                      onCopy: () {
                        Clipboard.setData(ClipboardData(text: user.phone));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text("Phone number copied!"),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.deepBloodRed,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Donor Profile Section
              if (user.isDonor) ...[
                Text(
                  "DONOR PROFILE CARD",
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepBloodRed,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<DonorModel?>(
                  future: DonorService().getDonorProfile(user.uid),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      final baseColor = AppColors.creamDark;
                      final highlightColor = AppColors.creamBackground;
                      return Shimmer.fromColors(
                        baseColor: baseColor,
                        highlightColor: highlightColor,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Container(
                              width: double.infinity,
                              height: 130,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    if (snapshot.hasError || snapshot.data == null) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.softRose,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.coralRed),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.deepBloodRed,
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Failed to load complete donor profile details.",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                color: AppColors.darkCrimson,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "The user is marked as a donor, but their profile document in the 'donors' collection could not be fetched.",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontSize: 11,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    }

                    final donor = snapshot.data!;
                    final eligibilityDays = donor.daysUntilNextEligibleDonation;
                    final isEligible = !donor.hasDonatedRecently;

                    return Column(
                      children: [
                        // Donor Details Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: AppColors.darkBloodGradient,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.darkCrimson.withOpacity(0.35),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "BLOOD DONOR CARD",
                                        style: AppTextStyles.cardBodySelected
                                            .copyWith(
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.2,
                                          fontSize: 10,
                                          color: Colors.white70,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        donor.donorDisplayId,
                                        style: AppTextStyles.cardTitleSelected
                                            .copyWith(
                                          fontSize: 16,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.creamAccent,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        donor.bloodGroup,
                                        style: AppTextStyles
                                            .cardTitleUnselected
                                            .copyWith(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.deepBloodRed,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildCardColumn("AGE", "${donor.age} Yrs"),
                                  _buildCardColumn(
                                    "STATUS",
                                    donor.isAvailable
                                        ? "Available"
                                        : "Unavailable",
                                    valueColor: donor.isAvailable
                                        ? const Color(0xFF10B981)
                                        : Colors.amberAccent,
                                  ),
                                  _buildCardColumn(
                                    "VALID TILL",
                                    donor.validTill,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Divider(color: Colors.white24, height: 1),
                              const SizedBox(height: 16),
                              Text(
                                "DONOR LOCATION",
                                style: AppTextStyles.cardBodySelected.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                donor.location,
                                style: AppTextStyles.cardBodySelected.copyWith(
                                  fontSize: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Donation History & Eligibility Info Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.creamCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.creamAccent,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildDetailRow(
                                context,
                                Icons.calendar_month_outlined,
                                "Last Donation Date",
                                donor.lastDonationDate.isEmpty
                                    ? "Never or N/A"
                                    : donor.lastDonationDate,
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isEligible
                                      ? const Color(0xFFECFDF5)
                                      : AppColors.softRose,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isEligible
                                        ? const Color(0xFF059669)
                                        : AppColors.coralRed.withOpacity(0.4),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      isEligible
                                          ? Icons.check_circle_outline_rounded
                                          : Icons.warning_amber_rounded,
                                      color: isEligible
                                          ? const Color(0xFF059669)
                                          : AppColors.deepBloodRed,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isEligible
                                                ? "Eligible to Donate"
                                                : "Temporary Ineligible",
                                            style: AppTextStyles
                                                .cardTitleUnselected
                                                .copyWith(
                                              fontSize: 13,
                                              color: isEligible
                                                  ? const Color(0xFF065F46)
                                                  : AppColors.darkCrimson,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            isEligible
                                                ? "This donor has not donated within the last 90 days and is fit to donate."
                                                : "Donated recently. Eligible to donate in $eligibilityDays days.",
                                            style: AppTextStyles
                                                .cardBodyUnselected
                                                .copyWith(
                                              fontSize: 11,
                                              color: isEligible
                                                  ? const Color(0xFF047857)
                                                  : AppColors.textMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardColumn(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.cardBodySelected.copyWith(
            fontSize: 9,
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.cardTitleSelected.copyWith(
            fontSize: 14,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    VoidCallback? onCopy,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.textMedium, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  fontSize: 10,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        if (onCopy != null)
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(
              Icons.copy_rounded,
              color: AppColors.deepBloodRed,
              size: 18,
            ),
            onPressed: onCopy,
            tooltip: "Copy details",
          ),
      ],
    );
  }
}
