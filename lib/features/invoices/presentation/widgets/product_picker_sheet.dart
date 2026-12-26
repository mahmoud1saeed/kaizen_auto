import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/product_picker_item_card.dart';
import 'package:kaizen_auto/features/invoices/presentation/widgets/product_picker_widgets.dart';

/// Searchable modal bottom sheet to pick an active product for an invoice line.
/// On purchase invoices, optionally exposes a quick-add product trigger.
class ProductPickerSheet extends StatefulWidget {
  const ProductPickerSheet({
    required this.products,
    required this.invoiceType,
    this.onQuickAdd,
    super.key,
  });

  final List<InvoiceProductOption> products;
  final InvoiceDirection invoiceType;
  final Future<InvoiceProductOption?> Function(String? initialName)? onQuickAdd;

  static Future<InvoiceProductOption?> show(
    BuildContext context, {
    required List<InvoiceProductOption> products,
    required InvoiceDirection invoiceType,
    Future<InvoiceProductOption?> Function(String? initialName)? onQuickAdd,
  }) => showModalBottomSheet<InvoiceProductOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.crispWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (_) => ProductPickerSheet(
      products: products,
      invoiceType: invoiceType,
      onQuickAdd: onQuickAdd,
    ),
  );

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  bool get _canQuickAdd =>
      widget.invoiceType == InvoiceDirection.purchase &&
      widget.onQuickAdd != null;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleQuickAdd() async {
    final trimmed = _query.trim();
    final created = await widget.onQuickAdd?.call(
      trimmed.isEmpty ? null : trimmed,
    );
    if (created != null && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = _query.trim().toLowerCase();
    final filtered = trimmed.isEmpty
        ? widget.products
        : widget.products
              .where((p) => p.name.toLowerCase().contains(trimmed))
              .toList(growable: false);
    final quickAdd = _canQuickAdd ? _handleQuickAdd : null;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.gutterSm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.outlineStrong,
                borderRadius: AppRadii.pill,
              ),
            ),
            ProductPickerHeader(
              searchController: _searchController,
              query: _query,
              onQueryChanged: (value) => setState(() => _query = value),
              onClose: () => Navigator.of(context).pop(),
              onQuickAdd: quickAdd,
            ),
            const Divider(height: 1, color: AppColors.cardBorder),
            Expanded(
              child: filtered.isEmpty
                  ? ProductPickerEmptyState(
                      hasAnyProducts: widget.products.isNotEmpty,
                      onQuickAdd: quickAdd,
                    )
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsetsDirectional.all(
                        AppSpacing.gutterLg,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.gutterSm),
                      itemBuilder: (context, index) => ProductPickerItemCard(
                        product: filtered[index],
                        invoiceType: widget.invoiceType,
                        onTap: () => Navigator.of(context).pop(filtered[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
