import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/parties/domain/entities/party_entity.dart';
import 'package:kaizen_auto/features/parties/presentation/utils/parties_formatters.dart';

/// Displays either a locked invoice banner or a dropdown for open invoices.
class PaymentInvoiceSelector extends StatelessWidget {
  const PaymentInvoiceSelector({
    required this.isLocked,
    required this.openInvoices,
    required this.selectedInvoice,
    required this.onChanged,
    super.key,
  });

  final bool isLocked;
  final List<PartyInvoiceSummary> openInvoices;
  final PartyInvoiceSummary selectedInvoice;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (isLocked || openInvoices.length == 1) {
      return _SelectedInvoiceBanner(invoice: selectedInvoice);
    }

    final theme = Theme.of(context);
    return DropdownButtonFormField<int>(
      initialValue: selectedInvoice.id,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'اختر الفاتورة'),
      items: openInvoices
          .map(
            (inv) => DropdownMenuItem<int>(
              value: inv.id,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    inv.invoiceNumber,
                    style: AppTypography.monoSmall.copyWith(
                      color: AppColors.deepSlateNavy,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                  Text(
                    'متبقي ${PartiesFormatters.formatCurrency(inv.remainingAmount)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.crimsonText,
                      fontFeatures: AppTypography.tabularFeatures,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
      onChanged: onChanged,
    );
  }
}

/// Highlighted banner displaying the remaining balance on the selected invoice.
class PaymentRemainingBanner extends StatelessWidget {
  const PaymentRemainingBanner({required this.maxAmount, super.key});

  final double maxAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterSm,
      ),
      decoration: BoxDecoration(
        color: AppColors.crimsonTint,
        borderRadius: AppRadii.cardMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'المتبقي على الفاتورة',
            style: theme.textTheme.labelMedium?.copyWith(
              color: AppColors.crimsonText,
            ),
          ),
          Text(
            PartiesFormatters.formatCurrency(maxAmount),
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.crimsonText,
              fontFeatures: AppTypography.tabularFeatures,
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedInvoiceBanner extends StatelessWidget {
  const _SelectedInvoiceBanner({required this.invoice});

  final PartyInvoiceSummary invoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutterMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: AppRadii.cardMd,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الفاتورة المستهدفة', style: theme.textTheme.labelSmall),
              const SizedBox(height: 2),
              Text(
                invoice.invoiceNumber,
                style: AppTypography.monoSmall.copyWith(
                  color: AppColors.deepSlateNavy,
                  fontWeight: FontWeight.w600,
                ),
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
          Text(
            PartiesFormatters.formatDate(invoice.createdAt),
            style: theme.textTheme.labelSmall,
            textDirection: TextDirection.ltr,
          ),
        ],
      ),
    );
  }
}
