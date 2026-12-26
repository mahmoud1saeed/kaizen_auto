import 'package:drift/drift.dart';

import '../db_enums.dart';

/// Customers and suppliers used in invoices and account ledgers.
class Parties extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get type => text().map(const PartyTypeConverter())();
  TextColumn get notes => text().nullable()();
}
