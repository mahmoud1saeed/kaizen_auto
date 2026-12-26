import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';

/// Recorded payments list card on the invoice details screen.
class InvoiceDetailsPaymentsCard extends StatelessWidget {
  const InvoiceDetailsPaymentsCard({super.key, required this.payments});

  final List<InvoicePaymentEntity> payments;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الدفعات المسجلة', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.crispWhite,
            borderRadius: AppRadii.cardLg,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              for (var i = 0; i < payments.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, color: AppColors.cardBorder),
                Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              payments[i].note ?? 'دفعة مسجلة',
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              InvoiceFormatters.formatDateTime(
                                payments[i].paidAt,
                              ),
                              style: textTheme.labelSmall?.copyWith(
                                fontFeatures: AppTypography.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        InvoiceFormatters.formatCurrency(payments[i].amount),
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.emeraldText,
                          fontFeatures: AppTypography.tabularFeatures,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
