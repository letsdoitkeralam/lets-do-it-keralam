// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class BloodGroupGrid extends StatelessWidget {
  final String? selectedGroup;
  final ValueChanged<String> onChanged;

  static const List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
  ];

  const BloodGroupGrid({
    super.key,
    required this.selectedGroup,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12.0,
      runSpacing: 12.0,
      alignment: WrapAlignment.center,
      children: _bloodGroups.map((group) {
        final isSelected = selectedGroup == group;
        return GestureDetector(
          onTap: () => onChanged(group),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            width: 72,
            height: 72,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? null : AppColors.creamCard,
              gradient: isSelected ? AppColors.bloodGradient : null,
              border: Border.all(
                color: isSelected ? Colors.transparent : AppColors.creamAccent,
                width: 2,
              ),
              boxShadow: [
                if (isSelected)
                  BoxShadow(
                    color: AppColors.bloodRed.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                    spreadRadius: 1,
                  )
                else
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Text(
              group,
              style: isSelected
                  ? AppTextStyles.cardTitleSelected.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    )
                  : AppTextStyles.cardTitleUnselected.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepBloodRed,
                    ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
