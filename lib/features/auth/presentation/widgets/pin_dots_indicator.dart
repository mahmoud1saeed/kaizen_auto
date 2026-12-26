import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Four-dot progress indicator for 4-digit PIN entry.
class PinDotsIndicator extends StatelessWidget {
  const PinDotsIndicator({
    super.key,
    required this.filledCount,
    this.length = 4,
    this.hasError = false,
  });

  final int filledCount;
  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(length, (index) {
          final isFilled = index < filledCount;
          final fillColor = hasError
              ? (isFilled ? AppColors.crimson : AppColors.crimsonTint)
              : (isFilled ? AppColors.deepSlateNavy : AppColors.crispWhite);
          final borderColor = hasError
              ? AppColors.crimson
              : (isFilled ? AppColors.deepSlateNavy : AppColors.outlineStrong);

          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.gutterSm,
            ),
            child: AnimatedContainer(
              duration: AppMotion.stateChange,
              curve: AppMotion.stateChangeCurve,
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: fillColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 1.5),
              ),
            ),
          );
        }),
      ),
    );
  }
}
