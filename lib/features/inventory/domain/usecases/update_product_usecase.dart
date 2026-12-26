import '../entities/inventory_failure.dart';
import '../repositories/inventory_repository.dart';

/// Validates and updates an existing inventory product.
class UpdateProductUseCase {
  const UpdateProductUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<void>> call({
    required int id,
    required ProductInput input,
  }) {
    final validationError = _validate(input);
    if (validationError != null) {
      return Future.value(InventoryError(InventoryFailure(validationError)));
    }
    return _repository.updateProduct(
      id: id,
      input: ProductInput(
        categoryId: input.categoryId,
        name: input.name.trim(),
        quantity: input.quantity,
        purchasePrice: input.purchasePrice,
        sellPrice: input.sellPrice,
        minStock: input.minStock,
        notes: _normalizeNote(input.notes),
      ),
    );
  }

  static String? _validate(ProductInput input) {
    if (input.name.trim().isEmpty) {
      return 'يرجى إدخال اسم الصنف';
    }
    if (input.quantity < 0) {
      return 'الكمية لا يمكن أن تكون أقل من صفر';
    }
    if (input.purchasePrice != null && input.purchasePrice! < 0) {
      return 'سعر الشراء لا يمكن أن يكون بالسالب';
    }
    if (input.sellPrice != null && input.sellPrice! < 0) {
      return 'سعر البيع لا يمكن أن يكون بالسالب';
    }
    if (input.minStock != null && input.minStock! < 0) {
      return 'حد النواقص لا يمكن أن يكون بالسالب';
    }
    return null;
  }

  static String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
