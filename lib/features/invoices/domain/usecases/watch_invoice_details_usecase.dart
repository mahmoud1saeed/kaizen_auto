import '../entities/invoice_entity.dart';
import '../repositories/invoices_repository.dart';

/// Streams a single invoice with its line items and linked payments.
class WatchInvoiceDetailsUseCase {
  const WatchInvoiceDetailsUseCase({required this._repository});

  final InvoicesRepository _repository;

  Stream<InvoiceDetailsEntity?> call(int invoiceId) =>
      _repository.watchInvoiceDetails(invoiceId);
}
