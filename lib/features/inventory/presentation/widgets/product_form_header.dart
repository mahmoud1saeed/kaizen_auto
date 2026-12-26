import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/core/theme/app_tokens.dart';

/// Drag handle and title row for [ProductFormSheet].
class ProductFormHeader extends StatelessWidget {
  const ProductFormHeader({
    required this.isEditing,
    required this.submitting,
    required this.onClose,
    this.onDelete,
    super.key,
  });

  final bool isEditing;
  final bool submitting;
  final VoidCallback onClose;
  final Future<void> Function()? onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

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
        const SizedBox(height: AppSpacing.gutterLg),
        Row(
          children: [
            Expanded(
              child: Text(
                isEditing ? 'تعديل الصنف' : 'إضافة صنف جديد',
                style: textTheme.headlineMedium,
              ),
            ),
            if (isEditing && onDelete != null) ...[
              IconButton(
                onPressed: submitting ? null : onDelete,
                tooltip: 'حذف الصنف',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.crimsonTint,
                  foregroundColor: AppColors.crimsonText,
                  minimumSize: const Size(36, 36),
                  side: const BorderSide(
                    color: AppColors.crimsonTint,
                    width: 1,
                  ),
                ),
                icon: const Icon(Icons.delete_outline, size: 20),
              ),
              const SizedBox(width: AppSpacing.gutterSm),
            ],
            IconButton(
              onPressed: submitting ? null : onClose,
              tooltip: 'إغلاق',
              style: IconButton.styleFrom(minimumSize: const Size(36, 36)),
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
      ],
    );
  }
}
