import 'package:drift/drift.dart';

import 'invoices_table.dart';
import 'parties_table.dart';

/// Payments recorded against a party account and optionally a specific invoice.
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get partyId =>
      integer().references(Parties, #id, onDelete: KeyAction.restrict)();
  IntColumn get invoiceId => integer().nullable().references(
    Invoices,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get amount => real()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get paidAt => dateTime().withDefault(currentDateAndTime)();
}
