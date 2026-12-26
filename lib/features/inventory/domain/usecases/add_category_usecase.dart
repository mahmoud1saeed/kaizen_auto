import '../entities/inventory_failure.dart';
import '../repositories/inventory_repository.dart';

/// Adds a new unique category after trimming and validating its name.
class AddCategoryUseCase {
  const AddCategoryUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<int>> call(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const InventoryError(InventoryFailure('يرجى إدخال اسم التصنيف')),
      );
    }
    return _repository.addCategory(trimmed);
  }
}
