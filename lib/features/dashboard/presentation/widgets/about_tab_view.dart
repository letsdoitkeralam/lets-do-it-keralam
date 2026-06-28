// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import 'compatibility_table_cell.dart';

class AboutTabView extends StatelessWidget {
  const AboutTabView({super.key});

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
        automaticallyImplyLeading: false,
        title: Text(
          "About Lets do it keralam",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // App Info Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.creamCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.creamAccent, width: 1),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.volunteer_activism_rounded, color: AppColors.deepBloodRed, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      "Our Mission",
                      style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Lets do it keralam is designed to build a real-time connection between voluntary blood donors and patients. By simplifying registration, active status toggles, and matching notifications, we aim to ensure blood is accessible in times of critical need.",
                      style: AppTextStyles.screenSubtitle,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Blood Compatibility Header
              Text(
                "Blood Compatibility Matrix",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                "Quick reference guide for donor/receiver compatibility.",
                style: AppTextStyles.screenSubtitle,
              ),
              const SizedBox(height: 16),

              // Compatibility Matrix Table
              Container(
                decoration: BoxDecoration(
                  color: AppColors.creamCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.creamAccent, width: 1.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Table(
                    border: TableBorder.symmetric(
                      inside: const BorderSide(color: AppColors.creamAccent, width: 1),
                    ),
                    columnWidths: const {
                      0: FlexColumnWidth(1.2),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                    },
                    children: [
                      // Header Row
                      TableRow(
                        decoration: const BoxDecoration(
                          color: AppColors.creamAccent,
                        ),
                        children: [
                          const CompatibilityTableCell("Type", isHeader: true),
                          const CompatibilityTableCell("Can Give To", isHeader: true),
                          const CompatibilityTableCell("Can Receive From", isHeader: true),
                        ],
                      ),
                      // Data Rows
                      TableRow(children: [
                        const CompatibilityTableCell("O-"),
                        const CompatibilityTableCell("Everyone (Universal)"),
                        const CompatibilityTableCell("O-"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("O+"),
                        const CompatibilityTableCell("O+, A+, B+, AB+"),
                        const CompatibilityTableCell("O-, O+"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("A-"),
                        const CompatibilityTableCell("A-, A+, AB-, AB+"),
                        const CompatibilityTableCell("O-, A-"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("A+"),
                        const CompatibilityTableCell("A+, AB+"),
                        const CompatibilityTableCell("O-, O+, A-, A+"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("B-"),
                        const CompatibilityTableCell("B-, B+, AB-, AB+"),
                        const CompatibilityTableCell("O-, B-"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("B+"),
                        const CompatibilityTableCell("B+, AB+"),
                        const CompatibilityTableCell("O-, O+, B-, B+"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("AB-"),
                        const CompatibilityTableCell("AB-, AB+"),
                        const CompatibilityTableCell("O-, A-, B-, AB-"),
                      ]),
                      TableRow(children: [
                        const CompatibilityTableCell("AB+"),
                        const CompatibilityTableCell("AB+ Only"),
                        const CompatibilityTableCell("Everyone (Universal)"),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Footer version
              Center(
                child: Column(
                  children: [
                    Text(
                      "Lets do it keralam Mobile App v1.0.0",
                      style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textLight),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Designed with ❤️ for humanity.",
                      style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textLight, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }


}
