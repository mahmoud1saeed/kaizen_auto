import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';

/// Horizontal scrollable filter pills for invoice payment status.
class InvoicesPaymentStatusFilterRow extends StatelessWidget {
  const InvoicesPaymentStatusFilterRow({
    super.key,
    required this.selectedStatus,
    required this.onSelect,
  });

  final InvoicePaymentStatus? selectedStatus;
  final ValueChanged<InvoicePaymentStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: 'الكل',
            isSelected: selectedStatus == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          for (final status in InvoicePaymentStatus.values) ...[
            _FilterPill(
              label: status.shortArabicLabel,
              isSelected: selectedStatus == status,
              onTap: () => onSelect(status),
            ),
            if (status != InvoicePaymentStatus.values.last)
              const SizedBox(width: AppSpacing.gutterSm),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected ? AppColors.automotiveAmber : AppColors.crispWhite,
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected ? AppColors.automotiveAmber : AppColors.cardBorder,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.gutterLg,
            vertical: AppSpacing.gutterXs,
          ),
          child: Center(
            child: Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppColors.crispWhite
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
