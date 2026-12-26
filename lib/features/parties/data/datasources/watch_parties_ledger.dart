import 'dart:async';

import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource_models.dart';

/// Reactively watches parties of [type] paired with non-voided remaining
/// balances from invoices in the optional `[startDate, endDate]` window.
Stream<List<PartyLedgerRow>> watchPartiesLedgerStream({
  required PartiesDao partiesDao,
  required InvoicesDao invoicesDao,
  required PartyType type,
  DateTime? startDate,
  DateTime? endDate,
}) {
  final controller = StreamController<List<PartyLedgerRow>>();
  StreamSubscription<List<Party>>? partiesSub;
  StreamSubscription<List<Invoice>>? invoicesSub;

  List<Party>? latestParties;
  List<Invoice>? latestInvoices;

  void emitIfReady() {
    if (controller.isClosed ||
        latestParties == null ||
        latestInvoices == null) {
      return;
    }

    final balanceByParty = <int, double>{};
    final countByParty = <int, int>{};

    for (final invoice in latestInvoices!) {
      final partyId = invoice.partyId;
      if (partyId == null || invoice.isVoided) continue;
      countByParty[partyId] = (countByParty[partyId] ?? 0) + 1;
      balanceByParty[partyId] = roundPartyMoney(
        (balanceByParty[partyId] ?? 0) + invoice.remainingAmount,
      );
    }

    final rows = latestParties!
        .map(
          (party) => PartyLedgerRow(
            party: party,
            remainingBalance: balanceByParty[party.id] ?? 0,
            activeInvoicesCount: countByParty[party.id] ?? 0,
          ),
        )
        .toList(growable: false);

    controller.add(rows);
  }

  partiesSub = partiesDao
      .watchByType(type)
      .listen(
        (parties) {
          latestParties = parties;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        },
      );

  invoicesSub = invoicesDao
      .watchAll(startDate: startDate, endDate: endDate)
      .listen(
        (invoices) {
          latestInvoices = invoices;
          emitIfReady();
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) controller.addError(error, stackTrace);
        },
      );

  controller.onCancel = () async {
    await partiesSub?.cancel();
    await invoicesSub?.cancel();
  };

  return controller.stream;
}
