import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/product_entity.dart';
import '../utils/inventory_formatters.dart';

/// Outlined product row card matching `kaizen_auto_2/stores.png`.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.categoryName,
    required this.onTap,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final ProductEntity product;
  final String categoryName;
  final VoidCallback onTap;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLow = product.isLowStock;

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
          padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.gutterSm,
                        vertical: AppSpacing.gutterXs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: AppRadii.pill,
                      ),
                      child: Text(
                        categoryName,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      product.name,
                      style: textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.gutterXs),
                    Text(
                      'سعر البيع: ${InventoryFormatters.formatPrice(product.sellPrice)}',
                      style: textTheme.labelMedium?.copyWith(
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.gutterMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterXs,
                    ),
                    decoration: BoxDecoration(
                      color: isLow
                          ? AppColors.crimsonTint
                          : AppColors.emeraldTint,
                      borderRadius: AppRadii.pill,
                    ),
                    child: Text(
                      InventoryFormatters.formatQuantityBadge(product.quantity),
                      style: textTheme.labelSmall?.copyWith(
                        color: isLow
                            ? AppColors.crimsonText
                            : AppColors.emeraldText,
                        fontFeatures: AppTypography.tabularFeatures,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterSm),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _QuickAdjustButton(
                        icon: Icons.remove,
                        tooltip: 'إنقاص الكمية',
                        onTap: onDecrease,
                      ),
                      const SizedBox(width: AppSpacing.gutterXs),
                      _QuickAdjustButton(
                        icon: Icons.add,
                        tooltip: 'زيادة الكمية',
                        onTap: onIncrease,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAdjustButton extends StatelessWidget {
  const _QuickAdjustButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surfaceMuted,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardSm,
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.cardSm,
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(icon, size: 16, color: AppColors.deepSlateNavy),
          ),
        ),
      ),
    );
  }
}
