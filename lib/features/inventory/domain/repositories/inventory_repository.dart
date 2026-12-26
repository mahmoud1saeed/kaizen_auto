import '../entities/category_entity.dart';
import '../entities/inventory_failure.dart';
import '../entities/product_delete_outcome.dart';
import '../entities/product_entity.dart';

/// Input payload for creating or updating a product.
class ProductInput {
  const ProductInput({
    required this.categoryId,
    required this.name,
    required this.quantity,
    this.purchasePrice,
    this.sellPrice,
    this.minStock,
    this.notes,
  });

  final int categoryId;
  final String name;
  final double quantity;
  final double? purchasePrice;
  final double? sellPrice;
  final double? minStock;
  final String? notes;
}

/// Domain repository contract for inventory categories, products, and stock
/// adjustments.
abstract interface class InventoryRepository {
  Stream<List<CategoryEntity>> watchCategories();

  Stream<List<ProductEntity>> watchActiveProducts();

  Future<InventoryResult<int>> addCategory(String name);

  Future<InventoryResult<void>> renameCategory({
    required int id,
    required String name,
  });

  Future<InventoryResult<void>> deleteCategory(int id);

  Future<InventoryResult<int>> addProduct(ProductInput input);

  Future<InventoryResult<void>> updateProduct({
    required int id,
    required ProductInput input,
  });

  Future<InventoryResult<ProductDeleteOutcome>> deleteProduct(int id);

  Future<InventoryResult<void>> adjustStock({
    required int productId,
    required double delta,
    String? note,
  });
}
