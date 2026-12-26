import '../entities/invoice_entity.dart';
import '../repositories/invoices_repository.dart';

/// Streams non-archived products available for invoice line items.
class WatchInvoiceProductsUseCase {
  const WatchInvoiceProductsUseCase({required this._repository});

  final InvoicesRepository _repository;

  Stream<List<InvoiceProductOption>> call() =>
      _repository.watchActiveProducts();
}
