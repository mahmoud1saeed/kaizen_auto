import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Sticky RTL top bar matching `kaizen_auto_2` (`المخزون` + manage categories).
class InventoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  const InventoryAppBar({required this.onManageCategories, super.key});

  final VoidCallback onManageCategories;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.crispWhite,
        border: Border(
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.gutterMd,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.deepSlateNavy,
                  borderRadius: AppRadii.cardMd,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 20,
                  color: AppColors.crispWhite,
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  'المخزون',
                  style: textTheme.headlineMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: onManageCategories,
                tooltip: 'إدارة التصنيفات',
                icon: const Icon(Icons.category_outlined, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
