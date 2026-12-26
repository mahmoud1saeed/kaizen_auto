import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_inputs.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_optional_section.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_quantity_field.dart';

/// Core inputs, optional section, error banner, and submit button for
/// [ProductFormSheet].
class ProductFormFields extends StatelessWidget {
  const ProductFormFields({
    required this.categories,
    required this.selectedCategoryId,
    required this.nameController,
    required this.qtyController,
    required this.purchasePriceController,
    required this.sellPriceController,
    required this.minStockController,
    required this.notesController,
    required this.optionalExpanded,
    required this.submitting,
    required this.isEditing,
    required this.errorText,
    required this.onCategoryChanged,
    required this.onStepQuantity,
    required this.onToggleOptional,
    required this.onSubmit,
    super.key,
  });

  final List<CategoryEntity> categories;
  final int? selectedCategoryId;
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController purchasePriceController;
  final TextEditingController sellPriceController;
  final TextEditingController minStockController;
  final TextEditingController notesController;
  final bool optionalExpanded;
  final bool submitting;
  final bool isEditing;
  final String? errorText;
  final ValueChanged<int?> onCategoryChanged;
  final ValueChanged<int> onStepQuantity;
  final VoidCallback onToggleOptional;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ProductFormFieldLabel(label: 'التصنيف', requiredField: true),
        const SizedBox(height: AppSpacing.gutterXs),
        DropdownButtonFormField<int>(
          initialValue: selectedCategoryId,
          items: [
            for (final category in categories)
              DropdownMenuItem<int>(
                value: category.id,
                child: Text(category.name, style: textTheme.bodyMedium),
              ),
          ],
          onChanged: submitting ? null : onCategoryChanged,
          validator: (value) => value == null ? 'يرجى اختيار التصنيف' : null,
          decoration: const InputDecoration(
            hintText: 'اختر التصنيف',
            contentPadding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.gutterMd,
              vertical: AppSpacing.gutterMd,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        const ProductFormFieldLabel(label: 'اسم الصنف', requiredField: true),
        const SizedBox(height: AppSpacing.gutterXs),
        TextFormField(
          controller: nameController,
          enabled: !submitting,
          textInputAction: TextInputAction.next,
          style: textTheme.bodyMedium,
          decoration: const InputDecoration(
            hintText: 'مثال: زيت شل هيلكس 5W-30',
          ),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'يرجى إدخال اسم الصنف'
              : null,
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        const ProductFormFieldLabel(label: 'عدد القطع', requiredField: true),
        const SizedBox(height: AppSpacing.gutterXs),
        ProductFormQuantityField(
          controller: qtyController,
          enabled: !submitting,
          onStep: onStepQuantity,
        ),
        const SizedBox(height: AppSpacing.gutterLg),
        ProductFormOptionalSection(
          expanded: optionalExpanded,
          enabled: !submitting,
          purchasePriceController: purchasePriceController,
          sellPriceController: sellPriceController,
          minStockController: minStockController,
          notesController: notesController,
          onToggle: onToggleOptional,
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.gutterMd),
          Container(
            padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
            decoration: BoxDecoration(
              color: AppColors.crimsonTint,
              borderRadius: AppRadii.cardMd,
            ),
            child: Text(
              errorText!,
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.crimsonText,
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.gutterLg),
        FilledButton(
          onPressed: submitting ? null : onSubmit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: submitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.crispWhite,
                  ),
                )
              : Text(isEditing ? 'حفظ التعديلات' : 'حفظ الصنف'),
        ),
      ],
    );
  }
}
