import '../entities/invoice_entity.dart';
import '../entities/invoice_enums.dart';
import '../entities/invoice_failure.dart';
import '../repositories/invoices_repository.dart';

/// Validates invoice business rules and persists the invoice atomically.
class CreateInvoiceUseCase {
  const CreateInvoiceUseCase({required this._repository});

  final InvoicesRepository _repository;

  Future<InvoiceResult<InvoiceEntity>> call(CreateInvoiceInput input) async {
    if (input.items.isEmpty) {
      return const InvoiceError(
        InvoiceFailure('أضف صنفاً واحداً على الأقل قبل حفظ الفاتورة'),
      );
    }

    double subtotal = 0;
    for (final item in input.items) {
      if (item.quantity <= 0) {
        return const InvoiceError(
          InvoiceFailure('يجب أن تكون كمية كل صنف أكبر من صفر'),
        );
      }
      if (item.unitPrice < 0) {
        return const InvoiceError(
          InvoiceFailure('لا يمكن أن يكون سعر الوحدة قيمة سالبة'),
        );
      }
      subtotal += item.quantity * item.unitPrice;
    }

    if (input.discount < 0) {
      return const InvoiceError(
        InvoiceFailure('لا يمكن أن يكون الخصم قيمة سالبة'),
      );
    }
    if (input.discount > subtotal) {
      return const InvoiceError(
        InvoiceFailure('قيمة الخصم لا يمكن أن تتجاوز المجموع الفرعي'),
      );
    }

    final total = subtotal - input.discount;
    if (total <= 0) {
      return const InvoiceError(
        InvoiceFailure('الإجمالي النهائي للفاتورة يجب أن يكون أكبر من صفر'),
      );
    }

    if (input.paymentStatus != InvoicePaymentStatus.paid &&
        input.partyId == null) {
      final partyLabel = input.type == InvoiceDirection.sale
          ? 'العميل'
          : 'المورد';
      return InvoiceError(
        InvoiceFailure(
          'اختيار $partyLabel إجباري في حالة الدفع الجزئي أو الآجل',
        ),
      );
    }

    final double normalizedPaidAmount;
    switch (input.paymentStatus) {
      case InvoicePaymentStatus.paid:
        normalizedPaidAmount = total;
      case InvoicePaymentStatus.credit:
        normalizedPaidAmount = 0;
      case InvoicePaymentStatus.partial:
        if (input.paidAmount <= 0 || input.paidAmount >= total) {
          return const InvoiceError(
            InvoiceFailure(
              'المبلغ المدفوع في الدفع الجزئي يجب أن يكون أكبر من صفر وأقل من الإجمالي النهائي',
            ),
          );
        }
        normalizedPaidAmount = input.paidAmount;
    }

    try {
      final invoice = await _repository.createInvoice(
        CreateInvoiceInput(
          type: input.type,
          partyId: input.partyId,
          items: input.items,
          discount: input.discount,
          paymentStatus: input.paymentStatus,
          paidAmount: normalizedPaidAmount,
        ),
      );
      return InvoiceSuccess(invoice);
    } on InvoiceFailure catch (failure) {
      return InvoiceError(failure);
    } catch (_) {
      return const InvoiceError(
        InvoiceFailure('حدث خطأ أثناء حفظ الفاتورة، يرجى المحاولة مرة أخرى'),
      );
    }
  }
}
