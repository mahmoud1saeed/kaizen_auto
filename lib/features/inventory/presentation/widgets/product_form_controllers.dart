import 'package:flutter/widgets.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/product_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/presentation/utils/inventory_formatters.dart';

/// Holds and manages the text controllers for [ProductFormSheet].
class ProductFormControllers {
  ProductFormControllers._({
    required this.name,
    required this.qty,
    required this.purchasePrice,
    required this.sellPrice,
    required this.minStock,
    required this.notes,
  });

  factory ProductFormControllers.fromProduct(ProductEntity? product) {
    return ProductFormControllers._(
      name: TextEditingController(text: product?.name ?? ''),
      qty: TextEditingController(
        text: InventoryFormatters.formatQuantity(product?.quantity ?? 1),
      ),
      purchasePrice: TextEditingController(
        text: _formatOptional(product?.purchasePrice),
      ),
      sellPrice: TextEditingController(
        text: _formatOptional(product?.sellPrice),
      ),
      minStock: TextEditingController(text: _formatOptional(product?.minStock)),
      notes: TextEditingController(text: product?.notes ?? ''),
    );
  }

  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController purchasePrice;
  final TextEditingController sellPrice;
  final TextEditingController minStock;
  final TextEditingController notes;

  static String _formatOptional(double? value) =>
      value == null ? '' : InventoryFormatters.formatQuantity(value);

  void stepQuantity(int delta) {
    final current = InventoryFormatters.parseOptionalNumber(qty.text) ?? 0;
    final next = (current + delta).clamp(0, double.infinity);
    qty.text = InventoryFormatters.formatQuantity(next.toDouble());
  }

  ProductInput toInput({required int categoryId, required double quantity}) {
    return ProductInput(
      categoryId: categoryId,
      name: name.text,
      quantity: quantity,
      purchasePrice: InventoryFormatters.parseOptionalNumber(
        purchasePrice.text,
      ),
      sellPrice: InventoryFormatters.parseOptionalNumber(sellPrice.text),
      minStock: InventoryFormatters.parseOptionalNumber(minStock.text),
      notes: notes.text,
    );
  }

  void dispose() {
    name.dispose();
    qty.dispose();
    purchasePrice.dispose();
    sellPrice.dispose();
    minStock.dispose();
    notes.dispose();
  }
}
