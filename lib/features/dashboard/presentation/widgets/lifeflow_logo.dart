import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';

class LifeFlowLogo extends StatelessWidget {
  final Color iconColor;
  final Color textColor;
  final double fontSize;
  final double iconSize;

  const LifeFlowLogo({
    super.key,
    this.iconColor = AppColors.creamBackground,
    this.textColor = AppColors.creamBackground,
    this.fontSize = 18,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.favorite_rounded,
          color: iconColor,
          size: iconSize,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            "Lets do it keralam",
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.splashTitle.copyWith(
              fontSize: fontSize,
              color: textColor,
              letterSpacing: 1.0,
            ),
          ),
        ),
      ],
    );
  }
}
