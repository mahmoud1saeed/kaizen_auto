import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';

/// Shared label-value row used inside invoice details cards.
class InvoiceDetailRow extends StatelessWidget {
  const InvoiceDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: emphasize
              ? textTheme.titleMedium
              : textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
        ),
        const SizedBox(width: AppSpacing.gutterMd),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: (emphasize ? textTheme.headlineMedium : textTheme.titleSmall)
                ?.copyWith(
                  color: valueColor,
                  fontFeatures: AppTypography.tabularFeatures,
                ),
          ),
        ),
      ],
    );
  }
}
