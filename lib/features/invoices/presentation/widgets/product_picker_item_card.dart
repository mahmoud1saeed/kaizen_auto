import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/presentation/utils/invoice_formatters.dart';

/// Selectable product row displayed inside [ProductPickerSheet].
class ProductPickerItemCard extends StatelessWidget {
  const ProductPickerItemCard({
    required this.product,
    required this.invoiceType,
    required this.onTap,
    super.key,
  });

  final InvoiceProductOption product;
  final InvoiceDirection invoiceType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final price = product.defaultUnitPriceFor(invoiceType);
    final isAlert =
        (invoiceType == InvoiceDirection.sale && product.quantity <= 0) ||
        product.isLowStock;

    return Material(
      color: AppColors.coolOffWhite,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.cardMd,
        side: const BorderSide(color: AppColors.cardBorder, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.cardMd,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, style: textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      price == null
                          ? 'السعر غير محدد (قابل للإدخال)'
                          : InvoiceFormatters.formatCurrency(price),
                      style: textTheme.labelMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.gutterMd,
                  vertical: AppSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: isAlert
                      ? AppColors.crimsonTint
                      : AppColors.emeraldTint,
                  borderRadius: AppRadii.pill,
                ),
                child: Text(
                  'متاح ${InvoiceFormatters.formatQuantity(product.quantity)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: isAlert
                        ? AppColors.crimsonText
                        : AppColors.emeraldText,
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
