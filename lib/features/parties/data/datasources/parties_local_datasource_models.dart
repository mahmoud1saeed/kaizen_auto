import 'package:kaizen_auto/core/database/app_database.dart';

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

/// Internal data-layer exception carrying a safe Arabic message.
class PartiesDataException implements Exception {
  const PartiesDataException(this.message);

  final String message;
}

/// Rounds a monetary amount to 2 decimal places.
double roundPartyMoney(double value) => (value * 100).round() / 100.0;
