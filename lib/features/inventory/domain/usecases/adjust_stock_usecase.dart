import '../entities/inventory_failure.dart';
import '../repositories/inventory_repository.dart';

/// Atomically adjusts a product's stock quantity and logs an adjustment
/// movement row.
class AdjustStockUseCase {
  const AdjustStockUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<void>> call({
    required int productId,
    required double delta,
    String? note,
  }) {
    if (delta == 0) {
      return Future.value(
        const InventoryError(InventoryFailure('أدخل قيمة تعديل غير صفرية')),
      );
    }
    final trimmed = note?.trim();
    return _repository.adjustStock(
      productId: productId,
      delta: delta,
      note: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
    );
  }
}
