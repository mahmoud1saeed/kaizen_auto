import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_detail_row.dart';

/// Totals breakdown card (subtotal, discount, final total, paid, remaining).
class InvoiceDetailsTotalsCard extends StatelessWidget {
  const InvoiceDetailsTotalsCard({super.key, required this.invoice});

  final InvoiceEntity invoice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          InvoiceDetailRow(
            label: 'المجموع الفرعي',
            value: InvoiceFormatters.formatCurrency(invoice.subtotal),
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          InvoiceDetailRow(
            label: 'الخصم',
            value: InvoiceFormatters.formatCurrency(invoice.discount),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: AppSpacing.gutterMd),
          InvoiceDetailRow(
            label: 'الإجمالي النهائي',
            value: InvoiceFormatters.formatCurrency(invoice.total),
            emphasize: true,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          InvoiceDetailRow(
            label: 'المدفوع',
            value: InvoiceFormatters.formatCurrency(invoice.paidAmount),
            valueColor: AppColors.emeraldText,
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          InvoiceDetailRow(
            label: 'المتبقي',
            value: InvoiceFormatters.formatCurrency(invoice.remainingAmount),
            valueColor: invoice.remainingAmount > 0
                ? AppColors.crimsonText
                : AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
