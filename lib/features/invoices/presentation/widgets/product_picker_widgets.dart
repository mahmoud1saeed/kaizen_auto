import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Header with optional `+ صنف جديد` action and search field for
/// [ProductPickerSheet].
class ProductPickerHeader extends StatelessWidget {
  const ProductPickerHeader({
    required this.searchController,
    required this.query,
    required this.onQueryChanged,
    required this.onClose,
    this.onQuickAdd,
    super.key,
  });

  final TextEditingController searchController;
  final String query;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClose;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('اختر صنفاً', style: textTheme.headlineMedium),
              ),
              if (onQuickAdd != null) ...[
                TextButton.icon(
                  onPressed: onQuickAdd,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('صنف جديد'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.deepSlateNavy,
                  ),
                ),
                const SizedBox(width: AppSpacing.gutterXs),
              ],
              IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterSm),
          TextField(
            controller: searchController,
            autofocus: true,
            onChanged: onQueryChanged,
            decoration: InputDecoration(
              hintText: 'ابحث باسم الصنف...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        onQueryChanged('');
                      },
                      icon: const Icon(Icons.clear, size: 18),
                    ),
              filled: true,
              fillColor: AppColors.coolOffWhite,
              border: OutlineInputBorder(
                borderRadius: AppRadii.cardMd,
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadii.cardMd,
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadii.cardMd,
                borderSide: const BorderSide(color: AppColors.deepSlateNavy),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty state inside [ProductPickerSheet] with optional quick-add trigger.
class ProductPickerEmptyState extends StatelessWidget {
  const ProductPickerEmptyState({
    required this.hasAnyProducts,
    this.onQuickAdd,
    super.key,
  });

  final bool hasAnyProducts;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.gutterLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasAnyProducts
                  ? 'لا توجد أصناف مطابقة للبحث'
                  : 'لا توجد أصناف نشطة في المخزون',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (onQuickAdd != null) ...[
              const SizedBox(height: AppSpacing.gutterMd),
              FilledButton.icon(
                onPressed: onQuickAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('صنف جديد'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.deepSlateNavy,
                  foregroundColor: AppColors.crispWhite,
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
