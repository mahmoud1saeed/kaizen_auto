import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_status_badge.dart';

/// Outlined invoice row card displaying party name + date as the primary title
/// and `#invoiceNumber` as secondary metadata.
class InvoiceListCard extends StatelessWidget {
  const InvoiceListCard({
    required this.invoice,
    required this.onTap,
    super.key,
  });

  final InvoiceEntity invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isMuted = invoice.isVoided;
    final displayNumber = invoice.invoiceNumber.startsWith('#')
        ? invoice.invoiceNumber
        : '#${invoice.invoiceNumber}';

    return Material(
      color: AppColors.crispWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardLg,
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardLg,
        child: Opacity(
          opacity: isMuted ? 0.7 : 1,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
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
                              style: textTheme.titleSmall?.copyWith(
                                decoration: isMuted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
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
                            InvoiceFormatters.formatDate(invoice.createdAt),
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontFeatures: AppTypography.tabularFeatures,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs + 2),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterXs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          InvoiceTypeBadge(type: invoice.type),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InvoicePaymentStatusBadge(
                      status: invoice.paymentStatus,
                      isVoided: invoice.isVoided,
                    ),
                    const SizedBox(height: AppSpacing.gutterSm),
                    Text(
                      InvoiceFormatters.formatCurrency(invoice.total),
                      style: textTheme.titleMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFeatures,
                        decoration: isMuted ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (!isMuted && invoice.remainingAmount > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        'متبقي: ${InvoiceFormatters.formatCurrency(invoice.remainingAmount)}',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.crimsonText,
                          fontFeatures: AppTypography.tabularFeatures,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
