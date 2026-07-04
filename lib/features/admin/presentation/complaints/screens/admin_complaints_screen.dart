import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:blood_group/features/complaints/data/models/complaint_model.dart';
import 'package:blood_group/core/services/donor_service.dart';
import 'package:blood_group/features/auth/data/models/registered_user_model.dart';

class AdminComplaintsScreen extends StatefulWidget {
  const AdminComplaintsScreen({super.key});

  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  final AdminService _adminService = AdminService.instance;

  void _showComplaintDetail(ComplaintModel complaint) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final details = complaint.donorDetails;
        final name = details['name'] ?? 'Unknown Donor';
        final bloodGroup = details['bloodGroup'] ?? 'N/A';
        final phone = details['phone'] ?? 'N/A';
        final email = details['email'] ?? 'N/A';
        final location = details['location'] ?? 'N/A';
        final dateStr = "${complaint.createdAt.day.toString().padLeft(2, '0')}/${complaint.createdAt.month.toString().padLeft(2, '0')}/${complaint.createdAt.year}";

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.creamBackground,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.creamDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  "Complaint Details",
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  "Reported on: $dateStr",
                  style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textLight),
                ),
                const Divider(height: 32, color: AppColors.creamAccent),
                
                // Reason Card
                Text(
                  "REASON FOR REPORT",
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.deepBloodRed,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.softRose.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.softRose, width: 1),
                  ),
                  child: Text(
                    complaint.reason,
                    style: AppTextStyles.cardBodyUnselected.copyWith(
                      color: AppColors.darkCrimson,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Donor Details Card
                Text(
                  "REPORTED DONOR INFO",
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
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.creamAccent, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow(Icons.person_outline_rounded, "Name", name),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.water_drop_outlined, "Blood Group", bloodGroup, isBlood: true),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.phone_outlined, "Phone", phone, onCopy: () {
                        Clipboard.setData(ClipboardData(text: phone));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Phone number copied to clipboard!")),
                        );
                      }),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.mail_outline_rounded, "Email", email),
                      const SizedBox(height: 12),
                      _buildDetailRow(Icons.pin_drop_outlined, "Location", location),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Reporter Details Card
                Text(
                  "REPORTED BY INFO",
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMedium,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                complaint.reporterDetails.isNotEmpty && complaint.reporterDetails['name'] != null
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.creamCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.creamAccent, width: 1.5),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow(Icons.person_outline_rounded, "Reporter Name", complaint.reporterDetails['name'] ?? 'Unknown User'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.mail_outline_rounded, "Reporter Email", complaint.reporterDetails['email'] ?? 'N/A'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.phone_outlined, "Reporter Phone", complaint.reporterDetails['phone'] ?? 'N/A', onCopy: (complaint.reporterDetails['phone'] == null || complaint.reporterDetails['phone'] == 'N/A') ? null : () {
                              Clipboard.setData(ClipboardData(text: complaint.reporterDetails['phone']));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Reporter phone number copied to clipboard!")),
                              );
                            }),
                          ],
                        ),
                      )
                    : FutureBuilder<RegisteredUserModel?>(
                        future: DonorService().getRegisteredUser(complaint.reportedBy),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Container(
                              width: double.infinity,
                              height: 80,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.creamCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.creamAccent, width: 1.5),
                              ),
                              child: const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(AppColors.deepBloodRed),
                                ),
                              ),
                            );
                          }
                          
                          final reporter = snapshot.data;
                          final reporterName = reporter?.name ?? 'Unknown User';
                          final reporterEmail = reporter?.email ?? 'N/A';
                          final reporterPhone = reporter?.phone ?? 'N/A';

                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.creamCard,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.creamAccent, width: 1.5),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDetailRow(Icons.person_outline_rounded, "Reporter Name", reporterName),
                                const SizedBox(height: 12),
                                _buildDetailRow(Icons.mail_outline_rounded, "Reporter Email", reporterEmail),
                                const SizedBox(height: 12),
                                _buildDetailRow(Icons.phone_outlined, "Reporter Phone", reporterPhone, onCopy: reporterPhone == 'N/A' ? null : () {
                                  Clipboard.setData(ClipboardData(text: reporterPhone));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Reporter phone number copied to clipboard!")),
                                  );
                                }),
                              ],
                            ),
                          );
                        },
                      ),
                const SizedBox(height: 32),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepBloodRed,
                      foregroundColor: AppColors.creamBackground,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "DISMISS DETAILS",
                      style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, {bool isBlood = false, VoidCallback? onCopy}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: isBlood ? AppColors.deepBloodRed : AppColors.textMedium, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 11, color: AppColors.textLight),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 14,
                  color: isBlood ? AppColors.deepBloodRed : AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
        if (onCopy != null)
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.copy_rounded, color: AppColors.deepBloodRed, size: 18),
            onPressed: onCopy,
          ),
      ],
    );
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
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.darkCrimson),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Complaints Management",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: StreamBuilder<List<ComplaintModel>>(
          stream: _adminService.getComplaintsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.deepBloodRed),
                ),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(
                    "Error loading complaints: ${snapshot.error}",
                    style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.deepBloodRed),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final complaints = snapshot.data ?? [];
            if (complaints.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.softRose.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified_user_rounded, color: Colors.green, size: 48),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "No complaints reported yet!",
                      style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 16, color: AppColors.darkCrimson),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "All donors are behaving perfectly.",
                      style: AppTextStyles.cardBodyUnselected,
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(24),
              physics: const BouncingScrollPhysics(),
              itemCount: complaints.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final complaint = complaints[index];
                final donorName = complaint.donorDetails['name'] ?? 'Unknown Donor';
                final bloodGroup = complaint.donorDetails['bloodGroup'] ?? 'N/A';
                final dateStr = "${complaint.createdAt.day.toString().padLeft(2, '0')}/${complaint.createdAt.month.toString().padLeft(2, '0')}/${complaint.createdAt.year}";

                return InkWell(
                  onTap: () => _showComplaintDetail(complaint),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.creamCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.creamAccent, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.creamDark.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.softRose,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            bloodGroup,
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 13,
                              color: AppColors.deepBloodRed,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      donorName,
                                      style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 16),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    dateStr,
                                    style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 11, color: AppColors.textLight),
                                  ),
                                ],
                              ),
                              complaint.reporterDetails.isNotEmpty && complaint.reporterDetails['name'] != null
                                  ? Text(
                                      "Reported by: ${complaint.reporterDetails['name']}",
                                      style: AppTextStyles.cardBodyUnselected.copyWith(
                                        fontSize: 12,
                                        color: AppColors.textMedium,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : FutureBuilder<RegisteredUserModel?>(
                                      future: DonorService().getRegisteredUser(complaint.reportedBy),
                                      builder: (context, snapshot) {
                                        final reporterName = snapshot.data?.name ?? 'Loading...';
                                        return Text(
                                          "Reported by: $reporterName",
                                          style: AppTextStyles.cardBodyUnselected.copyWith(
                                            fontSize: 12,
                                            color: AppColors.textMedium,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        );
                                      },
                                    ),
                              const SizedBox(height: 6),
                              Text(
                                complaint.reason,
                                style: AppTextStyles.cardBodyUnselected.copyWith(
                                  color: AppColors.textMedium,
                                  fontSize: 13,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
