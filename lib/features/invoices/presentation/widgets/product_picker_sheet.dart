import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/invoice_entity.dart';
import '../../domain/entities/invoice_enums.dart';
import '../utils/invoice_formatters.dart';

/// Searchable modal bottom sheet to pick an active product for an invoice line.
class ProductPickerSheet extends StatefulWidget {
  const ProductPickerSheet({
    required this.products,
    required this.invoiceType,
    super.key,
  });

  final List<InvoiceProductOption> products;
  final InvoiceDirection invoiceType;

  static Future<InvoiceProductOption?> show(
    BuildContext context, {
    required List<InvoiceProductOption> products,
    required InvoiceDirection invoiceType,
  }) => showModalBottomSheet<InvoiceProductOption>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.crispWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
    ),
    builder: (_) =>
        ProductPickerSheet(products: products, invoiceType: invoiceType),
  );

  @override
  State<ProductPickerSheet> createState() => _ProductPickerSheetState();
}

class _ProductPickerSheetState extends State<ProductPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final trimmed = _query.trim().toLowerCase();
    final filtered = trimmed.isEmpty
        ? widget.products
        : widget.products
              .where((p) => p.name.toLowerCase().contains(trimmed))
              .toList(growable: false);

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
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('اختر صنفاً', style: textTheme.headlineMedium),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم الصنف...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.clear, size: 18),
                            ),
                      filled: true,
                      fillColor: AppColors.coolOffWhite,
                      border: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.cardBorder,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.cardBorder,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadii.cardMd,
                        borderSide: const BorderSide(
                          color: AppColors.deepSlateNavy,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.cardBorder),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        widget.products.isEmpty
                            ? 'لا توجد أصناف نشطة في المخزون'
                            : 'لا توجد أصناف مطابقة للبحث',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsetsDirectional.all(
                        AppSpacing.gutterLg,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.gutterSm),
                      itemBuilder: (context, index) {
                        final product = filtered[index];
                        final price = product.defaultUnitPriceFor(
                          widget.invoiceType,
                        );
                        final isOutOfStock =
                            widget.invoiceType == InvoiceDirection.sale &&
                            product.quantity <= 0;

                        return Material(
                          color: AppColors.coolOffWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.cardMd,
                            side: const BorderSide(
                              color: AppColors.cardBorder,
                              width: 1,
                            ),
                          ),
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(product),
                            borderRadius: AppRadii.cardMd,
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(
                                AppSpacing.gutterMd,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          price == null
                                              ? 'السعر غير محدد (قابل للإدخال)'
                                              : InvoiceFormatters.formatCurrency(
                                                  price,
                                                ),
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                fontFeatures: AppTypography
                                                    .tabularFeatures,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.gutterSm),
                                  Container(
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                          horizontal: AppSpacing.gutterMd,
                                          vertical: AppSpacing.gutterXs,
                                        ),
                                    decoration: BoxDecoration(
                                      color: isOutOfStock || product.isLowStock
                                          ? AppColors.crimsonTint
                                          : AppColors.emeraldTint,
                                      borderRadius: AppRadii.pill,
                                    ),
                                    child: Text(
                                      'متاح ${InvoiceFormatters.formatQuantity(product.quantity)}',
                                      style: textTheme.labelSmall?.copyWith(
                                        color:
                                            isOutOfStock || product.isLowStock
                                            ? AppColors.crimsonText
                                            : AppColors.emeraldText,
                                        fontFeatures:
                                            AppTypography.tabularFeatures,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
