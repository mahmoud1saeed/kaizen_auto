import '../entities/invoice_entity.dart';
import '../entities/invoice_enums.dart';

/// Repository contract for managing sale/purchase invoices and related lookups.
abstract interface class InvoicesRepository {
  Stream<List<InvoiceEntity>> watchInvoices();

  Stream<InvoiceDetailsEntity?> watchInvoiceDetails(int invoiceId);

  Stream<List<InvoicePartyOption>> watchParties(InvoicePartyType type);

  Stream<List<InvoiceProductOption>> watchActiveProducts();

  Future<InvoicePartyOption> createParty(CreatePartyInput input);

  Future<InvoiceEntity> createInvoice(CreateInvoiceInput input);

  Future<void> voidInvoice(int invoiceId);
}
