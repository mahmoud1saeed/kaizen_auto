import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';

/// Outlined RTL search bar for live filtering by product name.
class InventorySearchBar extends StatelessWidget {
  const InventorySearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: textTheme.bodyMedium,
      decoration: InputDecoration(
        hintText: 'ابحث باسم الصنف...',
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: AppColors.onSurfaceVariant,
        ),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                tooltip: 'مسح البحث',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: BorderSide.none,
                  minimumSize: const Size(36, 36),
                ),
                icon: const Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: AppSpacing.gutterMd,
        ),
      ),
    );
  }
}
