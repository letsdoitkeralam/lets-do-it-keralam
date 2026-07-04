import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/complaints/data/models/complaint_model.dart';
import 'package:blood_group/core/services/donor_service.dart';
import 'package:blood_group/features/auth/data/models/registered_user_model.dart';
import '../bloc/admin_complaints_bloc.dart';
import '../bloc/admin_complaints_event.dart';
import '../bloc/admin_complaints_state.dart';
import '../widgets/complaints_shimmer.dart';

class AdminComplaintsScreen extends StatefulWidget {
  const AdminComplaintsScreen({super.key});

  @override
  State<AdminComplaintsScreen> createState() => _AdminComplaintsScreenState();
}

class _AdminComplaintsScreenState extends State<AdminComplaintsScreen> {
  int _visibleCount = 10;
  bool _isLoadingMore = false;
  int _selectedTab = 0;

  void _showComplaintDetail(BuildContext context, AdminComplaintsBloc bloc, ComplaintModel complaint) {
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

        return BlocProvider.value(
          value: bloc,
          child: Container(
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

                  // Actions Section: Warning Message, Solve, Remove User
                  if (!complaint.resolved) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.warning_amber_rounded, size: 14),
                            label: const Text("WARNING", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogCtx) => AlertDialog(
                                  backgroundColor: AppColors.creamCard,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: Text(
                                    "Confirm Warning",
                                    style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                  ),
                                  content: const Text("Are you sure you want to send a warning to this user?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogCtx),
                                      child: const Text("CANCEL"),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.deepBloodRed,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(dialogCtx);
                                        final warningController = TextEditingController();
                                        showDialog(
                                          context: context,
                                          builder: (messageCtx) => AlertDialog(
                                            backgroundColor: AppColors.creamCard,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: Text(
                                              "Warning Message",
                                              style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                            ),
                                            content: TextField(
                                              controller: warningController,
                                              maxLines: 3,
                                              decoration: const InputDecoration(
                                                hintText: "Enter warning reason...",
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(messageCtx),
                                                child: const Text("CANCEL"),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.deepBloodRed,
                                                  foregroundColor: Colors.white,
                                                ),
                                                onPressed: () {
                                                  if (warningController.text.trim().isNotEmpty) {
                                                    bloc.add(SendWarningMessage(
                                                      userId: complaint.reportedDonorId,
                                                      message: warningController.text.trim(),
                                                      complaintId: complaint.id,
                                                    ));
                                                    Navigator.pop(messageCtx);
                                                    Navigator.pop(context); // Dismiss bottom sheet
                                                  }
                                                },
                                                child: const Text("SEND"),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text("PROCEED"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF10B981),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.check_circle_outline_rounded, size: 14),
                            label: const Text("SOLVE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogCtx) => AlertDialog(
                                  backgroundColor: AppColors.creamCard,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: Text(
                                    "Solve Complaint",
                                    style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                  ),
                                  content: const Text("Are you sure you want to mark this complaint as solved?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogCtx),
                                      child: const Text("CANCEL"),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.deepBloodRed,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(dialogCtx);
                                        final solveController = TextEditingController();
                                        showDialog(
                                          context: context,
                                          builder: (solveCtx) => AlertDialog(
                                            backgroundColor: AppColors.creamCard,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: Text(
                                              "Resolution Message",
                                              style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                            ),
                                            content: TextField(
                                              controller: solveController,
                                              maxLines: 3,
                                              decoration: const InputDecoration(
                                                hintText: "Enter resolution reason...",
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(solveCtx),
                                                child: const Text("CANCEL"),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.deepBloodRed,
                                                  foregroundColor: Colors.white,
                                                ),
                                                onPressed: () {
                                                  final msg = solveController.text.trim().isNotEmpty
                                                      ? solveController.text.trim()
                                                      : "Resolved by admin";
                                                  bloc.add(ResolveComplaint(
                                                    complaintId: complaint.id,
                                                    message: msg,
                                                  ));
                                                  Navigator.pop(solveCtx);
                                                  Navigator.pop(context); // Dismiss bottom sheet
                                                },
                                                child: const Text("SOLVE"),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text("PROCEED"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepBloodRed,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: const Icon(Icons.delete_forever_rounded, size: 14),
                            label: const Text("REMOVE", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (dialogCtx) => AlertDialog(
                                  backgroundColor: AppColors.creamCard,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  title: Text(
                                    "Remove User Account",
                                    style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                  ),
                                  content: const Text(
                                    "Are you sure you want to permanently delete this user and all their donor data? This action cannot be undone.",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogCtx),
                                      child: const Text("CANCEL"),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.deepBloodRed,
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(dialogCtx);
                                        final reasonController = TextEditingController();
                                        showDialog(
                                          context: context,
                                          builder: (reasonCtx) => AlertDialog(
                                            backgroundColor: AppColors.creamCard,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            title: Text(
                                              "Removal Reason",
                                              style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
                                            ),
                                            content: TextField(
                                              controller: reasonController,
                                              maxLines: 3,
                                              decoration: const InputDecoration(
                                                hintText: "Enter removal reason...",
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(reasonCtx),
                                                child: const Text("CANCEL"),
                                              ),
                                              ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: AppColors.deepBloodRed,
                                                  foregroundColor: Colors.white,
                                                ),
                                                onPressed: () {
                                                  if (reasonController.text.trim().isNotEmpty) {
                                                    bloc.add(RemoveUserAccount(
                                                      userId: complaint.reportedDonorId,
                                                      reason: reasonController.text.trim(),
                                                    ));
                                                    Navigator.pop(reasonCtx);
                                                    Navigator.pop(context); // Dismiss bottom sheet
                                                  }
                                                },
                                                child: const Text("DELETE"),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                      child: const Text("PROCEED"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ] else if (complaint.actionMessage != null && complaint.actionMessage!.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: complaint.status == 'solved'
                            ? const Color(0xFFECFDF5)
                            : const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: complaint.status == 'solved'
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                complaint.status == 'solved'
                                    ? Icons.check_circle_rounded
                                    : Icons.cancel_rounded,
                                color: complaint.status == 'solved'
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFEF4444),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                complaint.status == 'solved'
                                    ? "Complaint Solved / Warning Sent"
                                    : "User Account Removed",
                                style: AppTextStyles.cardTitleUnselected.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: complaint.status == 'solved'
                                      ? const Color(0xFF065F46)
                                      : AppColors.deepBloodRed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            complaint.status == 'solved'
                                ? "Warning/Resolution: ${complaint.actionMessage}"
                                : "Removal Reason: ${complaint.actionMessage}",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              color: complaint.status == 'solved'
                                  ? const Color(0xFF065F46)
                                  : AppColors.deepBloodRed,
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Close Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
                        foregroundColor: AppColors.deepBloodRed,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        "DISMISS DETAILS",
                        style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14, color: AppColors.deepBloodRed),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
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
    return BlocProvider(
      create: (context) => AdminComplaintsBloc()..add(LoadComplaints()),
      child: BlocConsumer<AdminComplaintsBloc, AdminComplaintsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<AdminComplaintsBloc>().add(ClearComplaintsStatus());
          }
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<AdminComplaintsBloc>().add(ClearComplaintsStatus());
          }
        },
        builder: (context, state) {
          final bloc = context.read<AdminComplaintsBloc>();
          final allComplaints = state.complaints;
          final filteredComplaints = allComplaints.where((c) {
            if (_selectedTab == 0) {
              return !c.resolved;
            } else {
              return c.resolved;
            }
          }).toList();
          final pagedComplaints = filteredComplaints.take(_visibleCount).toList();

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
              child: Column(
                children: [
                  // Tab Row
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedTab = 0;
                            _visibleCount = 10;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _selectedTab == 0
                                      ? AppColors.deepBloodRed
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Text(
                              "Active",
                              textAlign: TextAlign.center,
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 14,
                                color: _selectedTab == 0
                                    ? AppColors.deepBloodRed
                                    : AppColors.textMedium,
                                fontWeight: _selectedTab == 0
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedTab = 1;
                            _visibleCount = 10;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _selectedTab == 1
                                      ? AppColors.deepBloodRed
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Text(
                              "Solved / Removed",
                              textAlign: TextAlign.center,
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 14,
                                color: _selectedTab == 1
                                    ? AppColors.deepBloodRed
                                    : AppColors.textMedium,
                                fontWeight: _selectedTab == 1
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: state.isLoading
                        ? const ComplaintsShimmer(itemCount: 4)
                        : filteredComplaints.isEmpty
                            ? Center(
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
                                      _selectedTab == 0
                                          ? "No active complaints reported yet!"
                                          : "No solved/removed complaints yet!",
                                      style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 16, color: AppColors.darkCrimson),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _selectedTab == 0
                                          ? "All donors are behaving perfectly."
                                          : "Solved or removed complaints will show here.",
                                      style: AppTextStyles.cardBodyUnselected,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(24),
                                physics: const BouncingScrollPhysics(),
                                itemCount: pagedComplaints.length +
                                    (filteredComplaints.length > _visibleCount || _isLoadingMore ? 1 : 0),
                                separatorBuilder: (context, index) => const SizedBox(height: 16),
                                itemBuilder: (context, index) {
                                  if (index == pagedComplaints.length) {
                                    if (_isLoadingMore) {
                                      return const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 8.0),
                                        child: ComplaintsShimmer(itemCount: 1),
                                      );
                                    }
                                    // See More pagination button
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                                      child: Center(
                                        child: TextButton.icon(
                                          onPressed: _isLoadingMore
                                              ? null
                                              : () async {
                                                  setState(() {
                                                    _isLoadingMore = true;
                                                  });
                                                  await Future.delayed(
                                                    const Duration(milliseconds: 650),
                                                  );
                                                  if (mounted) {
                                                    setState(() {
                                                      _visibleCount += 20;
                                                      _isLoadingMore = false;
                                                    });
                                                  }
                                                },
                                          icon: const Icon(
                                            Icons.expand_more_rounded,
                                            color: AppColors.deepBloodRed,
                                          ),
                                          label: Text(
                                            "See More",
                                            style: AppTextStyles.cardBodyUnselected.copyWith(
                                              color: AppColors.deepBloodRed,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final complaint = pagedComplaints[index];
                                  final donorName = complaint.donorDetails['name'] ?? 'Unknown Donor';
                                  final bloodGroup = complaint.donorDetails['bloodGroup'] ?? 'N/A';
                                  final dateStr = "${complaint.createdAt.day.toString().padLeft(2, '0')}/${complaint.createdAt.month.toString().padLeft(2, '0')}/${complaint.createdAt.year}";

                                  return InkWell(
                                    onTap: () => _showComplaintDetail(context, bloc, complaint),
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
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        donorName,
                                                        style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 16),
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: complaint.status == 'removed'
                                                            ? const Color(0xFFFEE2E2)
                                                            : complaint.status == 'solved'
                                                                ? const Color(0xFFD1FAE5)
                                                                : const Color(0xFFFEE2E2),
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: Text(
                                                        complaint.status == 'removed'
                                                            ? "Removed"
                                                            : complaint.status == 'solved'
                                                                ? "Solved"
                                                                : "Active",
                                                        style: TextStyle(
                                                          fontSize: 9,
                                                          fontWeight: FontWeight.bold,
                                                          color: complaint.status == 'removed'
                                                              ? AppColors.deepBloodRed
                                                              : complaint.status == 'solved'
                                                                  ? const Color(0xFF065F46)
                                                                  : AppColors.deepBloodRed,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  dateStr,
                                                  style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 11, color: AppColors.textLight),
                                                ),
                                                const SizedBox(height: 6),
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
                                                if (complaint.resolved && complaint.actionMessage != null && complaint.actionMessage!.isNotEmpty) ...[
                                                  const SizedBox(height: 8),
                                                  Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: complaint.status == 'solved'
                                                          ? const Color(0xFFECFDF5)
                                                          : const Color(0xFFFEF2F2),
                                                      borderRadius: BorderRadius.circular(8),
                                                      border: Border.all(
                                                        color: complaint.status == 'solved'
                                                            ? const Color(0xFF10B981)
                                                            : const Color(0xFFEF4444),
                                                        width: 0.5,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      complaint.status == 'solved'
                                                          ? "Warning/Resolution: ${complaint.actionMessage}"
                                                          : "Removal Reason: ${complaint.actionMessage}",
                                                      style: AppTextStyles.cardBodyUnselected.copyWith(
                                                        color: complaint.status == 'solved'
                                                            ? const Color(0xFF065F46)
                                                            : AppColors.deepBloodRed,
                                                        fontSize: 11,
                                                        fontStyle: FontStyle.italic,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
