import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';

/// Subtotal, discount input, and final total card on the create invoice screen.
class CreateInvoiceTotalsCard extends StatelessWidget {
  const CreateInvoiceTotalsCard({
    super.key,
    required this.subtotal,
    required this.total,
    required this.discountController,
    required this.onDiscountChanged,
  });

  final double subtotal;
  final double total;
  final TextEditingController discountController;
  final ValueChanged<double> onDiscountChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'المجموع الفرعي',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              Text(
                InvoiceFormatters.formatCurrency(subtotal),
                style: textTheme.titleSmall?.copyWith(
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              Text(
                'الخصم',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 96,
                child: TextField(
                  controller: discountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: '0',
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.gutterSm,
                      vertical: AppSpacing.gutterXs + 2,
                    ),
                    filled: true,
                    fillColor: AppColors.coolOffWhite,
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: AppRadii.cardSm,
                      borderSide: const BorderSide(
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                  onChanged: (raw) {
                    final parsed = InvoiceFormatters.parseOptionalNumber(raw);
                    onDiscountChanged(parsed ?? 0);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              Text('ج.م', style: textTheme.labelSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الإجمالي النهائي', style: textTheme.titleMedium),
              Text(
                InvoiceFormatters.formatCurrency(total),
                style: textTheme.headlineMedium?.copyWith(
                  fontFeatures: AppTypography.tabularFeatures,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
