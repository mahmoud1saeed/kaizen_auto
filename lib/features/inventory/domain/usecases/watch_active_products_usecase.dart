import '../entities/product_entity.dart';
import '../repositories/inventory_repository.dart';

/// Streams all non-archived inventory products sorted alphabetically by name.
class WatchActiveProductsUseCase {
  const WatchActiveProductsUseCase({required this._repository});

  final InventoryRepository _repository;

  Stream<List<ProductEntity>> call() => _repository.watchActiveProducts();
}
