import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import '../bloc/send_notification_bloc.dart';
import '../bloc/send_notification_event.dart';
import '../bloc/send_notification_state.dart';
import '../widgets/broadcast_history_shimmer.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({super.key});

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen> {
  final AdminService _adminService = AdminService.instance;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();
  int _visibleCount = 10;
  late Stream<List<Map<String, dynamic>>> _broadcastStream;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _broadcastStream = _adminService.getBroadcastNotificationsStream();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _sendNotification(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<SendNotificationBloc>().add(
          SubmitBroadcastNotification(
            title: _titleController.text.trim(),
            body: _bodyController.text.trim(),
          ),
        );
  }

  InputDecoration _buildInputDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
        color: AppColors.textLight,
        fontSize: 14,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.textMedium),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.creamAccent, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SendNotificationBloc(),
      child: BlocConsumer<SendNotificationBloc, SendNotificationState>(
        listener: (context, state) {
          if (state.isSuccess) {
            _titleController.clear();
            _bodyController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    const Text("Broadcast notification sent successfully!"),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            context.read<SendNotificationBloc>().add(
                  ClearSendNotificationStatus(),
                );
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Failed to send: ${state.errorMessage}"),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<SendNotificationBloc>().add(
                  ClearSendNotificationStatus(),
                );
          }
        },
        builder: (context, state) {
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
                "Send Notification",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(24.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Compose Broadcast Announcement",
                              style: AppTextStyles.screenTitle.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "This will send a notification banner/announcement to all users across the app.",
                              style: AppTextStyles.screenSubtitle,
                            ),
                            const SizedBox(height: 24),

                            // Title Field
                            Text(
                              "Announcement Title",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _titleController,
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 15,
                              ),
                              decoration: _buildInputDecoration(
                                "e.g. Critical Blood Needed / App Update",
                                Icons.title_rounded,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Title is required";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Body Field
                            Text(
                              "Message Body",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _bodyController,
                              maxLines: 4,
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontSize: 14,
                                color: AppColors.textDark,
                              ),
                              decoration: _buildInputDecoration(
                                "Write details of the broadcast announcement here...",
                                Icons.message_outlined,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return "Message body is required";
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 32),

                            // Send Button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.deepBloodRed,
                                  foregroundColor: AppColors.creamBackground,
                                  elevation: 4,
                                  shadowColor: AppColors.deepBloodRed
                                      .withOpacity(0.3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                onPressed: state.isSending
                                    ? null
                                    : () => _sendNotification(context),
                                child: state.isSending
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        "BROADCAST ANNOUNCEMENT",
                                        style: AppTextStyles.primaryButtonText
                                            .copyWith(
                                          fontSize: 14,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                ),
                            ),
                            const SizedBox(height: 36),

                            // Divider & Sent History Title
                            Row(
                              children: [
                                const Expanded(
                                  child: Divider(
                                    color: AppColors.creamAccent,
                                    thickness: 1.5,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: Text(
                                    "Broadcast History",
                                    style: AppTextStyles.cardBodyUnselected
                                        .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(
                                    color: AppColors.creamAccent,
                                    thickness: 1.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Stream of Broadcast History
                            StreamBuilder<List<Map<String, dynamic>>>(
                              stream: _broadcastStream,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const BroadcastHistoryShimmer();
                                }
                                final list = snapshot.data ?? [];
                                if (list.isEmpty && !(state.isSending && state.pendingTitle != null)) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24.0),
                                      child: Text(
                                        "No broadcast announcements sent yet.",
                                        style: AppTextStyles.cardBodyUnselected,
                                      ),
                                    ),
                                  );
                                }

                                final pagedList = list.take(_visibleCount).toList();

                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (state.isSending && state.pendingTitle != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: Colors.amber[50],
                                          borderRadius: BorderRadius.circular(16),
                                          border: Border.all(
                                            color: Colors.amber[400]!,
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Expanded(
                                                  child: Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          state.pendingTitle!,
                                                          style: AppTextStyles.cardTitleUnselected.copyWith(
                                                            fontSize: 14,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      const SizedBox(
                                                        width: 12,
                                                        height: 12,
                                                        child: CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          valueColor: AlwaysStoppedAnimation(Colors.amber),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  "Sending...",
                                                  style: AppTextStyles.cardBodyUnselected.copyWith(
                                                    fontSize: 11,
                                                    color: Colors.amber[850] ?? Colors.amber[900],
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              state.pendingBody ?? '',
                                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                                color: AppColors.textMedium,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: pagedList.length +
                                          (list.length > _visibleCount || _isLoadingMore ? 1 : 0),
                                      separatorBuilder: (context, index) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, index) {
                                        if (index == pagedList.length) {
                                          if (_isLoadingMore) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(vertical: 8.0),
                                              child: BroadcastHistoryShimmer(itemCount: 1),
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

                                        final item = pagedList[index];
                                        final title = item['title'] ?? 'No Title';
                                        final body = item['body'] ?? '';
                                        final dateVal = item['createdAt'] != null
                                            ? DateTime.tryParse(
                                                item['createdAt'].toString(),
                                              )
                                            : null;
                                        final dateStr = dateVal != null
                                            ? "${dateVal.day.toString().padLeft(2, '0')}/${dateVal.month.toString().padLeft(2, '0')}/${dateVal.year}"
                                            : '';

                                        return Container(
                                          padding: const EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: AppColors.creamCard,
                                            borderRadius: BorderRadius.circular(16),
                                            border: Border.all(
                                              color: AppColors.creamAccent,
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      title,
                                                      style: AppTextStyles
                                                          .cardTitleUnselected
                                                          .copyWith(fontSize: 14),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Text(
                                                    dateStr,
                                                    style: AppTextStyles
                                                        .cardBodyUnselected
                                                        .copyWith(
                                                      fontSize: 11,
                                                      color: AppColors.textLight,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                body,
                                                style: AppTextStyles
                                                    .cardBodyUnselected
                                                    .copyWith(
                                                  color: AppColors.textMedium,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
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
