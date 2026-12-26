import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';

/// Read-only list card showing invoice line items on the details screen.
class InvoiceDetailsItemsCard extends StatelessWidget {
  const InvoiceDetailsItemsCard({super.key, required this.items});

  final List<InvoiceItemEntity> items;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('الأصناف', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.crispWhite,
            borderRadius: AppRadii.cardLg,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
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
                              items[i].productNameSnapshot,
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${InvoiceFormatters.formatQuantity(items[i].quantity)} × ${InvoiceFormatters.formatCurrency(items[i].unitPrice)}',
                              style: textTheme.labelSmall?.copyWith(
                                fontFeatures: AppTypography.tabularFeatures,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        InvoiceFormatters.formatCurrency(items[i].lineTotal),
                        style: textTheme.titleSmall?.copyWith(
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
