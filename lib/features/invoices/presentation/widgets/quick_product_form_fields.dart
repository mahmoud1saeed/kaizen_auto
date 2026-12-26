import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';

/// Complete form body rendered inside [QuickProductSheet].
class QuickProductFormFields extends StatelessWidget {
  const QuickProductFormFields({
    required this.categories,
    required this.selectedCategoryId,
    required this.nameController,
    required this.purchasePriceController,
    required this.sellPriceController,
    required this.minStockController,
    required this.isSaving,
    required this.errorMessage,
    required this.onCategoryChanged,
    required this.onSubmit,
    required this.onClose,
    super.key,
  });

  final List<CategoryEntity> categories;
  final int? selectedCategoryId;
  final TextEditingController nameController;
  final TextEditingController purchasePriceController;
  final TextEditingController sellPriceController;
  final TextEditingController minStockController;
  final bool isSaving;
  final String? errorMessage;
  final ValueChanged<int?> onCategoryChanged;
  final VoidCallback onSubmit;
  final VoidCallback onClose;

  InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.coolOffWhite,
    border: OutlineInputBorder(borderRadius: AppRadii.cardMd),
  );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasCategories = categories.isNotEmpty;
    const decType = TextInputType.numberWithOptions(decimal: true);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.outlineStrong,
              borderRadius: AppRadii.pill,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('صنف جديد', style: textTheme.headlineMedium),
            IconButton(onPressed: onClose, icon: const Icon(Icons.close)),
          ],
        ),
        Text(
          'سيُنشأ برصيد 0 وتُضاف الكمية تلقائياً عند حفظ فاتورة الشراء.',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.gutterMd),
        if (!hasCategories)
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.amberTint,
              borderRadius: AppRadii.cardMd,
            ),
            child: Text(
              'لا توجد تصنيفات متاحة، أضف تصنيفاً أولاً من شاشة المخزون.',
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.amberText,
              ),
            ),
          )
        else ...[
          DropdownButtonFormField<int>(
            initialValue: selectedCategoryId,
            items: [
              for (final c in categories)
                DropdownMenuItem<int>(
                  value: c.id,
                  child: Text(c.name, style: textTheme.bodyMedium),
                ),
            ],
            onChanged: isSaving ? null : onCategoryChanged,
            decoration: _dec('التصنيف *'),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TextField(
            controller: nameController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: _dec('اسم الصنف *'),
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: purchasePriceController,
                  keyboardType: decType,
                  textInputAction: TextInputAction.next,
                  decoration: _dec('سعر الشراء (اختياري)'),
                ),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: TextField(
                  controller: sellPriceController,
                  keyboardType: decType,
                  textInputAction: TextInputAction.next,
                  decoration: _dec('سعر البيع (اختياري)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.gutterMd),
          TextField(
            controller: minStockController,
            keyboardType: decType,
            textInputAction: TextInputAction.done,
            decoration: _dec('حد إعادة الطلب (اختياري)'),
          ),
        ],
        if (errorMessage != null) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.crimsonTint,
              borderRadius: AppRadii.cardMd,
            ),
            child: Text(
              errorMessage!,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.crimsonText,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.gutterLg),
        FilledButton(
          onPressed: (isSaving || !hasCategories) ? null : onSubmit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.deepSlateNavy,
            foregroundColor: AppColors.crispWhite,
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.gutterMd,
            ),
            shape: RoundedRectangleBorder(borderRadius: AppRadii.cardMd),
          ),
          child: isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crispWhite,
                  ),
                )
              : const Text('حفظ وإضافة للفاتورة'),
        ),
      ],
    );
  }
}
