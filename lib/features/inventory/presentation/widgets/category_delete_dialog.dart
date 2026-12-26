import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';

/// Confirmation dialog shown before deleting an empty category.
class CategoryDeleteDialog extends StatelessWidget {
  const CategoryDeleteDialog({required this.categoryName, super.key});

  final String categoryName;

  static Future<bool?> show(BuildContext context, String categoryName) {
    return showDialog<bool>(
      context: context,
      builder: (_) => CategoryDeleteDialog(categoryName: categoryName),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('حذف التصنيف'),
      content: Text('هل تريد حذف تصنيف "$categoryName"؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.crimson,
            foregroundColor: AppColors.crispWhite,
          ),
          child: const Text('حذف'),
        ),
      ],
    );
  }
}
