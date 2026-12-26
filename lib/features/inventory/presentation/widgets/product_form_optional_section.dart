import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';
import 'package:kaizen_auto/features/inventory/presentation/widgets/product_form_inputs.dart';

/// Collapsible section for optional product pricing, min stock, and notes.
class ProductFormOptionalSection extends StatelessWidget {
  const ProductFormOptionalSection({
    required this.expanded,
    required this.enabled,
    required this.purchasePriceController,
    required this.sellPriceController,
    required this.minStockController,
    required this.notesController,
    required this.onToggle,
    super.key,
  });

  final bool expanded;
  final bool enabled;
  final TextEditingController purchasePriceController;
  final TextEditingController sellPriceController;
  final TextEditingController minStockController;
  final TextEditingController notesController;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.coolOffWhite,
        borderRadius: AppRadii.cardMd,
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'حقول اختيارية (السعر وحد النواقص)',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.deepSlateNavy,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: AppMotion.stateChange,
                    child: const Icon(
                      Icons.expand_more,
                      size: 20,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded)
            Container(
              padding: const EdgeInsetsDirectional.all(AppSpacing.gutterMd),
              decoration: const BoxDecoration(
                color: AppColors.crispWhite,
                border: Border(
                  top: BorderSide(color: AppColors.cardBorder, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ProductFormOptionalInput(
                          label: 'سعر الشراء',
                          hint: '0 ج.م',
                          controller: purchasePriceController,
                          enabled: enabled,
                          isNumeric: true,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: ProductFormOptionalInput(
                          label: 'سعر البيع',
                          hint: '0 ج.م',
                          controller: sellPriceController,
                          enabled: enabled,
                          isNumeric: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  ProductFormOptionalInput(
                    label: 'حد النواقص',
                    hint: 'مثال: 3',
                    controller: minStockController,
                    enabled: enabled,
                    isNumeric: true,
                  ),
                  const SizedBox(height: AppSpacing.gutterMd),
                  ProductFormOptionalInput(
                    label: 'ملاحظات',
                    hint: 'ملاحظات إضافية عن الصنف...',
                    controller: notesController,
                    enabled: enabled,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
