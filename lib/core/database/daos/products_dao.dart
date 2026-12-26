import 'package:drift/drift.dart';

import '../app_database.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  ProductsDao(super.attachedDatabase);

  Stream<List<Product>> watchActive() =>
      (select(products)
            ..where((p) => p.isArchived.equals(false))
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch();

  Stream<List<Product>> watchByCategory(int categoryId) =>
      (select(products)
            ..where(
              (p) =>
                  p.categoryId.equals(categoryId) & p.isArchived.equals(false),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.name)]))
          .watch();

  Stream<List<Product>> watchLowStock() =>
      (select(products)
            ..where(
              (p) =>
                  p.isArchived.equals(false) &
                  p.minStock.isNotNull() &
                  p.quantity.isSmallerOrEqual(p.minStock),
            )
            ..orderBy([(p) => OrderingTerm.asc(p.quantity)]))
          .watch();

  Future<List<Product>> searchByName(String query) {
    final pattern = '%${query.trim()}%';
    return (select(products)
          ..where((p) => p.isArchived.equals(false) & p.name.like(pattern))
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
  }

  Future<Product?> getById(int id) =>
      (select(products)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertProduct(ProductsCompanion entry) =>
      into(products).insert(entry);

  Future<bool> updateProduct(ProductsCompanion entry, int id) async {
    final count = await (update(
      products,
    )..where((p) => p.id.equals(id))).write(entry);
    return count > 0;
  }

  Future<int> setArchived(int id, {required bool isArchived}) =>
      (update(products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(
          isArchived: Value(isArchived),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<void> adjustQuantity(int id, double delta) async {
    await transaction(() async {
      final current = await getById(id);
      if (current == null) return;
      await (update(products)..where((p) => p.id.equals(id))).write(
        ProductsCompanion(
          quantity: Value(current.quantity + delta),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }
}
