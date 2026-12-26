import 'party_enums.dart';

/// Pure-domain customer or supplier entity.
class PartyEntity {
  const PartyEntity({
    required this.id,
    required this.name,
    required this.type,
    this.phone,
    this.notes,
  });

  final int id;
  final String name;
  final LedgerPartyType type;
  final String? phone;
  final String? notes;
}

/// Party paired with computed ledger balance for a selected date range.
class PartyLedgerSummary {
  const PartyLedgerSummary({
    required this.party,
    required this.remainingBalance,
    required this.activeInvoicesCount,
  });

  final PartyEntity party;
  final double remainingBalance;
  final int activeInvoicesCount;

  bool get isSettled => remainingBalance <= 0.009;
}

/// Lightweight invoice summary displayed in a party's ledger and payment picker.
class PartyInvoiceSummary {
  const PartyInvoiceSummary({
    required this.id,
    required this.invoiceNumber,
    required this.total,
    required this.paidAmount,
    required this.remainingAmount,
    required this.paymentStatus,
    required this.isVoided,
    required this.createdAt,
  });

  final int id;
  final String invoiceNumber;
  final double total;
  final double paidAmount;
  final double remainingAmount;
  final LedgerPaymentStatus paymentStatus;
  final bool isVoided;
  final DateTime createdAt;

  bool get isOpen => !isVoided && remainingAmount > 0.009;
}

/// Payment record shown in a party's payment history.
class PartyPaymentEntity {
  const PartyPaymentEntity({
    required this.id,
    required this.partyId,
    required this.invoiceId,
    required this.invoiceNumber,
    required this.amount,
    required this.note,
    required this.paidAt,
  });

  final int id;
  final int partyId;
  final int? invoiceId;
  final String? invoiceNumber;
  final double amount;
  final String? note;
  final DateTime paidAt;
}

/// Aggregate read model for the Party Details screen.
class PartyDetailsEntity {
  const PartyDetailsEntity({
    required this.party,
    required this.invoices,
    required this.openInvoices,
    required this.payments,
  });

  final PartyEntity party;
  final List<PartyInvoiceSummary> invoices;
  final List<PartyInvoiceSummary> openInvoices;
  final List<PartyPaymentEntity> payments;

  /// Non-voided invoices within the active date range.
  List<PartyInvoiceSummary> get _activeInvoices =>
      invoices.where((i) => !i.isVoided).toList(growable: false);

  double get periodTotalBilled =>
      _activeInvoices.fold(0, (sum, i) => sum + i.total);

  double get periodTotalPaid =>
      _activeInvoices.fold(0, (sum, i) => sum + i.paidAmount);

  double get periodRemainingBalance =>
      _activeInvoices.fold(0, (sum, i) => sum + i.remainingAmount);

  double get allTimeOpenBalance =>
      openInvoices.fold(0, (sum, i) => sum + i.remainingAmount);

  bool get hasOpenInvoices => openInvoices.isNotEmpty;
}

/// Input payload for creating or updating a customer/supplier.
class PartyFormInput {
  const PartyFormInput({
    required this.name,
    required this.type,
    this.id,
    this.phone,
    this.notes,
  });

  final int? id;
  final String name;
  final LedgerPartyType type;
  final String? phone;
  final String? notes;
}

/// Input payload for recording a settlement payment against an invoice.
class RecordPaymentInput {
  const RecordPaymentInput({
    required this.partyId,
    required this.invoiceId,
    required this.amount,
    this.note,
  });

  final int partyId;
  final int invoiceId;
  final double amount;
  final String? note;
}
