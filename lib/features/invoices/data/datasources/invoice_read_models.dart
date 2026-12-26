import 'package:kaizen_auto/core/database/app_database.dart';

/// Joined read model pairing an [Invoice] row with its optional [Party] row.
class InvoiceWithPartyRow {
  const InvoiceWithPartyRow({required this.invoice, required this.party});

  final Invoice invoice;
  final Party? party;
}

/// Full local read model for the invoice details view.
class InvoiceDetailsRow {
  const InvoiceDetailsRow({
    required this.invoice,
    required this.party,
    required this.items,
    required this.payments,
  });

  final Invoice invoice;
  final Party? party;
  final List<InvoiceItem> items;
  final List<Payment> payments;
}

/// Internal data-layer exception carrying a safe Arabic message.
class InvoicesDataException implements Exception {
  const InvoicesDataException(this.message);

  final String message;
}
