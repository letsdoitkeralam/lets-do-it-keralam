// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class TipsTabView extends StatelessWidget {
  const TipsTabView({super.key});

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
          "Donor Health Tips",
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
              Text(
                "Prepare Your Body to Save Lives",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 6),
              Text(
                "Following these healthy steps before, during, and after donating blood will make your experience smooth and comfortable.",
                style: AppTextStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),

              // Before Donation Tips
              _buildTipsCategoryCard(
                categoryTitle: "BEFORE DONATION",
                categoryColor: AppColors.deepBloodRed,
                icon: Icons.hourglass_top_rounded,
                tips: [
                  "Drink plenty of water (an extra 16 oz or 2 cups is recommended) starting the day before.",
                  "Eat a healthy, iron-rich meal. Avoid fatty foods like burgers or fries, as they can interfere with blood testing.",
                  "Get a good night's sleep (at least 7 to 8 hours) to ensure your blood pressure is stable.",
                  "Bring a valid government ID or your Lets do it keralam Donor ID Card.",
                ],
              ),
              const SizedBox(height: 20),

              // During Donation Tips
              _buildTipsCategoryCard(
                categoryTitle: "DURING DONATION",
                categoryColor: AppColors.darkCrimson,
                icon: Icons.volunteer_activism_rounded,
                tips: [
                  "Wear a comfortable shirt with sleeves that can easily roll up above your elbows.",
                  "Stay calm. Take slow, deep breaths or listen to music to help relax during the draw.",
                  "Let the staff know immediately if you feel warm, dizzy, or uncomfortable at any point.",
                ],
              ),
              const SizedBox(height: 20),

              // After Donation Tips
              _buildTipsCategoryCard(
                categoryTitle: "AFTER DONATION",
                categoryColor: AppColors.textMedium,
                icon: Icons.hourglass_bottom_rounded,
                tips: [
                  "Rest in the refreshment area for 10-15 minutes, drinking juice and eating a light snack.",
                  "Keep the adhesive bandage on your arm for at least 4 to 5 hours. Keep it clean and dry.",
                  "Avoid lifting heavy weights or performing strenuous workouts for the rest of the day.",
                  "If you feel lightheaded, sit or lie down with your feet elevated until it passes.",
                ],
              ),
              const SizedBox(height: 24),

              // Iron-rich foods reference card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.creamCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.creamAccent, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.restaurant_rounded, color: AppColors.deepBloodRed, size: 24),
                        const SizedBox(width: 10),
                        Text(
                          "Iron-Rich Foods To Eat",
                          style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 16, color: AppColors.darkCrimson),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Donating blood temporarily reduces the iron levels in your body. Rebuild your hemoglobin levels by eating foods high in iron:",
                      style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    _buildDietBullet("Spinach, Broccoli, and leafy green vegetables."),
                    _buildDietBullet("Red meat, poultry, and fish."),
                    _buildDietBullet("Beans, lentils, and iron-fortified cereals."),
                    _buildDietBullet("Pair with Vitamin C (like oranges) to boost absorption!"),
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

  Widget _buildTipsCategoryCard({
    required String categoryTitle,
    required Color categoryColor,
    required IconData icon,
    required List<String> tips,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.creamAccent, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: categoryColor.withOpacity(0.08),
              child: Row(
                children: [
                  Icon(icon, color: categoryColor, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    categoryTitle,
                    style: AppTextStyles.cardTitleUnselected.copyWith(
                      color: categoryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
            // Tips List
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: tips.map((tip) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: categoryColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            tip,
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDietBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline_rounded, color: AppColors.deepBloodRed, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
