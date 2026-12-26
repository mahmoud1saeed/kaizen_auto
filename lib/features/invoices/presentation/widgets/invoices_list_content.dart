import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_list_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoices_empty_state.dart';

/// Empty states or scrollable list of filtered invoice cards.
class InvoicesListContent extends StatelessWidget {
  const InvoicesListContent({
    super.key,
    required this.invoices,
    required this.hasActiveFilters,
    required this.onClearFilters,
    required this.onCreateInvoice,
    required this.onSelectInvoice,
  });

  final List<InvoiceEntity> invoices;
  final bool hasActiveFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onCreateInvoice;
  final ValueChanged<InvoiceEntity> onSelectInvoice;

  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return hasActiveFilters
          ? InvoicesEmptyState(
              icon: Icons.search_off_outlined,
              title: 'لا توجد فواتير مطابقة',
              subtitle: 'جرّب تغيير البحث أو إزالة الفلاتر المحددة',
              actionLabel: 'مسح الفلاتر',
              onAction: onClearFilters,
            )
          : InvoicesEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'لا توجد فواتير بعد',
              subtitle:
                  'ابدأ بإنشاء أول فاتورة بيع أو شراء من زر + فاتورة جديدة',
              actionLabel: '+ فاتورة جديدة',
              onAction: onCreateInvoice,
            );
    }

    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.pageMargin,
        AppSpacing.gutterXs,
        AppSpacing.pageMargin,
        96,
      ),
      itemCount: invoices.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gutterSm),
      itemBuilder: (context, index) {
        final invoice = invoices[index];
        return InvoiceListCard(
          invoice: invoice,
          onTap: () => onSelectInvoice(invoice),
        );
      },
    );
  }
}
