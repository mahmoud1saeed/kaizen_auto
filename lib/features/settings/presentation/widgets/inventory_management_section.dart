import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kaizen_auto/core/routing/app_routes.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Section 2: Inventory management navigation tiles.
class InventoryManagementSection extends StatelessWidget {
  const InventoryManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('إدارة المخزن', style: textTheme.titleMedium),
        const SizedBox(height: AppSpacing.gutterSm),
        Material(
          color: AppColors.crispWhite,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.cardLg,
            side: const BorderSide(color: AppColors.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.pushNamed(AppRoutes.inventoryCategoriesName),
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: AppRadii.cardMd,
                    ),
                    child: const Icon(
                      Icons.category_outlined,
                      size: 20,
                      color: AppColors.deepSlateNavy,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.gutterMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('التصنيفات', style: textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          'إضافة وتعديل وحذف تصنيفات الأصناف',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: 22,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
