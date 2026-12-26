import '../entities/invoice_entity.dart';
import '../entities/invoice_enums.dart';
import '../repositories/invoices_repository.dart';

/// Streams customers or suppliers for the invoice party picker.
class WatchPartiesUseCase {
  const WatchPartiesUseCase({required this._repository});

  final InvoicesRepository _repository;

  Stream<List<InvoicePartyOption>> call(InvoicePartyType type) =>
      _repository.watchParties(type);
}
