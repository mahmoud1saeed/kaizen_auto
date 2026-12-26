import 'package:drift/drift.dart';

import '../app_database.dart';

part 'invoices_dao.g.dart';

@DriftAccessor(tables: [Invoices, InvoiceItems])
class InvoicesDao extends DatabaseAccessor<AppDatabase>
    with _$InvoicesDaoMixin {
  InvoicesDao(super.attachedDatabase);

  Stream<List<Invoice>> watchAll({DateTime? startDate, DateTime? endDate}) =>
      (select(invoices)
            ..where((i) => _dateRangeExpr(i, startDate, endDate))
            ..orderBy([
              (i) => OrderingTerm.desc(i.createdAt),
              (i) => OrderingTerm.desc(i.id),
            ]))
          .watch();

  Stream<List<Invoice>> watchRecent({int limit = 10}) =>
      (select(invoices)
            ..orderBy([(i) => OrderingTerm.desc(i.createdAt)])
            ..limit(limit))
          .watch();

  Stream<List<Invoice>> watchByType(
    InvoiceType type, {
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      (select(invoices)
            ..where(
              (i) =>
                  i.type.equalsValue(type) &
                  _dateRangeExpr(i, startDate, endDate),
            )
            ..orderBy([
              (i) => OrderingTerm.desc(i.createdAt),
              (i) => OrderingTerm.desc(i.id),
            ]))
          .watch();

  Stream<List<Invoice>> watchByParty(
    int partyId, {
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      (select(invoices)
            ..where(
              (i) =>
                  i.partyId.equals(partyId) &
                  _dateRangeExpr(i, startDate, endDate),
            )
            ..orderBy([
              (i) => OrderingTerm.desc(i.createdAt),
              (i) => OrderingTerm.desc(i.id),
            ]))
          .watch();

  Future<List<Invoice>> getOpenByParty(int partyId) =>
      (select(invoices)
            ..where(
              (i) =>
                  i.partyId.equals(partyId) &
                  i.isVoided.equals(false) &
                  i.remainingAmount.isBiggerThanValue(0),
            )
            ..orderBy([
              (i) => OrderingTerm.asc(i.createdAt),
              (i) => OrderingTerm.asc(i.id),
            ]))
          .get();

  Expression<bool> _dateRangeExpr(
    $InvoicesTable i,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    Expression<bool> expr = const Constant(true);
    if (startDate != null) {
      expr = expr & i.createdAt.isBiggerOrEqualValue(startDate);
    }
    if (endDate != null) {
      expr = expr & i.createdAt.isSmallerOrEqualValue(endDate);
    }
    return expr;
  }

  Future<Invoice?> getById(int id) =>
      (select(invoices)..where((i) => i.id.equals(id))).getSingleOrNull();

  Future<List<InvoiceItem>> getItemsForInvoice(int invoiceId) => (select(
    invoiceItems,
  )..where((item) => item.invoiceId.equals(invoiceId))).get();

  Stream<List<InvoiceItem>> watchItemsForInvoice(int invoiceId) => (select(
    invoiceItems,
  )..where((item) => item.invoiceId.equals(invoiceId))).watch();

  Future<int> insertInvoice(InvoicesCompanion entry) =>
      into(invoices).insert(entry);

  Future<void> insertInvoiceItems(List<InvoiceItemsCompanion> items) async {
    await batch((b) {
      b.insertAll(invoiceItems, items);
    });
  }

  Future<int> updatePaymentTotals({
    required int invoiceId,
    required double paidAmount,
    required double remainingAmount,
    required PaymentStatus paymentStatus,
  }) => (update(invoices)..where((i) => i.id.equals(invoiceId))).write(
    InvoicesCompanion(
      paidAmount: Value(paidAmount),
      remainingAmount: Value(remainingAmount),
      paymentStatus: Value(paymentStatus),
    ),
  );

  Future<int> markVoided(int invoiceId) =>
      (update(invoices)..where((i) => i.id.equals(invoiceId))).write(
        const InvoicesCompanion(isVoided: Value(true)),
      );
}
