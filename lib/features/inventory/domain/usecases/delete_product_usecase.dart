import '../entities/inventory_failure.dart';
import '../entities/product_delete_outcome.dart';
import '../repositories/inventory_repository.dart';

/// Deletes a product: soft-deletes if linked to invoice items, hard-deletes
/// otherwise.
class DeleteProductUseCase {
  const DeleteProductUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<ProductDeleteOutcome>> call(int id) =>
      _repository.deleteProduct(id);
}
