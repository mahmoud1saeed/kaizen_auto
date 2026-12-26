import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/inventory/presentation/utils/inventory_formatters.dart';

/// Quantity input row with decrement and increment stepper buttons.
class ProductFormQuantityField extends StatelessWidget {
  const ProductFormQuantityField({
    required this.controller,
    required this.enabled,
    required this.onStep,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        _StepperButton(
          icon: Icons.remove,
          tooltip: 'إنقاص عدد القطع',
          onPressed: enabled ? () => onStep(-1) : null,
        ),
        const SizedBox(width: AppSpacing.gutterSm),
        Expanded(
          child: TextFormField(
            controller: controller,
            enabled: enabled,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: textTheme.titleMedium?.copyWith(
              fontFeatures: AppTypography.tabularFeatures,
            ),
            decoration: const InputDecoration(
              contentPadding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.gutterMd,
                vertical: AppSpacing.gutterSm,
              ),
            ),
            validator: (value) {
              final parsed = InventoryFormatters.parseOptionalNumber(
                value ?? '',
              );
              if (parsed == null || parsed < 0) {
                return 'أدخل كمية صحيحة';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: AppSpacing.gutterSm),
        _StepperButton(
          icon: Icons.add,
          tooltip: 'زيادة عدد القطع',
          onPressed: enabled ? () => onStep(1) : null,
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardMd,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: AppRadii.cardMd,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20, color: AppColors.deepSlateNavy),
          ),
        ),
      ),
    );
  }
}
