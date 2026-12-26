import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_enums.dart';
import '../utils/invoice_formatters.dart';

/// Payment status pills & partial-payment input matching `kaizen_auto_4`.
class PaymentStatusSection extends StatelessWidget {
  const PaymentStatusSection({
    required this.selectedStatus,
    required this.paidAmountController,
    required this.remainingAmount,
    required this.onStatusChanged,
    required this.onPaidAmountChanged,
    super.key,
  });

  final InvoicePaymentStatus selectedStatus;
  final TextEditingController paidAmountController;
  final double remainingAmount;
  final ValueChanged<InvoicePaymentStatus> onStatusChanged;
  final ValueChanged<double> onPaidAmountChanged;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حالة الدفع',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.deepSlateNavy,
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              for (final status in InvoicePaymentStatus.values) ...[
                if (status != InvoicePaymentStatus.values.first)
                  const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: _PaymentStatusPill(
                    status: status,
                    isSelected: status == selectedStatus,
                    onTap: () => onStatusChanged(status),
                  ),
                ),
              ],
            ],
          ),
          if (selectedStatus == InvoicePaymentStatus.partial) ...[
            const SizedBox(height: AppSpacing.gutterMd),
            const Divider(height: 1, color: AppColors.cardBorder),
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              children: [
                Text(
                  'المبلغ المدفوع',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.deepSlateNavy,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 112,
                  child: TextField(
                    controller: paidAmountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: '0',
                      contentPadding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterSm,
                      ),
                      filled: true,
                      fillColor: AppColors.crispWhite,
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.cardBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.cardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.deepSlateNavy,
                        ),
                      ),
                    ),
                    onChanged: (raw) {
                      final parsed = InvoiceFormatters.parseOptionalNumber(raw);
                      onPaidAmountChanged(parsed ?? 0);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterXs),
                Text('ج.م', style: textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.gutterMd),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('المتبقي', style: textTheme.labelMedium),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.gutterLg,
                    vertical: AppSpacing.gutterXs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.crimsonTint,
                    borderRadius: AppRadii.pill,
                  ),
                  child: Text(
                    'المتبقي: ${InvoiceFormatters.formatCurrency(remainingAmount)}',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.crimsonText,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentStatusPill extends StatelessWidget {
  const _PaymentStatusPill({
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final InvoicePaymentStatus status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (bg, border, fg) = !isSelected
        ? (
            AppColors.coolOffWhite,
            AppColors.cardBorder,
            AppColors.onSurfaceVariant,
          )
        : switch (status) {
            InvoicePaymentStatus.paid => (
              AppColors.emeraldTint,
              AppColors.emerald,
              AppColors.emeraldText,
            ),
            InvoicePaymentStatus.partial => (
              AppColors.amberTint,
              AppColors.automotiveAmber,
              AppColors.amberText,
            ),
            InvoicePaymentStatus.credit => (
              AppColors.crimsonTint,
              AppColors.crimson,
              AppColors.crimsonText,
            ),
          };

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.pill,
        side: BorderSide(color: border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.pill,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.gutterSm,
            horizontal: AppSpacing.gutterXs,
          ),
          child: Text(
            status.arabicLabel,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(color: fg),
          ),
        ),
      ),
    );
  }
}
