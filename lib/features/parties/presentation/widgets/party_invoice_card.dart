import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/party_entity.dart';
import '../../domain/entities/party_enums.dart';
import '../utils/parties_formatters.dart';

/// Card representing a linked invoice inside the Party Details screen.
class PartyInvoiceCard extends StatelessWidget {
  const PartyInvoiceCard({
    required this.invoice,
    required this.onTap,
    required this.onSettle,
    super.key,
  });

  final PartyInvoiceSummary invoice;
  final VoidCallback onTap;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOpen = invoice.isOpen;

    return Material(
      color: AppColors.crispWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardLg,
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardLg,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: AppTypography.monoSmall.copyWith(
                            color: AppColors.deepSlateNavy,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          textDirection: TextDirection.ltr,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          PartiesFormatters.formatDateTime(invoice.createdAt),
                          style: theme.textTheme.labelSmall,
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                  ),
                  _InvoiceStatusBadge(invoice: invoice),
                ],
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              Row(
                children: [
                  Expanded(
                    child: _AmountColumn(
                      label: 'الإجمالي',
                      value: PartiesFormatters.formatCurrency(invoice.total),
                      valueColor: AppColors.deepSlateNavy,
                    ),
                  ),
                  Expanded(
                    child: _AmountColumn(
                      label: 'المدفوع',
                      value: PartiesFormatters.formatCurrency(
                        invoice.paidAmount,
                      ),
                      valueColor: AppColors.emeraldText,
                    ),
                  ),
                  Expanded(
                    child: _AmountColumn(
                      label: 'المتبقي',
                      value: PartiesFormatters.formatCurrency(
                        invoice.isVoided ? 0 : invoice.remainingAmount,
                      ),
                      valueColor: isOpen
                          ? AppColors.crimsonText
                          : AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (isOpen) ...[
                const SizedBox(height: AppSpacing.gutterMd),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: OutlinedButton.icon(
                    onPressed: onSettle,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.amberText,
                      side: const BorderSide(
                        color: AppColors.automotiveAmber,
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterSm,
                      ),
                      minimumSize: const Size(0, 36),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.cardMd,
                      ),
                      textStyle: theme.textTheme.labelSmall,
                    ),
                    icon: const Icon(Icons.payments_outlined, size: 16),
                    label: const Text('سداد دفعة'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceStatusBadge extends StatelessWidget {
  const _InvoiceStatusBadge({required this.invoice});

  final PartyInvoiceSummary invoice;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = invoice.isVoided
        ? (AppColors.surfaceMuted, AppColors.onSurfaceVariant, 'ملغاة')
        : switch (invoice.paymentStatus) {
            LedgerPaymentStatus.paid => (
              AppColors.emeraldTint,
              AppColors.emeraldText,
              'مدفوع',
            ),
            LedgerPaymentStatus.partial => (
              AppColors.amberTint,
              AppColors.amberText,
              'جزئي',
            ),
            LedgerPaymentStatus.credit => (
              AppColors.crimsonTint,
              AppColors.crimsonText,
              'آجل',
            ),
          };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterXs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadii.pill),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg),
      ),
    );
  }
}

class _AmountColumn extends StatelessWidget {
  const _AmountColumn({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            color: valueColor,
            fontFeatures: AppTypography.tabularFeatures,
          ),
        ),
      ],
    );
  }
}
