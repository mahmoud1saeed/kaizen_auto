import '../entities/invoice_entity.dart';
import '../entities/invoice_enums.dart';
import '../entities/invoice_failure.dart';
import '../repositories/invoices_repository.dart';

/// Validates and creates a new customer or supplier from the invoice flow.
class CreatePartyUseCase {
  const CreatePartyUseCase({required this._repository});

  final InvoicesRepository _repository;

  Future<InvoiceResult<InvoicePartyOption>> call(CreatePartyInput input) async {
    final trimmedName = input.name.trim();
    if (trimmedName.isEmpty) {
      final roleLabel = input.type == InvoicePartyType.customer
          ? 'العميل'
          : 'المورد';
      return InvoiceError(InvoiceFailure('يرجى إدخال اسم $roleLabel'));
    }

    final trimmedPhone = input.phone?.trim();
    final trimmedNotes = input.notes?.trim();

    try {
      final created = await _repository.createParty(
        CreatePartyInput(
          name: trimmedName,
          type: input.type,
          phone: (trimmedPhone == null || trimmedPhone.isEmpty)
              ? null
              : trimmedPhone,
          notes: (trimmedNotes == null || trimmedNotes.isEmpty)
              ? null
              : trimmedNotes,
        ),
      );
      return InvoiceSuccess(created);
    } on InvoiceFailure catch (failure) {
      return InvoiceError(failure);
    } catch (_) {
      return const InvoiceError(
        InvoiceFailure('تعذر حفظ الطرف الجديد، يرجى المحاولة مرة أخرى'),
      );
    }
  }
}
