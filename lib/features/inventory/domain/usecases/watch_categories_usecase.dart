import '../entities/category_entity.dart';
import '../repositories/inventory_repository.dart';

/// Streams all categories ordered by creation ID.
class WatchCategoriesUseCase {
  const WatchCategoriesUseCase({required this._repository});

  final InventoryRepository _repository;

  Stream<List<CategoryEntity>> call() => _repository.watchCategories();
}
