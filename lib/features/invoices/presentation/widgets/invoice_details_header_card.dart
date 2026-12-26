import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_detail_row.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_status_badge.dart';

/// Optional voided banner and main invoice header metadata card.
class InvoiceDetailsHeaderCard extends StatelessWidget {
  const InvoiceDetailsHeaderCard({super.key, required this.invoice});

  final InvoiceEntity invoice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (invoice.isVoided) ...[
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.crimsonTint,
              borderRadius: AppRadii.cardLg,
              border: Border.all(
                color: AppColors.crimson.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cancel_outlined,
                  color: AppColors.crimsonText,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.gutterSm),
                Expanded(
                  child: Text(
                    'هذه الفاتورة ملغاة وتم عكس تأثيرها على المخزون',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.crimsonText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
        ],
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
          decoration: BoxDecoration(
            color: AppColors.crispWhite,
            borderRadius: AppRadii.cardLg,
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      invoice.invoiceNumber,
                      style: textTheme.headlineMedium?.copyWith(
                        fontFamily: AppTypography.monoFontFamily,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: AppSpacing.gutterXs,
                    children: [
                      InvoiceTypeBadge(type: invoice.type),
                      InvoicePaymentStatusBadge(
                        status: invoice.paymentStatus,
                        isVoided: invoice.isVoided,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              const Divider(height: 1, color: AppColors.cardBorder),
              const SizedBox(height: AppSpacing.gutterMd),
              InvoiceDetailRow(
                label: invoice.type == InvoiceDirection.sale
                    ? 'العميل'
                    : 'المورد',
                value: invoice.displayPartyName,
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              InvoiceDetailRow(
                label: 'التاريخ والوقت',
                value: InvoiceFormatters.formatDateTime(invoice.createdAt),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
