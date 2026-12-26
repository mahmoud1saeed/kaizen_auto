import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/core/theme/app_typography.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';

/// List tile displaying a category with its active product count and actions.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    required this.category,
    required this.activeProductCount,
    required this.onRename,
    required this.onDelete,
    super.key,
  });

  final CategoryEntity category;
  final int activeProductCount;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.gutterLg,
        vertical: AppSpacing.gutterMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.crispWhite,
        borderRadius: AppRadii.cardLg,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: AppRadii.cardMd,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.category_outlined,
              size: 18,
              color: AppColors.deepSlateNavy,
            ),
          ),
          const SizedBox(width: AppSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  '$activeProductCount صنف نشط',
                  style: textTheme.labelSmall?.copyWith(
                    fontFeatures: AppTypography.tabularFeatures,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRename,
            tooltip: 'تعديل الاسم',
            style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          const SizedBox(width: AppSpacing.gutterXs),
          IconButton(
            onPressed: onDelete,
            tooltip: 'حذف التصنيف',
            style: IconButton.styleFrom(
              minimumSize: const Size(36, 36),
              foregroundColor: activeProductCount > 0
                  ? AppColors.onSurfaceVariant
                  : AppColors.crimsonText,
              backgroundColor: activeProductCount > 0
                  ? AppColors.surfaceMuted
                  : AppColors.crimsonTint,
              side: BorderSide(
                color: activeProductCount > 0
                    ? AppColors.cardBorder
                    : AppColors.crimsonTint,
                width: 1,
              ),
            ),
            icon: const Icon(Icons.delete_outline, size: 18),
          ),
        ],
      ),
    );
  }
}
