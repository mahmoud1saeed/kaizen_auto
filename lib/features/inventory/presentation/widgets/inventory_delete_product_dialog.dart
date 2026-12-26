import 'package:flutter/material.dart';
import 'package:kaizen_auto/core/theme/app_colors.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';

/// Confirmation dialog shown before deleting or archiving a product.
class InventoryDeleteProductDialog extends StatelessWidget {
  const InventoryDeleteProductDialog({required this.product, super.key});

  final ProductEntity product;

  static Future<bool?> show(BuildContext context, ProductEntity product) {
    return showDialog<bool>(
      context: context,
      builder: (_) => InventoryDeleteProductDialog(product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('حذف الصنف'),
      content: Text(
        'هل تريد حذف "${product.name}"؟ سيتم أرشفة الصنف تلقائياً إذا كان مرتبطاً بفواتير سابقة، أو حذفه نهائياً خلاف ذلك.',
      ),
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
