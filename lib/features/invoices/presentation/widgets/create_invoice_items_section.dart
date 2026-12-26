import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/invoice_line_item_card.dart';

/// Line items header, empty state, and editable item cards for creating an invoice.
class CreateInvoiceItemsSection extends StatelessWidget {
  const CreateInvoiceItemsSection({
    super.key,
    required this.items,
    required this.invoiceType,
    required this.priceSyncRevision,
    required this.onAddProduct,
    required this.onStepQuantity,
    required this.onUnitPriceChanged,
    required this.onRemoveItem,
  });

  final List<DraftInvoiceItem> items;
  final InvoiceDirection invoiceType;
  final int priceSyncRevision;
  final VoidCallback onAddProduct;
  final void Function(int productId, double delta) onStepQuantity;
  final void Function(int productId, double price) onUnitPriceChanged;
  final ValueChanged<int> onRemoveItem;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('الأصناف', style: textTheme.titleMedium),
            OutlinedButton(
              onPressed: onAddProduct,
              style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.crispWhite,
                foregroundColor: AppColors.deepSlateNavy,
                side: const BorderSide(color: AppColors.cardBorder),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                minimumSize: const Size(0, 34),
                shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
              ),
              child: Text(
                '+ إضافة صنف',
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.deepSlateNavy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.section),
            decoration: BoxDecoration(
              color: AppColors.crispWhite,
              borderRadius: AppRadii.cardLg,
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 32,
                  color: AppColors.onSurfaceVariant,
                ),
                const SizedBox(height: AppSpacing.gutterSm),
                Text('لم يتم إضافة أصناف بعد', style: textTheme.titleSmall),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'اضغط "+ إضافة صنف" لاختيار منتجات من المخزون',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.gutterSm),
                InvoiceLineItemCard(
                  key: ValueKey('line-${items[i].productId}'),
                  item: items[i],
                  invoiceType: invoiceType,
                  priceSyncRevision: priceSyncRevision,
                  onStepQuantity: (delta) =>
                      onStepQuantity(items[i].productId, delta),
                  onUnitPriceChanged: (price) =>
                      onUnitPriceChanged(items[i].productId, price),
                  onRemove: () => onRemoveItem(items[i].productId),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
