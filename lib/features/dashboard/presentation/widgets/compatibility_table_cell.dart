import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class CompatibilityTableCell extends StatelessWidget {
  final String text;
  final bool isHeader;

  const CompatibilityTableCell(
    this.text, {
    super.key,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: isHeader
            ? AppTextStyles.cardTitleUnselected.copyWith(
                fontSize: 12,
                color: AppColors.darkCrimson,
                fontWeight: FontWeight.bold,
              )
            : AppTextStyles.cardBodyUnselected.copyWith(
                fontSize: 11,
                color: AppColors.textDark,
              ),
      ),
    );
  }
}
