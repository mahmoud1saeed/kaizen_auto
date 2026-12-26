import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';

/// Validates quick-add fields and inserts a product with `quantity = 0` so
/// saving the purchase invoice does not double-count stock.
Future<InvoiceResult<InvoiceProductOption>> createQuickProductWithZeroStock({
  required InventoryRepository inventoryRepository,
  required int categoryId,
  required String name,
  double? purchasePrice,
  double? sellPrice,
  double? minStock,
}) async {
  final trimmedName = name.trim();
  if (trimmedName.isEmpty) {
    return const InvoiceError(InvoiceFailure('اسم الصنف مطلوب'));
  }
  if ((purchasePrice != null && purchasePrice < 0) ||
      (sellPrice != null && sellPrice < 0) ||
      (minStock != null && minStock < 0)) {
    return const InvoiceError(
      InvoiceFailure('الأسعار وحد إعادة الطلب يجب أن تكون صفراً أو أكثر'),
    );
  }

  final result = await inventoryRepository.addProduct(
    ProductInput(
      categoryId: categoryId,
      name: trimmedName,
      quantity: 0,
      purchasePrice: purchasePrice,
      sellPrice: sellPrice,
      minStock: minStock,
    ),
  );

  return switch (result) {
    InventorySuccess(:final value) => InvoiceSuccess(
      InvoiceProductOption(
        id: value,
        name: trimmedName,
        quantity: 0,
        purchasePrice: purchasePrice,
        sellPrice: sellPrice,
        minStock: minStock,
      ),
    ),
    InventoryError(:final failure) => InvoiceError(
      InvoiceFailure(failure.message),
    ),
  };
}
