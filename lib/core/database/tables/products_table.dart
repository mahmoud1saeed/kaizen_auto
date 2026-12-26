import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Inventory products (car oils, filters, spare parts, additives).
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  TextColumn get name => text()();
  RealColumn get quantity => real().withDefault(const Constant(0))();
  RealColumn get purchasePrice => real().nullable()();
  RealColumn get sellPrice => real().nullable()();
  RealColumn get minStock => real().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
