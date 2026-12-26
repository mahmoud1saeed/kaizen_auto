import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/presentation/utils/dashboard_formatters.dart';

/// Recent non-voided invoices section matching `kaizen_auto_1/code.html`.
class DashboardRecentInvoicesSection extends StatelessWidget {
  const DashboardRecentInvoicesSection({
    required this.invoices,
    required this.onViewAll,
    required this.onInvoiceTap,
    super.key,
  });

  final List<RecentInvoiceItem> invoices;
  final VoidCallback onViewAll;
  final ValueChanged<int> onInvoiceTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('آخر الفواتير', style: textTheme.titleMedium),
            InkWell(
              onTap: onViewAll,
              borderRadius: AppRadii.cardSm,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterXs,
                  vertical: 2,
                ),
                child: Text('السجل', style: textTheme.labelMedium),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (invoices.isEmpty)
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.crispWhite,
              borderRadius: AppRadii.cardMd,
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.onSurfaceVariant,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'لا توجد فواتير مسجلة بعد',
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < invoices.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
                _RecentInvoiceCard(
                  invoice: invoices[i],
                  onTap: () => onInvoiceTap(invoices[i].id),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _RecentInvoiceCard extends StatelessWidget {
  const _RecentInvoiceCard({required this.invoice, required this.onTap});

  final RecentInvoiceItem invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final displayNumber = invoice.invoiceNumber.startsWith('#')
        ? invoice.invoiceNumber
        : '#${invoice.invoiceNumber}';
    final (bg, fg, label) = switch (invoice.paymentStatus) {
      DashboardPaymentStatus.paid => (
        AppColors.emeraldTint,
        AppColors.emeraldText,
        'مدفوع',
      ),
      DashboardPaymentStatus.partial => (
        AppColors.amberTint,
        AppColors.amberText,
        'دفع جزئي',
      ),
      DashboardPaymentStatus.credit => (
        AppColors.crimsonTint,
        AppColors.crimsonText,
        'آجل',
      ),
    };

    return Material(
      color: AppColors.crispWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardMd,
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            invoice.displayPartyName,
                            style: textTheme.titleSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.gutterXs,
                          ),
                          child: Text(
                            '•',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Text(
                          DashboardFormatters.formatDate(invoice.createdAt),
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Wrap(
                      spacing: AppSpacing.gutterSm,
                      runSpacing: AppSpacing.gutterXs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          DashboardFormatters.formatCurrency(invoice.total),
                          style: textTheme.labelMedium?.copyWith(
                            fontFeatures: AppTypography.tabularFeatures,
                          ),
                        ),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            displayNumber,
                            style: AppTypography.monoSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadii.pill,
                ),
                child: Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
