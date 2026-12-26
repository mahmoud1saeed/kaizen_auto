import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';

import '../controllers/invoices_list/invoices_list_state.dart';

/// Dark navy summary banner showing active filtered invoice count and totals.
class InvoicesSummaryBanner extends StatelessWidget {
  const InvoicesSummaryBanner({
    super.key,
    required this.typeFilter,
    required this.activeCount,
    required this.totalAmount,
    required this.remainingAmount,
  });

  final InvoiceTypeFilter typeFilter;
  final int activeCount;
  final double totalAmount;
  final double remainingAmount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final title = switch (typeFilter) {
      InvoiceTypeFilter.all => 'إجمالي الفواتير النشطة',
      InvoiceTypeFilter.sale => 'إجمالي فواتير البيع النشطة',
      InvoiceTypeFilter.purchase => 'إجمالي فواتير الشراء النشطة',
    };

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.deepSlateNavy,
        borderRadius: AppRadii.cardLg,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.crispWhite.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$activeCount فاتورة'
                  '${remainingAmount > 0 ? ' • متبقي ${InvoiceFormatters.formatCurrency(remainingAmount)}' : ''}',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.crispWhite.withValues(alpha: 0.7),
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  InvoiceFormatters.formatCurrency(totalAmount),
                  style: textTheme.displayMedium?.copyWith(
                    color: AppColors.crispWhite,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.crispWhite.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.trending_up,
              color: AppColors.crispWhite,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}
