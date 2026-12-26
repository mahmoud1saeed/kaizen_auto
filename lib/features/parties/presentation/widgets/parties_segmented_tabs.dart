import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Reusable two-option segmented tab control matching `kaizen_auto_5`.
class PartiesSegmentedTabs<T> extends StatelessWidget {
  const PartiesSegmentedTabs({
    required this.firstValue,
    required this.firstLabel,
    required this.secondValue,
    required this.secondLabel,
    required this.selectedValue,
    required this.onSelected,
    super.key,
  });

  final T firstValue;
  final String firstLabel;
  final T secondValue;
  final String secondLabel;
  final T selectedValue;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: firstLabel,
              selected: selectedValue == firstValue,
              onTap: () => onSelected(firstValue),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentButton(
              label: secondLabel,
              selected: selectedValue == secondValue,
              onTap: () => onSelected(secondValue),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
      color: selected ? AppColors.crispWhite : AppColors.onSurfaceVariant,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
    );

    return Material(
      color: selected ? AppColors.deepSlateNavy : Colors.transparent,
      borderRadius: AppRadii.cardMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardMd,
        child: AnimatedContainer(
          duration: AppMotion.stateChange,
          curve: AppMotion.stateChangeCurve,
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.gutterSm,
            horizontal: AppSpacing.gutterMd,
          ),
          alignment: Alignment.center,
          child: Text(label, style: textStyle, maxLines: 1),
        ),
      ),
    );
  }
}
