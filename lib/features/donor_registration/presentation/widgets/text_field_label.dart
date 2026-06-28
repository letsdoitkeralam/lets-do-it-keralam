import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class TextFieldLabel extends StatelessWidget {
  final String text;

  const TextFieldLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
      child: Text(
        text,
        style: AppTextStyles.cardTitleUnselected.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.darkCrimson,
        ),
      ),
    );
  }
}
