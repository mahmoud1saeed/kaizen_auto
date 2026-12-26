import 'package:drift/drift.dart';

import '../db_enums.dart';
import 'products_table.dart';

/// Audit log of all product quantity changes.
class StockMovements extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.restrict)();
  TextColumn get type => text().map(const StockMovementTypeConverter())();
  RealColumn get quantityDelta => real()();
  IntColumn get referenceId => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
