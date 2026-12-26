import '../entities/inventory_failure.dart';
import '../repositories/inventory_repository.dart';

/// Deletes a category if it is not linked to any active (or archived) products.
class DeleteCategoryUseCase {
  const DeleteCategoryUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<void>> call(int id) => _repository.deleteCategory(id);
}
