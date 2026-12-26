import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/inventory/presentation/utils/inventory_formatters.dart';

/// Label widget for product form fields with an optional required asterisk.
class ProductFormFieldLabel extends StatelessWidget {
  const ProductFormFieldLabel({
    required this.label,
    this.requiredField = false,
    super.key,
  });

  final String label;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: AppColors.deepSlateNavy);
    return Text.rich(
      TextSpan(
        text: label,
        style: style,
        children: [
          if (requiredField)
            TextSpan(
              text: ' *',
              style: style?.copyWith(color: AppColors.crimsonText),
            ),
        ],
      ),
    );
  }
}

/// Optional numeric or text input field inside the collapsible product section.
class ProductFormOptionalInput extends StatelessWidget {
  const ProductFormOptionalInput({
    required this.label,
    required this.hint,
    required this.controller,
    required this.enabled,
    this.isNumeric = false,
    this.maxLines = 1,
    super.key,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool enabled;
  final bool isNumeric;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.labelSmall),
        const SizedBox(height: AppSpacing.gutterXs),
        TextFormField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          keyboardType: isNumeric
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: isNumeric
              ? textTheme.bodyMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFeatures,
                )
              : textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterSm,
            ),
          ),
          validator: isNumeric
              ? (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = InventoryFormatters.parseOptionalNumber(value);
                  if (parsed == null || parsed < 0) {
                    return 'قيمة غير صحيحة';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }
}
