import '../entities/inventory_failure.dart';
import '../repositories/inventory_repository.dart';

/// Renames an existing category after trimming and validating its name.
class RenameCategoryUseCase {
  const RenameCategoryUseCase({required this._repository});

  final InventoryRepository _repository;

  Future<InventoryResult<void>> call({required int id, required String name}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return Future.value(
        const InventoryError(InventoryFailure('يرجى إدخال اسم التصنيف')),
      );
    }
    return _repository.renameCategory(id: id, name: trimmed);
  }
}
