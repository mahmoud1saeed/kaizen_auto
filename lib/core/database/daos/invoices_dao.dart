import 'package:drift/drift.dart';

import '../app_database.dart';

part 'invoices_dao.g.dart';

@DriftAccessor(tables: [Invoices, InvoiceItems])
class InvoicesDao extends DatabaseAccessor<AppDatabase>
    with _$InvoicesDaoMixin {
  InvoicesDao(super.attachedDatabase);

  Stream<List<Invoice>> watchAll() => (select(
    invoices,
  )..orderBy([(i) => OrderingTerm.desc(i.createdAt)])).watch();

  Stream<List<Invoice>> watchRecent({int limit = 10}) =>
      (select(invoices)
            ..orderBy([(i) => OrderingTerm.desc(i.createdAt)])
            ..limit(limit))
          .watch();

  Stream<List<Invoice>> watchByType(InvoiceType type) =>
      (select(invoices)
            ..where((i) => i.type.equalsValue(type))
            ..orderBy([(i) => OrderingTerm.desc(i.createdAt)]))
          .watch();

  Stream<List<Invoice>> watchByParty(int partyId) =>
      (select(invoices)
            ..where((i) => i.partyId.equals(partyId))
            ..orderBy([(i) => OrderingTerm.desc(i.createdAt)]))
          .watch();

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
