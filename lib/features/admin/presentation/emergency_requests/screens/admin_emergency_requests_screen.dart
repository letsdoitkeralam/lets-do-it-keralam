import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shimmer/shimmer.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/core/services/donor_service.dart';
import 'package:blood_group/features/auth/data/models/registered_user_model.dart';
import 'package:blood_group/features/emergency_request/data/models/emergency_request_model.dart';
import 'package:blood_group/features/emergency_request/data/services/emergency_request_service.dart';
import 'package:blood_group/features/admin/presentation/users/screens/admin_user_detail_screen.dart';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:blood_group/features/notifications/data/services/onesignal_service.dart';
import 'package:blood_group/core/utils/app_talker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/emergency_requests_shimmer.dart';

class AdminEmergencyRequestsScreen extends StatefulWidget {
  const AdminEmergencyRequestsScreen({super.key});

  @override
  State<AdminEmergencyRequestsScreen> createState() =>
      _AdminEmergencyRequestsScreenState();
}

class _AdminEmergencyRequestsScreenState
    extends State<AdminEmergencyRequestsScreen> {
  final EmergencyRequestService _requestService = EmergencyRequestService();
  int _visibleCount = 15;
  late Stream<List<EmergencyRequestModel>> _requestsStream;
  bool _isLoadingMore = false;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _requestsStream = _requestService.getAllRequestsStream();
  }

  Future<void> _makeCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber.replaceAll(' ', ''),
    );
    try {
      await launchUrl(launchUri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Unable to call: $phoneNumber"),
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

  Future<void> _handleWarning(String userId, String requestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Confirm Warning",
          style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
        ),
        content: Text(
          "Are you sure you want to send a warning to this user?",
          style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: AppTextStyles.cardBodyUnselected.copyWith(
                color: AppColors.textMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepBloodRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              "Proceed",
              style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final warningController = TextEditingController();
      final sent = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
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
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                "Cancel",
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepBloodRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (warningController.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, true);
                }
              },
              child: Text(
                "Send Warning",
                style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      );

      if (sent == true && warningController.text.trim().isNotEmpty && mounted) {
        try {
          await AdminService.instance.sendEmergencyRequestWarning(
            userId: userId,
            message: warningController.text.trim(),
            requestId: requestId,
          );
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("Warning sent & request marked as solved!"),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Error: $e"),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _handleRemoveUser(String userId, String requestId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Remove User Account",
          style: AppTextStyles.cardTitleUnselected.copyWith(color: AppColors.darkCrimson),
        ),
        content: Text(
          "Are you sure you want to permanently delete this user and all their donor data? This action cannot be undone.",
          style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: AppTextStyles.cardBodyUnselected.copyWith(
                color: AppColors.textMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepBloodRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              "Proceed",
              style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final reasonController = TextEditingController();
      final deleted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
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
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                "Cancel",
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  color: AppColors.textMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.deepBloodRed,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                if (reasonController.text.trim().isNotEmpty) {
                  Navigator.pop(ctx, true);
                }
              },
              child: Text(
                "Delete",
                style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      );

      if (deleted == true && reasonController.text.trim().isNotEmpty && mounted) {
        try {
          await AdminService.instance.removeUser(userId, reasonController.text.trim());
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text("User removed successfully!"),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Error removing user: $e"),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    }
  }

  Future<void> _handleResolve(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Resolve Request",
          style: AppTextStyles.cardTitleUnselected
              .copyWith(color: AppColors.darkCrimson),
        ),
        content: Text(
          "Are you sure you want to mark this emergency request as resolved/completed?",
          style: AppTextStyles.cardBodyUnselected
              .copyWith(color: AppColors.textDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: AppTextStyles.cardBodyUnselected.copyWith(
                color: AppColors.textMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              "Resolve",
              style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _requestService.resolveRequest(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Emergency request marked as resolved!"),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error: $e"),
              backgroundColor: AppColors.deepBloodRed,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _handleSolveAndAskHelp(EmergencyRequestModel request) async {
    final option = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Solve & Ask Help",
          style: AppTextStyles.cardTitleUnselected.copyWith(
            color: AppColors.darkCrimson,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          "Send an emergency blood request notification to users before solving this request.",
          style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textDark),
        ),
        actions: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepBloodRed,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.group_work_rounded, size: 18),
                  label: Text("${request.bloodGroup} Donors Only"),
                  onPressed: () => Navigator.pop(ctx, 1),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkCrimson,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.groups_rounded, size: 18),
                  label: const Text("Send All Users"),
                  onPressed: () => Navigator.pop(ctx, 2),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, 0),
                  child: Text(
                    "Cancel",
                    style: AppTextStyles.cardBodyUnselected.copyWith(
                      color: AppColors.textMedium,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (option == null || option == 0 || !mounted) return;

    // Show loading overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.deepBloodRed),
      ),
    );

    try {
      final title = "Urgent ${request.bloodGroup} Blood Required!";
      final body = "${request.units} Unit${request.units > 1 ? 's' : ''} needed at ${request.place}.";

      // Save notification to Firestore broadcast_notifications collection
      final docId = FirebaseFirestore.instance
          .collection('broadcast_notifications')
          .doc()
          .id;
      await FirebaseFirestore.instance
          .collection('broadcast_notifications')
          .doc(docId)
          .set({
            'id': docId,
            'title': title.trim(),
            'body': body.trim(),
            'createdAt': DateTime.now().toIso8601String(),
            'isRead': false,
          });

      if (option == 1) {
        // Fetch matching donors
        final querySnapshot = await FirebaseFirestore.instance
            .collection('donors')
            .where('bloodGroup', isEqualTo: request.bloodGroup)
            .get();

        final uids = querySnapshot.docs
            .map((doc) => doc.id)
            .where((id) => id.isNotEmpty)
            .toList();

        if (uids.isNotEmpty) {
          await OneSignalService().sendTargetedNotificationToUsers(
            targetUserIds: uids,
            title: title,
            body: body,
          );
        } else {
          AppTalker.warning("OneSignalHelp", "No donors found for blood group: ${request.bloodGroup}");
        }
      } else if (option == 2) {
        // Send to all
        await OneSignalService().sendBroadcastNotification(
          title: title,
          body: body,
        );
      }

      // Mark request as resolved
      await _requestService.resolveRequest(request.id);

      // Close loading indicator
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(option == 1 
                ? "Notification sent to ${request.bloodGroup} donors & request resolved!" 
                : "Broadcast notification sent to all users & request resolved!"),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      // Close loading indicator
      if (mounted) Navigator.pop(context);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: AppColors.deepBloodRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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
          "Emergency Requests",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Tabs segment bar
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedTab = 0;
                      _visibleCount = 15; // Reset count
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
                      _visibleCount = 15; // Reset count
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
              child: StreamBuilder<List<EmergencyRequestModel>>(
                stream: _requestsStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const EmergencyRequestsShimmer();
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          "Error loading emergency requests: ${snapshot.error}",
                          style: AppTextStyles.cardBodyUnselected.copyWith(
                            color: AppColors.deepBloodRed,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final allRequests = snapshot.data ?? [];
                  final filteredRequests = allRequests.where((req) {
                    if (_selectedTab == 0) {
                      return !req.resolved;
                    } else {
                      return req.resolved;
                    }
                  }).toList();

                  if (filteredRequests.isEmpty) {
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
                            child: const Icon(
                              Icons.campaign_rounded,
                              color: AppColors.deepBloodRed,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedTab == 0
                                ? "No active emergency requests!"
                                : "No solved emergency requests!",
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 16,
                              color: AppColors.darkCrimson,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _selectedTab == 0
                                ? "No blood broadcasts are active right now."
                                : "Resolved and solved broadcasts will appear here.",
                            style: AppTextStyles.cardBodyUnselected,
                          ),
                        ],
                      ),
                    );
                  }

                  final pagedRequests = filteredRequests.take(_visibleCount).toList();

                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: pagedRequests.length +
                        (filteredRequests.length > _visibleCount || _isLoadingMore ? 1 : 0),
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      if (index == pagedRequests.length) {
                        if (_isLoadingMore) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8.0),
                            child: EmergencyRequestsShimmer(itemCount: 1),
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

                      final request = pagedRequests[index];
                      final dateStr =
                          "${request.createdAt.day.toString().padLeft(2, '0')}/${request.createdAt.month.toString().padLeft(2, '0')}/${request.createdAt.year} ${request.createdAt.hour.toString().padLeft(2, '0')}:${request.createdAt.minute.toString().padLeft(2, '0')}";

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.creamCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.creamAccent,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.creamDark.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Blood Group and status header
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: request.resolved
                                        ? AppColors.creamAccent
                                        : AppColors.softRose,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: request.resolved
                                          ? AppColors.textLight.withOpacity(0.2)
                                          : AppColors.coralRed,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      request.bloodGroup,
                                      style: AppTextStyles.cardTitleUnselected
                                          .copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: request.resolved
                                            ? AppColors.textMedium
                                            : AppColors.deepBloodRed,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${request.units} Unit${request.units > 1 ? 's' : ''} Needed",
                                        style: AppTextStyles.cardTitleUnselected
                                            .copyWith(
                                          fontSize: 16,
                                          color: request.resolved
                                              ? AppColors.textMedium
                                              : AppColors.darkCrimson,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        dateStr,
                                        style: AppTextStyles.cardBodyUnselected
                                            .copyWith(
                                          fontSize: 11,
                                          color: AppColors.textLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: request.status == 'removed'
                                        ? const Color(0xFFFEE2E2)
                                        : request.status == 'solved'
                                            ? const Color(0xFFD1FAE5)
                                            : request.resolved
                                                ? Colors.grey[200]
                                                : const Color(0xFFFEE2E2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    request.status == 'removed'
                                        ? "User Removed"
                                        : request.status == 'solved'
                                            ? "Solved"
                                            : request.resolved
                                                ? "Resolved"
                                                : "Active",
                                    style: AppTextStyles.cardBodySelected.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: request.status == 'removed'
                                          ? AppColors.deepBloodRed
                                          : request.status == 'solved'
                                              ? const Color(0xFF065F46)
                                              : request.resolved
                                                  ? Colors.grey[600]
                                                  : AppColors.deepBloodRed,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(color: AppColors.creamAccent, height: 1),
                            const SizedBox(height: 12),

                            // Location details
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.pin_drop_outlined,
                                  size: 18,
                                  color: AppColors.textMedium,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    "${request.place}, ${request.panchayat.isNotEmpty ? '${request.panchayat}, ' : ''}${request.district}, ${request.state}",
                                    style: AppTextStyles.cardBodyUnselected.copyWith(
                                      fontSize: 12,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // User Details Loader
                            FutureBuilder<RegisteredUserModel?>(
                              future: DonorService().getRegisteredUser(request.userId),
                              builder: (context, userSnapshot) {
                                if (userSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Shimmer.fromColors(
                                      baseColor: AppColors.creamDark,
                                      highlightColor: AppColors.creamBackground,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 18,
                                            height: 18,
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Container(
                                              height: 14,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }

                                final reqUser = userSnapshot.data;
                                if (reqUser == null) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Text(
                                      "Request by: Unknown User",
                                      style: AppTextStyles.cardBodyUnselected
                                          .copyWith(
                                        fontStyle: FontStyle.italic,
                                        color: AppColors.textMedium,
                                      ),
                                    ),
                                  );
                                }

                                return Row(
                                  children: [
                                    Expanded(
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  AdminUserDetailScreen(user: reqUser),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(8),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                                          child: Row(
                                            children: [
                                              const Icon(
                                                Icons.person_outline_rounded,
                                                size: 18,
                                                color: AppColors.deepBloodRed,
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  "Requested by: ${reqUser.name} (${reqUser.phone})",
                                                  style: AppTextStyles.cardBodyUnselected
                                                      .copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.deepBloodRed,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              const Icon(
                                                Icons.arrow_forward_ios_rounded,
                                                size: 10,
                                                color: AppColors.deepBloodRed,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (reqUser.phone.isNotEmpty && reqUser.phone != 'N/A') ...[
                                      const SizedBox(width: 8),
                                      Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => _makeCall(reqUser.phone),
                                          borderRadius: BorderRadius.circular(20),
                                          child: Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: AppColors.softRose.withOpacity(0.4),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.phone_rounded,
                                              size: 18,
                                              color: AppColors.deepBloodRed,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                );
                              },
                            ),

                            // Action Message Box
                            if (request.status != 'active' && request.actionMessage != null && request.actionMessage!.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: request.status == 'solved'
                                      ? const Color(0xFFECFDF5)
                                      : const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: request.status == 'solved'
                                        ? const Color(0xFF10B981)
                                        : const Color(0xFFEF4444),
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  request.status == 'solved'
                                      ? "Warning/Resolution: ${request.actionMessage}"
                                      : "Removal Reason: ${request.actionMessage}",
                                  style: AppTextStyles.cardBodyUnselected.copyWith(
                                    color: request.status == 'solved'
                                        ? const Color(0xFF065F46)
                                        : AppColors.deepBloodRed,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],

                            // Action buttons if not resolved
                            if (!request.resolved) ...[
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 44,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF10B981),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.check_circle_outline_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          "SOLVE",
                                          style: AppTextStyles.primaryButtonText.copyWith(
                                            fontSize: 11,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        onPressed: () =>
                                            _handleResolve(request.id),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: SizedBox(
                                      height: 44,
                                      child: ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.deepBloodRed,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.campaign_rounded,
                                          size: 18,
                                        ),
                                        label: Text(
                                          "SOLVE & ASK HELP",
                                          style: AppTextStyles.primaryButtonText.copyWith(
                                            fontSize: 11,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        onPressed: () =>
                                            _handleSolveAndAskHelp(request),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
