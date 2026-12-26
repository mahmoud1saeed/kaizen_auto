import 'dart:async';

import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// Local read model pairing a [Party] with its computed balance for a period.
class PartyLedgerRow {
  const PartyLedgerRow({
    required this.party,
    required this.remainingBalance,
    required this.activeInvoicesCount,
  });

  final Party party;
  final double remainingBalance;
  final int activeInvoicesCount;
}

/// Payment row paired with its optional linked invoice number.
class PaymentWithInvoiceNumberRow {
  const PaymentWithInvoiceNumberRow({
    required this.payment,
    required this.invoiceNumber,
  });

  final Payment payment;
  final String? invoiceNumber;
}

/// Full local read model for the Party Details screen.
class PartyDetailsRow {
  const PartyDetailsRow({
    required this.party,
    required this.invoices,
    required this.openInvoices,
    required this.payments,
  });

  final Party party;
  final List<Invoice> invoices;
  final List<Invoice> openInvoices;
  final List<PaymentWithInvoiceNumberRow> payments;
}

/// Local Drift data source coordinating `PartiesDao`, `InvoicesDao`,
/// and `PaymentsDao` including atomic settlement transactions.
class PartiesLocalDataSource {
  const PartiesLocalDataSource({
    required this._database,
    required this._partiesDao,
    required this._invoicesDao,
    required this._paymentsDao,
  });

  final AppDatabase _database;
  final PartiesDao _partiesDao;
  final InvoicesDao _invoicesDao;
  final PaymentsDao _paymentsDao;

  /// Reactively watches parties of [type] paired with non-voided remaining
  /// balances from invoices in the optional `[startDate, endDate]` window.
  Stream<List<PartyLedgerRow>> watchPartiesLedger({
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
        balanceByParty[partyId] = _roundMoney(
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

    partiesSub = _partiesDao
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

    invoicesSub = _invoicesDao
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

  /// Reactively watches a party, its filtered invoices and payments, plus all
  /// currently open (unpaid/partial, non-voided) invoices for settlement.
  Stream<PartyDetailsRow?> watchPartyDetails({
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
        (_database.select(_database.parties)
              ..where((p) => p.id.equals(partyId)))
            .watchSingleOrNull()
            .listen(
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

    filteredInvoicesSub = _invoicesDao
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

    allInvoicesSub = _invoicesDao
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

    paymentsSub = _paymentsDao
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

  Future<List<Invoice>> getOpenInvoicesForParty(int partyId) =>
      _invoicesDao.getOpenByParty(partyId);

  Future<Party> insertParty({
    required String name,
    required PartyType type,
    String? phone,
    String? notes,
  }) async {
    final id = await _partiesDao.insertParty(
      PartiesCompanion.insert(
        name: name,
        type: type,
        phone: Value(phone),
        notes: Value(notes),
      ),
    );
    final created = await _partiesDao.getById(id);
    if (created == null) {
      throw const PartiesDataException('تعذر استرجاع بيانات الحساب الجديد');
    }
    return created;
  }

  Future<void> updateParty({
    required int id,
    required String name,
    required PartyType type,
    String? phone,
    String? notes,
  }) async {
    final updated = await _partiesDao.updateParty(
      Party(id: id, name: name, type: type, phone: phone, notes: notes),
    );
    if (!updated) {
      throw const PartiesDataException('تعذر تحديث بيانات الحساب');
    }
  }

  /// Atomically inserts a `payments` row and updates the target invoice's
  /// `paidAmount`, `remainingAmount`, and `paymentStatus`.
  Future<void> recordPaymentAtomically({
    required int partyId,
    required int invoiceId,
    required double amount,
    String? note,
  }) {
    return _database.transaction(() async {
      final party = await _partiesDao.getById(partyId);
      if (party == null) {
        throw const PartiesDataException('الحساب غير موجود');
      }

      final invoice = await _invoicesDao.getById(invoiceId);
      if (invoice == null || invoice.partyId != partyId) {
        throw const PartiesDataException(
          'الفاتورة المحددة غير مرتبطة بهذا الحساب',
        );
      }
      if (invoice.isVoided) {
        throw const PartiesDataException('لا يمكن تسجيل سداد على فاتورة ملغاة');
      }

      final currentRemaining = _roundMoney(invoice.remainingAmount);
      if (currentRemaining <= 0.009) {
        throw const PartiesDataException('تم سداد هذه الفاتورة بالكامل مسبقاً');
      }

      final roundedAmount = _roundMoney(amount);
      if (!amount.isFinite || roundedAmount <= 0) {
        throw const PartiesDataException('مبلغ السداد يجب أن يكون أكبر من صفر');
      }
      if (roundedAmount > currentRemaining + 0.001) {
        throw const PartiesDataException(
          'مبلغ السداد لا يمكن أن يتجاوز المبلغ المتبقي للفاتورة',
        );
      }

      final effectiveAmount = roundedAmount > currentRemaining
          ? currentRemaining
          : roundedAmount;
      final rawRemaining = _roundMoney(currentRemaining - effectiveAmount);
      final newRemaining = rawRemaining <= 0.009 ? 0.0 : rawRemaining;
      final newPaid = _roundMoney(invoice.total - newRemaining);
      final newStatus = newRemaining == 0
          ? PaymentStatus.paid
          : PaymentStatus.partial;

      final defaultNote = newRemaining == 0
          ? 'سداد باقي الفاتورة - ${invoice.invoiceNumber}'
          : 'دفعة سداد - ${invoice.invoiceNumber}';

      await _paymentsDao.insertPayment(
        PaymentsCompanion.insert(
          partyId: partyId,
          invoiceId: Value(invoiceId),
          amount: effectiveAmount,
          note: Value((note == null || note.isEmpty) ? defaultNote : note),
          paidAt: Value(DateTime.now()),
        ),
      );

      await _invoicesDao.updatePaymentTotals(
        invoiceId: invoiceId,
        paidAmount: newPaid,
        remainingAmount: newRemaining,
        paymentStatus: newStatus,
      );
    });
  }

  double _roundMoney(double value) => (value * 100).round() / 100.0;
}

/// Internal data-layer exception carrying a safe Arabic message.
class PartiesDataException implements Exception {
  const PartiesDataException(this.message);

  final String message;
}
