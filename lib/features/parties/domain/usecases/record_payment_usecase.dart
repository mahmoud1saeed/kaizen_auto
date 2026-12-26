import '../entities/party_entity.dart';
import '../entities/party_failure.dart';
import '../repositories/parties_repository.dart';

/// Validates and records a payment settlement atomically against an invoice.
class RecordPaymentUseCase {
  const RecordPaymentUseCase({required this._repository});

  final PartiesRepository _repository;

  Future<void> call(RecordPaymentInput input) {
    if (!input.amount.isFinite || input.amount <= 0) {
      throw const PartyFailure('يرجى إدخال مبلغ سداد صحيح أكبر من صفر');
    }
    final note = input.note?.trim();
    return _repository.recordPayment(
      RecordPaymentInput(
        partyId: input.partyId,
        invoiceId: input.invoiceId,
        amount: input.amount,
        note: (note == null || note.isEmpty) ? null : note,
      ),
    );
  }
}
