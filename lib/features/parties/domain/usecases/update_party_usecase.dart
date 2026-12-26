import '../entities/party_entity.dart';
import '../entities/party_failure.dart';
import '../repositories/parties_repository.dart';

/// Validates and updates an existing customer or supplier.
class UpdatePartyUseCase {
  const UpdatePartyUseCase({required this._repository});

  final PartiesRepository _repository;

  Future<void> call(PartyFormInput input) {
    final id = input.id;
    if (id == null || id <= 0) {
      throw const PartyFailure('تعذر تحديد الحساب المطلوب تعديله');
    }
    final name = input.name.trim();
    if (name.isEmpty) {
      throw const PartyFailure('يرجى إدخال اسم العميل أو المورد');
    }
    final phone = input.phone?.trim();
    final notes = input.notes?.trim();
    return _repository.updateParty(
      PartyFormInput(
        id: id,
        name: name,
        type: input.type,
        phone: (phone == null || phone.isEmpty) ? null : phone,
        notes: (notes == null || notes.isEmpty) ? null : notes,
      ),
    );
  }
}
