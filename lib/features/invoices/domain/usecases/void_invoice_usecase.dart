import '../entities/invoice_failure.dart';
import '../repositories/invoices_repository.dart';

/// Atomically voids an invoice, reverses product stock, and logs void movements.
class VoidInvoiceUseCase {
  const VoidInvoiceUseCase({required this._repository});

  final InvoicesRepository _repository;

  Future<InvoiceResult<void>> call(int invoiceId) async {
    try {
      await _repository.voidInvoice(invoiceId);
      return const InvoiceSuccess(null);
    } on InvoiceFailure catch (failure) {
      return InvoiceError(failure);
    } catch (_) {
      return const InvoiceError(
        InvoiceFailure('تعذر إلغاء الفاتورة، يرجى المحاولة مرة أخرى'),
      );
    }
  }
}
