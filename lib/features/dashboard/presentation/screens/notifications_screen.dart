// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Mock Notifications matching the LifeFlow donation theme
    final List<Map<String, dynamic>> notifications = [
      {
        "title": "Urgent Matching Request Nearby",
        "body":
            "A patient at City General Hospital requires your matching blood group urgently.",
        "time": "2 hours ago",
        "icon": Icons.emergency_share_rounded,
        "iconColor": AppColors.deepBloodRed,
        "isRead": false,
      },
      {
        "title": "Hydration Reminder",
        "body":
            "Remember to drink plenty of water and stay hydrated before donating blood.",
        "time": "1 day ago",
        "icon": Icons.water_drop_outlined,
        "iconColor": Colors.blue,
        "isRead": true,
      },
      {
        "title": "Donor ID Card Activated",
        "body":
            "Your digital Lets do it keralam donor card has been generated. Show it at centers for easy check-ins.",
        "time": "3 days ago",
        "icon": Icons.card_membership_rounded,
        "iconColor": AppColors.darkCrimson,
        "isRead": true,
      },
      {
        "title": "Welcome to Lets do it keralam!",
        "body":
            "Thank you for registering. You are now part of a life-saving community.",
        "time": "4 days ago",
        "icon": Icons.favorite_border_rounded,
        "iconColor": AppColors.deepBloodRed,
        "isRead": true,
      },
    ];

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
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("All notifications marked as read"),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      tooltip: "Mark all as read",
                    ),
                  ],
                ),
                body: SafeArea(
                  child: notifications.isEmpty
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
                                "We'll notify you when matching requests occur.",
                                style: AppTextStyles.cardBodyUnselected,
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
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = notifications[index];
                            final bool isRead = item["isRead"] as bool;

                            return Container(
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
                                              .withOpacity(0.04),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Icon circle
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: (item["iconColor"] as Color)
                                          .withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      item["icon"] as IconData,
                                      color: item["iconColor"] as Color,
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  // Notification texts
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
                                                item["title"] as String,
                                                style: AppTextStyles
                                                    .cardTitleUnselected
                                                    .copyWith(
                                                      fontSize: 15,
                                                      fontWeight: isRead
                                                          ? FontWeight.w600
                                                          : FontWeight.bold,
                                                      color: isRead
                                                          ? AppColors
                                                                .darkCrimson
                                                          : AppColors
                                                                .deepBloodRed,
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
                                          item["body"] as String,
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
                                        Text(
                                          item["time"] as String,
                                          style: AppTextStyles
                                              .cardBodyUnselected
                                              .copyWith(
                                                color: AppColors.textLight,
                                                fontSize: 10,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
            );
          }
}
