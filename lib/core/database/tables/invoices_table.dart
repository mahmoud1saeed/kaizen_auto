import 'package:drift/drift.dart';

import '../db_enums.dart';
import 'parties_table.dart';

/// Sale and purchase invoices.
class Invoices extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceNumber => text().unique()();
  TextColumn get type => text().map(const InvoiceTypeConverter())();
  IntColumn get partyId => integer().nullable().references(
    Parties,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get subtotal => real()();
  RealColumn get discount => real().withDefault(const Constant(0))();
  RealColumn get total => real()();
  RealColumn get paidAmount => real().withDefault(const Constant(0))();
  RealColumn get remainingAmount => real()();
  TextColumn get paymentStatus => text().map(const PaymentStatusConverter())();
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
