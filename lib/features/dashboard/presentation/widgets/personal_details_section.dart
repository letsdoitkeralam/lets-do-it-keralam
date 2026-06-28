import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import 'donor_detail_item.dart';

class PersonalDetailsSection extends StatelessWidget {
  final DonorModel donor;

  const PersonalDetailsSection({super.key, required this.donor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Personal Information",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        DonorDetailItem(
          icon: Icons.phone_outlined,
          title: "Contact Number",
          value: donor.phone,
          action: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.copy_rounded, color: AppColors.textMedium, size: 20),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: donor.phone));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Phone copied to clipboard"),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        DonorDetailItem(
          icon: Icons.mail_outline,
          title: "Email Address",
          value: donor.email,
        ),
        const SizedBox(height: 12),
        DonorDetailItem(
          icon: Icons.location_on_outlined,
          title: "Primary Location",
          value: donor.location,
        ),
        const SizedBox(height: 12),
        DonorDetailItem(
          icon: Icons.hourglass_empty_rounded,
          title: "Last Donation Date",
          value: donor.lastDonationDate,
        ),
        const SizedBox(height: 12),
        DonorDetailItem(
          icon: Icons.cake_outlined,
          title: "Age Eligibility",
          value: "${donor.age} Years Old (Eligible)",
        ),
      ],
    );
  }
}
