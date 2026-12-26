import 'package:drift/drift.dart';

import '../app_database.dart';
// ignore: unnecessary_import
import '../tables/payments_table.dart';

part 'payments_dao.g.dart';

@DriftAccessor(tables: [Payments])
class PaymentsDao extends DatabaseAccessor<AppDatabase>
    with _$PaymentsDaoMixin {
  PaymentsDao(super.attachedDatabase);

  Stream<List<Payment>> watchAll({DateTime? startDate, DateTime? endDate}) =>
      (select(payments)
            ..where((p) => _dateRangeExpr(p, startDate, endDate))
            ..orderBy([
              (p) => OrderingTerm.desc(p.paidAt),
              (p) => OrderingTerm.desc(p.id),
            ]))
          .watch();

  Stream<List<Payment>> watchByParty(
    int partyId, {
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      (select(payments)
            ..where(
              (p) =>
                  p.partyId.equals(partyId) &
                  _dateRangeExpr(p, startDate, endDate),
            )
            ..orderBy([
              (p) => OrderingTerm.desc(p.paidAt),
              (p) => OrderingTerm.desc(p.id),
            ]))
          .watch();

  Expression<bool> _dateRangeExpr(
    $PaymentsTable p,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    Expression<bool> expr = const Constant(true);
    if (startDate != null) {
      expr = expr & p.paidAt.isBiggerOrEqualValue(startDate);
    }
    if (endDate != null) {
      expr = expr & p.paidAt.isSmallerOrEqualValue(endDate);
    }
    return expr;
  }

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
