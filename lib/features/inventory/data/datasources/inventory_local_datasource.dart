import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/product_delete_outcome.dart';
import '../../domain/repositories/inventory_repository.dart';

/// Local Drift data source coordinating `CategoriesDao`, `ProductsDao`,
/// `StockMovementsDao`, and transactional cross-table checks.
class InventoryLocalDataSource {
  const InventoryLocalDataSource({
    required this._database,
    required this._categoriesDao,
    required this._productsDao,
    required this._stockMovementsDao,
  });

  final AppDatabase _database;
  final CategoriesDao _categoriesDao;
  final ProductsDao _productsDao;
  final StockMovementsDao _stockMovementsDao;

  Stream<List<Category>> watchCategories() => _categoriesDao.watchAll();

  Stream<List<Product>> watchActiveProducts() => _productsDao.watchActive();

  Future<int> insertCategory(String name) =>
      _categoriesDao.insertCategory(CategoriesCompanion.insert(name: name));

  Future<bool> renameCategory({required int id, required String name}) async {
    final existing = await _categoriesDao.getById(id);
    if (existing == null) return false;
    return _categoriesDao.updateCategory(existing.copyWith(name: name));
  }

  Future<int> countActiveProductsInCategory(int categoryId) async {
    final rows =
        await (_database.select(_database.products)..where(
              (p) =>
                  p.categoryId.equals(categoryId) & p.isArchived.equals(false),
            ))
            .get();
    return rows.length;
  }

  Future<int> countArchivedProductsInCategory(int categoryId) async {
    final rows =
        await (_database.select(_database.products)..where(
              (p) =>
                  p.categoryId.equals(categoryId) & p.isArchived.equals(true),
            ))
            .get();
    return rows.length;
  }

  Future<int> deleteCategory(int id) => _categoriesDao.deleteCategory(id);

  Future<int> insertProduct(ProductInput input) => _productsDao.insertProduct(
    ProductsCompanion.insert(
      categoryId: input.categoryId,
      name: input.name,
      quantity: Value(input.quantity),
      purchasePrice: Value(input.purchasePrice),
      sellPrice: Value(input.sellPrice),
      minStock: Value(input.minStock),
      notes: Value(input.notes),
      updatedAt: Value(DateTime.now()),
    ),
  );

  Future<bool> updateProduct({required int id, required ProductInput input}) =>
      _productsDao.updateProduct(
        ProductsCompanion(
          categoryId: Value(input.categoryId),
          name: Value(input.name),
          quantity: Value(input.quantity),
          purchasePrice: Value(input.purchasePrice),
          sellPrice: Value(input.sellPrice),
          minStock: Value(input.minStock),
          notes: Value(input.notes),
          updatedAt: Value(DateTime.now()),
        ),
        id,
      );

  /// Soft-deletes when referenced by `invoice_items`; otherwise hard-deletes
  /// the product and any non-invoice `stock_movements` rows atomically.
  Future<ProductDeleteOutcome> deleteProduct(int id) {
    return _database.transaction(() async {
      final referencedItem =
          await (_database.select(_database.invoiceItems)
                ..where((item) => item.productId.equals(id))
                ..limit(1))
              .getSingleOrNull();

      if (referencedItem != null) {
        await _productsDao.setArchived(id, isArchived: true);
        return ProductDeleteOutcome.archived;
      }

      await (_database.delete(
        _database.stockMovements,
      )..where((m) => m.productId.equals(id))).go();
      await (_database.delete(
        _database.products,
      )..where((p) => p.id.equals(id))).go();
      return ProductDeleteOutcome.deleted;
    });
  }

  /// Atomically updates `products.quantity` and inserts a
  /// `stock_movements(type: 'adjustment')` row inside a single transaction.
  Future<void> adjustStockAtomically({
    required int productId,
    required double delta,
    String? note,
  }) {
    return _database.transaction(() async {
      final current = await _productsDao.getById(productId);
      if (current == null) {
        throw const InventoryDataException('الصنف غير موجود');
      }
      if (current.quantity + delta < 0) {
        throw const InventoryDataException(
          'الكمية الجديدة لا يمكن أن تكون أقل من صفر',
        );
      }

      await _productsDao.adjustQuantity(productId, delta);
      await _stockMovementsDao.insertMovement(
        StockMovementsCompanion.insert(
          productId: productId,
          type: StockMovementType.adjustment,
          quantityDelta: delta,
          note: Value(note),
        ),
      );
    });
  }
}

/// Internal data-layer exception carrying a safe Arabic message.
class InventoryDataException implements Exception {
  const InventoryDataException(this.message);

  final String message;
}
