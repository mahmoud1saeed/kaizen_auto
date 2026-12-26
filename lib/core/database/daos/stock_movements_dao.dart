import 'package:drift/drift.dart';

import '../app_database.dart';

part 'stock_movements_dao.g.dart';

@DriftAccessor(tables: [StockMovements])
class StockMovementsDao extends DatabaseAccessor<AppDatabase>
    with _$StockMovementsDaoMixin {
  StockMovementsDao(super.attachedDatabase);

  Stream<List<StockMovement>> watchByProduct(int productId) =>
      (select(stockMovements)
            ..where((m) => m.productId.equals(productId))
            ..orderBy([(m) => OrderingTerm.desc(m.createdAt)]))
          .watch();

  Stream<List<StockMovement>> watchRecent({int limit = 20}) =>
      (select(stockMovements)
            ..orderBy([(m) => OrderingTerm.desc(m.createdAt)])
            ..limit(limit))
          .watch();

  Future<int> insertMovement(StockMovementsCompanion entry) =>
      into(stockMovements).insert(entry);

  Future<void> insertMovementsBatch(
    List<StockMovementsCompanion> entries,
  ) async {
    await batch((b) {
      b.insertAll(stockMovements, entries);
    });
  }
}
