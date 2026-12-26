import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/category_entity.dart';

/// Horizontal scrollable category filter chips (`الكل` + dynamic categories)
/// and the `نواقص فقط` toggle chip matching `kaizen_auto_2`.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    required this.categories,
    required this.selectedCategoryId,
    required this.lowStockOnly,
    required this.onSelectCategory,
    required this.onToggleLowStock,
    super.key,
  });

  final List<CategoryEntity> categories;
  final int? selectedCategoryId;
  final bool lowStockOnly;
  final ValueChanged<int?> onSelectCategory;
  final VoidCallback onToggleLowStock;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: 'الكل',
            selected: selectedCategoryId == null,
            onTap: () => onSelectCategory(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: AppSpacing.gutterSm),
            _FilterPill(
              label: category.name,
              selected: selectedCategoryId == category.id,
              onTap: () => onSelectCategory(category.id),
            ),
          ],
          const SizedBox(width: AppSpacing.gutterSm),
          _LowStockTogglePill(selected: lowStockOnly, onTap: onToggleLowStock),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        decoration: BoxDecoration(
          color: selected ? AppColors.deepSlateNavy : AppColors.crispWhite,
          borderRadius: AppRadii.pill,
          border: Border.all(
            color: selected ? AppColors.deepSlateNavy : AppColors.cardBorder,
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pill,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterLg,
              vertical: AppSpacing.gutterXs,
            ),
            child: Center(
              child: Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: selected
                      ? AppColors.crispWhite
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LowStockTogglePill extends StatelessWidget {
  const _LowStockTogglePill({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        curve: AppMotion.stateChangeCurve,
        decoration: BoxDecoration(
          color: selected ? AppColors.crimsonTint : AppColors.crispWhite,
          borderRadius: AppRadii.pill,
          border: Border.all(
            color: selected ? AppColors.crimson : AppColors.cardBorder,
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.pill,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterXs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.crimson,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterXs),
                Text(
                  'نواقص فقط',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.crimsonText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
