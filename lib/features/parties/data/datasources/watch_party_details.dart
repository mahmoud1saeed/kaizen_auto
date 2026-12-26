import 'dart:async';

import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource_models.dart';

/// Reactively watches a party, its filtered invoices and payments, plus all
/// currently open (unpaid/partial, non-voided) invoices for settlement.
Stream<PartyDetailsRow?> watchPartyDetailsStream({
  required AppDatabase database,
  required InvoicesDao invoicesDao,
  required PaymentsDao paymentsDao,
  required int partyId,
  DateTime? startDate,
  DateTime? endDate,
}) {
  final controller = StreamController<PartyDetailsRow?>();
  StreamSubscription<Party?>? partySub;
  StreamSubscription<List<Invoice>>? filteredInvoicesSub;
  StreamSubscription<List<Invoice>>? allInvoicesSub;
  StreamSubscription<List<Payment>>? paymentsSub;

  Party? latestParty;
  bool hasPartyEvent = false;
  List<Invoice>? latestFilteredInvoices;
  List<Invoice>? latestAllInvoices;
  List<Payment>? latestPayments;

  void emitIfReady() {
    if (controller.isClosed || !hasPartyEvent) return;
    final party = latestParty;
    if (party == null) {
      controller.add(null);
      return;
    }
    if (latestFilteredInvoices == null ||
        latestAllInvoices == null ||
        latestPayments == null) {
      return;
    }

    final invoiceNumbers = <int, String>{
      for (final inv in latestAllInvoices!) inv.id: inv.invoiceNumber,
    };

    final openInvoices =
        latestAllInvoices!
            .where((inv) => !inv.isVoided && inv.remainingAmount > 0.009)
            .toList(growable: true)
          ..sort((a, b) {
            final dateCmp = a.createdAt.compareTo(b.createdAt);
            return dateCmp != 0 ? dateCmp : a.id.compareTo(b.id);
          });

    final payments = latestPayments!
        .map(
          (payment) => PaymentWithInvoiceNumberRow(
            payment: payment,
            invoiceNumber: payment.invoiceId == null
                ? null
                : invoiceNumbers[payment.invoiceId],
          ),
        )
        .toList(growable: false);

    controller.add(
      PartyDetailsRow(
        party: party,
        invoices: latestFilteredInvoices!,
        openInvoices: openInvoices,
        payments: payments,
      ),
    );
  }

  partySub =
      (database.select(
        database.parties,
      )..where((p) => p.id.equals(partyId))).watchSingleOrNull().listen(
        (party) {
          hasPartyEvent = true;
          latestParty = party;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        },
      );

  filteredInvoicesSub = invoicesDao
      .watchByParty(partyId, startDate: startDate, endDate: endDate)
      .listen(
        (invoices) {
          latestFilteredInvoices = invoices;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        },
      );

  allInvoicesSub = invoicesDao
      .watchByParty(partyId)
      .listen(
        (invoices) {
          latestAllInvoices = invoices;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        },
      );

  paymentsSub = paymentsDao
      .watchByParty(partyId, startDate: startDate, endDate: endDate)
      .listen(
        (payments) {
          latestPayments = payments;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        },
      );

  controller.onCancel = () async {
    await partySub?.cancel();
    await filteredInvoicesSub?.cancel();
    await allInvoicesSub?.cancel();
    await paymentsSub?.cancel();
  };

  return controller.stream;
}
