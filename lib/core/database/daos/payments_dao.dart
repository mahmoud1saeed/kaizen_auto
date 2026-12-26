import 'package:drift/drift.dart';

import '../app_database.dart';
// ignore: unnecessary_import
import '../tables/payments_table.dart';

part 'payments_dao.g.dart';

@DriftAccessor(tables: [Payments])
class PaymentsDao extends DatabaseAccessor<AppDatabase>
    with _$PaymentsDaoMixin {
  PaymentsDao(super.attachedDatabase);

  Stream<List<Payment>> watchAll() =>
      (select(payments)..orderBy([(p) => OrderingTerm.desc(p.paidAt)])).watch();

  Stream<List<Payment>> watchByParty(int partyId) =>
      (select(payments)
            ..where((p) => p.partyId.equals(partyId))
            ..orderBy([(p) => OrderingTerm.desc(p.paidAt)]))
          .watch();

  Stream<List<Payment>> watchByInvoice(int invoiceId) =>
      (select(payments)
            ..where((p) => p.invoiceId.equals(invoiceId))
            ..orderBy([(p) => OrderingTerm.desc(p.paidAt)]))
          .watch();

  Future<Payment?> getById(int id) =>
      (select(payments)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertPayment(PaymentsCompanion entry) =>
      into(payments).insert(entry);

  Future<int> deletePayment(int id) =>
      (delete(payments)..where((p) => p.id.equals(id))).go();
}
