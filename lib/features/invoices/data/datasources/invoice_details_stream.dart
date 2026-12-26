import 'dart:async';

import 'package:drift/drift.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoice_read_models.dart';

/// Combines invoice/party, line items, and payments streams into one stream.
Stream<InvoiceDetailsRow?> watchInvoiceDetailsStream({
  required AppDatabase database,
  required InvoicesDao invoicesDao,
  required PaymentsDao paymentsDao,
  required int invoiceId,
}) {
  final controller = StreamController<InvoiceDetailsRow?>();
  StreamSubscription<TypedResult?>? invoiceSub;
  StreamSubscription<List<InvoiceItem>>? itemsSub;
  StreamSubscription<List<Payment>>? paymentsSub;

  Invoice? latestInvoice;
  Party? latestParty;
  List<InvoiceItem>? latestItems;
  List<Payment>? latestPayments;
  bool hasInvoiceEvent = false;

  void emitIfReady() {
    if (controller.isClosed || !hasInvoiceEvent) return;
    final invoice = latestInvoice;
    if (invoice == null) {
      controller.add(null);
      return;
    }
    if (latestItems == null || latestPayments == null) return;
    controller.add(
      InvoiceDetailsRow(
        invoice: invoice,
        party: latestParty,
        items: latestItems!,
        payments: latestPayments!,
      ),
    );
  }

  void onError(Object error, StackTrace stackTrace) {
    if (!controller.isClosed) controller.addError(error, stackTrace);
  }

  final invoiceQuery = database.select(database.invoices).join([
    leftOuterJoin(
      database.parties,
      database.parties.id.equalsExp(database.invoices.partyId),
    ),
  ])..where(database.invoices.id.equals(invoiceId));

  invoiceSub = invoiceQuery.watchSingleOrNull().listen((row) {
    hasInvoiceEvent = true;
    latestInvoice = row?.readTable(database.invoices);
    latestParty = row?.readTableOrNull(database.parties);
    emitIfReady();
  }, onError: onError);

  itemsSub = invoicesDao.watchItemsForInvoice(invoiceId).listen((items) {
    latestItems = items;
    emitIfReady();
  }, onError: onError);

  paymentsSub = paymentsDao.watchByInvoice(invoiceId).listen((payments) {
    latestPayments = payments;
    emitIfReady();
  }, onError: onError);

  controller.onCancel = () async {
    await invoiceSub?.cancel();
    await itemsSub?.cancel();
    await paymentsSub?.cancel();
  };

  return controller.stream;
}
