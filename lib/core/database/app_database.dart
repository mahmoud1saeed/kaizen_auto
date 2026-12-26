import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/daos.dart';
import 'db_enums.dart';
import 'tables/tables.dart';

export 'daos/daos.dart';
export 'db_enums.dart';
export 'tables/tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Categories,
    Products,
    Parties,
    Invoices,
    InvoiceItems,
    Payments,
    StockMovements,
  ],
  daos: [
    CategoriesDao,
    ProductsDao,
    PartiesDao,
    InvoicesDao,
    PaymentsDao,
    StockMovementsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await categoriesDao.seedDefaults();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() =>
      driftDatabase(name: 'kaizen_auto_db');
}
