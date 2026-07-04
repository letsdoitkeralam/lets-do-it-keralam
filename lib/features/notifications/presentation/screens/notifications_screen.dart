// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../bloc/notifications_bloc.dart';
import '../bloc/notifications_event.dart';
import '../bloc/notifications_state.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NotificationsBloc()..add(LoadNotifications()),
      child: const NotificationsView(),
    );
  }
}

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  String _formatTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) {
      return "Just now";
    } else if (difference.inMinutes < 60) {
      final m = difference.inMinutes;
      return "$m minute${m > 1 ? 's' : ''} ago";
    } else if (difference.inHours < 24) {
      final h = difference.inHours;
      return "$h hour${h > 1 ? 's' : ''} ago";
    } else {
      final d = difference.inDays;
      return "$d day${d > 1 ? 's' : ''} ago";
    }
  }

  void _showNotificationDialog(
      BuildContext context, String title, String body) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.deepBloodRed.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.campaign_rounded,
                color: AppColors.deepBloodRed,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.deepBloodRed,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          body,
          style: AppTextStyles.cardBodyUnselected.copyWith(
            color: AppColors.textDark,
            height: 1.5,
            fontSize: 14,
          ),
        ),
        actionsPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepBloodRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        final notifications = state.notifications;
        final unreadIds = notifications
            .where((d) {
              final docId = d['docId'] as String? ?? '';
              final firestoreRead = d['isRead'] == true;
              final localRead = state.localReadIds.contains(docId);
              return !firestoreRead && !localRead && docId.isNotEmpty;
            })
            .map((d) => d['docId'] as String)
            .toList();

        final allIds = notifications
            .map((d) => d['docId'] as String? ?? '')
            .where((id) => id.isNotEmpty)
            .toList();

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
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              "Notifications",
              style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.done_all_rounded,
                  color: AppColors.darkCrimson,
                ),
                tooltip: "Mark all as read",
                onPressed: (unreadIds.isEmpty && allIds.isNotEmpty)
                    ? null
                    : allIds.isEmpty
                        ? null
                        : () {
                            context.read<NotificationsBloc>().add(
                                  MarkAllNotificationsAsRead(allIds),
                                );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                    Text("All notifications marked as read"),
                                duration: Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
              ),
            ],
          ),
          body: SafeArea(
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepBloodRed,
                    ),
                  )
                : notifications.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 80,
                              color: AppColors.textMedium.withOpacity(0.4),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No Notifications Yet",
                              style: AppTextStyles.cardTitleUnselected
                                  .copyWith(color: AppColors.textMedium),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "We'll notify you when new announcements arrive.",
                              style: AppTextStyles.cardBodyUnselected,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 16.0,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemCount: notifications.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = notifications[index];
                          final String docId = item['docId'] as String? ?? '';
                          final String title =
                              item['title'] as String? ?? 'Announcement';
                          final String body = item['body'] as String? ?? '';
                          final dateVal = item['createdAt'] != null
                              ? DateTime.tryParse(item['createdAt'].toString())
                              : null;
                          final String timeAgo = dateVal != null
                              ? _formatTimeAgo(dateVal)
                              : 'Just now';

                          final bool isRead = item['isRead'] == true ||
                              state.localReadIds.contains(docId);

                          return GestureDetector(
                            onTap: () {
                              if (!isRead && docId.isNotEmpty) {
                                context.read<NotificationsBloc>().add(
                                      MarkNotificationAsRead(docId),
                                    );
                              }
                              _showNotificationDialog(context, title, body);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isRead
                                    ? AppColors.creamCard
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isRead
                                      ? AppColors.creamAccent
                                      : AppColors.softRose.withOpacity(0.5),
                                  width: isRead ? 1 : 1.5,
                                ),
                                boxShadow: isRead
                                    ? []
                                    : [
                                        BoxShadow(
                                          color: AppColors.deepBloodRed
                                              .withOpacity(0.05),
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
                                      color: AppColors.deepBloodRed
                                          .withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.campaign_rounded,
                                      color: isRead
                                          ? AppColors.textMedium
                                          : AppColors.deepBloodRed,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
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
                                                    .copyWith(
                                                  fontSize: 15,
                                                  fontWeight: isRead
                                                      ? FontWeight.w600
                                                      : FontWeight.bold,
                                                  color: isRead
                                                      ? AppColors.darkCrimson
                                                      : AppColors.deepBloodRed,
                                                ),
                                              ),
                                            ),
                                            if (!isRead)
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.deepBloodRed,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          body,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles
                                              .cardBodyUnselected
                                              .copyWith(
                                            color: isRead
                                                ? AppColors.textMedium
                                                : AppColors.textDark,
                                            height: 1.4,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Text(
                                              timeAgo,
                                              style: AppTextStyles
                                                  .cardBodyUnselected
                                                  .copyWith(
                                                color: AppColors.textLight,
                                                fontSize: 10,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                              decoration: BoxDecoration(
                                                color: isRead
                                                    ? Colors.green
                                                        .withOpacity(0.12)
                                                    : AppColors.deepBloodRed
                                                        .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                isRead ? 'Read' : 'Unread',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w600,
                                                  color: isRead
                                                      ? Colors.green.shade700
                                                      : AppColors.deepBloodRed,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: isRead
                                        ? AppColors.textLight
                                        : AppColors.deepBloodRed,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        );
      },
    );
  }
}
