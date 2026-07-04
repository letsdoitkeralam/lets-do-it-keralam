// ignore_for_file: deprecated_member_use

import 'package:blood_group/core/services/donor_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../../../complaints/data/models/complaint_model.dart';
import '../../../complaints/data/services/complaint_service.dart';

class DonorDetailsScreen extends StatelessWidget {
  final DonorModel donor;

  const DonorDetailsScreen({super.key, required this.donor});

  void _showReportDialog(BuildContext context) {
    final TextEditingController reasonController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    bool isSubmitting = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.creamCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Report Donor',
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkCrimson,
                ),
              ),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Please provide a reason or complaint regarding ${donor.name}. Your report helps keep the community safe.',
                      style: AppTextStyles.cardBodyUnselected.copyWith(
                        color: AppColors.textMedium,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: reasonController,
                      maxLines: 3,
                      style: AppTextStyles.screenSubtitle.copyWith(
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText:
                            'Enter reason (e.g. invalid number, bad behavior, unavailable...)',
                        hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
                          color: AppColors.textLight,
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.creamAccent,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.deepBloodRed,
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.redAccent,
                            width: 1.5,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: AppColors.deepBloodRed,
                            width: 2,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a reason';
                        }
                        if (value.trim().length < 5) {
                          return 'Reason must be at least 5 characters long';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text(
                    'CANCEL',
                    style: TextStyle(
                      color: AppColors.textMedium,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepBloodRed,
                    foregroundColor: AppColors.creamBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (formKey.currentState?.validate() ?? false) {
                            setDialogState(() => isSubmitting = true);
                            final currentUser =
                                FirebaseAuth.instance.currentUser;
                            if (currentUser == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Error: You must be logged in to report a donor.",
                                  ),
                                  backgroundColor: AppColors.deepBloodRed,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              Navigator.of(context).pop();
                              return;
                            }
                            try {
                              final reporterUser = await DonorService()
                                  .getRegisteredUser(currentUser.uid);
                              final reporterDetails = {
                                'name': reporterUser?.name ?? 'Unknown User',
                                'email':
                                    reporterUser?.email ??
                                    currentUser.email ??
                                    'N/A',
                                'phone': reporterUser?.phone ?? 'N/A',
                              };

                              final String docId = FirebaseFirestore.instance
                                  .collection('complaints')
                                  .doc()
                                  .id;
                              final complaint = ComplaintModel(
                                id: docId,
                                reportedBy: currentUser.uid,
                                reportedDonorId: donor.donorId,
                                reason: reasonController.text.trim(),
                                createdAt: DateTime.now(),
                                donorDetails: donor.toMap(),
                                reporterDetails: reporterDetails,
                              );

                              await ComplaintService().submitComplaint(
                                complaint,
                              );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Report submitted successfully!',
                                      style: AppTextStyles.cardBodySelected
                                          .copyWith(
                                            color: AppColors.creamBackground,
                                          ),
                                    ),
                                    backgroundColor: const Color(0xFF10B981),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            } catch (e) {
                              setDialogState(() => isSubmitting = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Failed to submit report: ${e.toString()}',
                                      style: AppTextStyles.cardBodySelected
                                          .copyWith(
                                            color: AppColors.creamBackground,
                                          ),
                                    ),
                                    backgroundColor: AppColors.deepBloodRed,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            }
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text('SUBMIT'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _makePhoneCall(BuildContext context) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: donor.phone.replaceAll(' ', ''),
    );
    try {
      await launchUrl(launchUri);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Unable to call: ${donor.phone}"),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    String cleanPhone = donor.phone
        .replaceAll(' ', '')
        .replaceAll('+', '')
        .replaceAll('-', '');

    if (cleanPhone.startsWith('0')) {
      cleanPhone = cleanPhone.substring(1);
    }

    if (cleanPhone.length == 10) {
      cleanPhone = '91$cleanPhone';
    }

    const String message =
        "Hi, am contacting you for enquiring about blood donation";
    final Uri whatsappUri = Uri.parse(
      "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}",
    );
    try {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Unable to open WhatsApp for: ${donor.phone}"),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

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
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkCrimson,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Donor Profile",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.creamAccent, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Large circular blood group badge
                    Container(
                      width: 80,
                      height: 80,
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
                                  color: AppColors.deepBloodRed.withOpacity(
                                    0.3,
                                  ),
                                  blurRadius: 15,
                                  offset: const Offset(0, 6),
                                ),
                              ]
                            : [],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        donor.bloodGroup,
                        style: AppTextStyles.cardTitleSelected.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: donor.isAvailable
                              ? Colors.white
                              : AppColors.textDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Donor Name
                    Text(
                      donor.name,
                      style: AppTextStyles.screenTitle.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),

                    // Availability Capsule
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: donor.isAvailable
                            ? const Color(0xFF10B981).withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        donor.isAvailable
                            ? "Available to Donate"
                            : "Currently Unavailable",
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: donor.isAvailable
                              ? const Color(0xFF10B981)
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Detail Section Header
              Text(
                "Personal Information",
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 12),

              // Details Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.creamAccent, width: 1.0),
                ),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.location_on_rounded,
                      "Location",
                      donor.location,
                    ),
                    const Divider(color: AppColors.creamAccent, height: 28),
                    _buildDetailRow(
                      Icons.cake_rounded,
                      "Age",
                      "${donor.age} Years",
                    ),
                    const Divider(color: AppColors.creamAccent, height: 28),
                    _buildDetailRow(
                      Icons.history_rounded,
                      "Last Donation Date",
                      donor.lastDonationDate,
                    ),
                    const Divider(color: AppColors.creamAccent, height: 28),
                    _buildDetailRow(
                      Icons.email_rounded,
                      "Email Address",
                      donor.email,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Action buttons row
              Row(
                children: [
                  // WhatsApp button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => _openWhatsApp(context),
                        icon: const Icon(Icons.chat_rounded, size: 20),
                        label: const Text(
                          "WhatsApp",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Call button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => _makePhoneCall(context),
                        icon: const Icon(Icons.phone_rounded, size: 20),
                        label: const Text(
                          "Call Now",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Report Donor Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepBloodRed,
                    side: const BorderSide(
                      color: AppColors.deepBloodRed,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => _showReportDialog(context),
                  icon: const Icon(Icons.report_problem_rounded, size: 20),
                  label: const Text(
                    "REPORT DONOR",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.darkCrimson, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  fontSize: 11,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
