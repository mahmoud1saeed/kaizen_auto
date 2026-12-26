import '../entities/invoice_entity.dart';
import '../repositories/invoices_repository.dart';

/// Streams all invoices ordered newest-first with linked party names.
class WatchInvoicesUseCase {
  const WatchInvoicesUseCase({required this._repository});

  final InvoicesRepository _repository;

  Stream<List<InvoiceEntity>> call() => _repository.watchInvoices();
}
