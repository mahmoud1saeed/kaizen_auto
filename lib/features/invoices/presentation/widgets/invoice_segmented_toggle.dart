import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Outlined segmented toggle matching `kaizen_auto_4` and `kaizen_auto_5`.
class InvoiceSegmentedToggle<T> extends StatelessWidget {
  const InvoiceSegmentedToggle({
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    super.key,
  });

  final List<InvoiceToggleOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterXs),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.gutterXs),
            Expanded(
              child: _ToggleSegment<T>(
                label: options[i].label,
                isSelected: options[i].value == selectedValue,
                textTheme: textTheme,
                onTap: () => onChanged(options[i].value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class InvoiceToggleOption<T> {
  const InvoiceToggleOption({required this.value, required this.label});

  final T value;
  final String label;
}

class _ToggleSegment<T> extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.isSelected,
    required this.textTheme,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.deepSlateNavy : Colors.transparent,
      borderRadius: AppRadii.cardMd,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardMd,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.gutterSm + 2,
            horizontal: AppSpacing.gutterMd,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(
              color: isSelected
                  ? AppColors.crispWhite
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
