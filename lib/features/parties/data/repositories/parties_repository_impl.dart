import '../../../../core/database/app_database.dart';
import '../../domain/entities/party_entity.dart';
import '../../domain/entities/party_enums.dart';
import '../../domain/entities/party_failure.dart';
import '../../domain/repositories/parties_repository.dart';
import '../datasources/parties_local_datasource.dart';

/// Drift-backed implementation of [PartiesRepository].
class PartiesRepositoryImpl implements PartiesRepository {
  const PartiesRepositoryImpl({required this._localDataSource});

  final PartiesLocalDataSource _localDataSource;

  @override
  Stream<List<PartyLedgerSummary>> watchPartiesLedger({
    required LedgerPartyType type,
    DateTime? startDate,
    DateTime? endDate,
  }) => _localDataSource
      .watchPartiesLedger(
        type: _toDbPartyType(type),
        startDate: startDate,
        endDate: endDate,
      )
      .map(
        (rows) => rows
            .map(
              (row) => PartyLedgerSummary(
                party: _mapParty(row.party),
                remainingBalance: row.remainingBalance,
                activeInvoicesCount: row.activeInvoicesCount,
              ),
            )
            .toList(growable: false),
      );

  @override
  Stream<PartyDetailsEntity?> watchPartyDetails({
    required int partyId,
    DateTime? startDate,
    DateTime? endDate,
  }) => _localDataSource
      .watchPartyDetails(
        partyId: partyId,
        startDate: startDate,
        endDate: endDate,
      )
      .map((row) {
        if (row == null) return null;
        return PartyDetailsEntity(
          party: _mapParty(row.party),
          invoices: row.invoices.map(_mapInvoice).toList(growable: false),
          openInvoices: row.openInvoices
              .map(_mapInvoice)
              .toList(growable: false),
          payments: row.payments.map(_mapPayment).toList(growable: false),
        );
      });

  @override
  Future<List<PartyInvoiceSummary>> getOpenInvoicesForParty(
    int partyId,
  ) async {
    final rows = await _localDataSource.getOpenInvoicesForParty(partyId);
    return rows.map(_mapInvoice).toList(growable: false);
  }

  @override
  Future<PartyEntity> addParty(PartyFormInput input) async {
    try {
      final created = await _localDataSource.insertParty(
        name: input.name,
        type: _toDbPartyType(input.type),
        phone: input.phone,
        notes: input.notes,
      );
      return _mapParty(created);
    } on PartiesDataException catch (e) {
      throw PartyFailure(e.message);
    }
  }

  @override
  Future<void> updateParty(PartyFormInput input) async {
    try {
      await _localDataSource.updateParty(
        id: input.id!,
        name: input.name,
        type: _toDbPartyType(input.type),
        phone: input.phone,
        notes: input.notes,
      );
    } on PartiesDataException catch (e) {
      throw PartyFailure(e.message);
    }
  }

  @override
  Future<void> recordPayment(RecordPaymentInput input) async {
    try {
      await _localDataSource.recordPaymentAtomically(
        partyId: input.partyId,
        invoiceId: input.invoiceId,
        amount: input.amount,
        note: input.note,
      );
    } on PartiesDataException catch (e) {
      throw PartyFailure(e.message);
    }
  }

  PartyEntity _mapParty(Party party) => PartyEntity(
    id: party.id,
    name: party.name,
    type: _fromDbPartyType(party.type),
    phone: party.phone,
    notes: party.notes,
  );

  PartyInvoiceSummary _mapInvoice(Invoice invoice) => PartyInvoiceSummary(
    id: invoice.id,
    invoiceNumber: invoice.invoiceNumber,
    total: invoice.total,
    paidAmount: invoice.paidAmount,
    remainingAmount: invoice.remainingAmount,
    paymentStatus: _fromDbPaymentStatus(invoice.paymentStatus),
    isVoided: invoice.isVoided,
    createdAt: invoice.createdAt,
  );

  PartyPaymentEntity _mapPayment(PaymentWithInvoiceNumberRow row) =>
      PartyPaymentEntity(
        id: row.payment.id,
        partyId: row.payment.partyId,
        invoiceId: row.payment.invoiceId,
        invoiceNumber: row.invoiceNumber,
        amount: row.payment.amount,
        note: row.payment.note,
        paidAt: row.payment.paidAt,
      );

  PartyType _toDbPartyType(LedgerPartyType type) => switch (type) {
    LedgerPartyType.customer => PartyType.customer,
    LedgerPartyType.supplier => PartyType.supplier,
  };

  LedgerPartyType _fromDbPartyType(PartyType type) => switch (type) {
    PartyType.customer => LedgerPartyType.customer,
    PartyType.supplier => LedgerPartyType.supplier,
  };

  LedgerPaymentStatus _fromDbPaymentStatus(PaymentStatus status) =>
      switch (status) {
        PaymentStatus.paid => LedgerPaymentStatus.paid,
        PaymentStatus.partial => LedgerPaymentStatus.partial,
        PaymentStatus.credit => LedgerPaymentStatus.credit,
      };
}
