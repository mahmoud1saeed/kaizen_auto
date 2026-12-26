import '../entities/party_entity.dart';
import '../entities/party_failure.dart';
import '../repositories/parties_repository.dart';

/// Validates and persists a new customer or supplier.
class AddPartyUseCase {
  const AddPartyUseCase({required this._repository});

  final PartiesRepository _repository;

  Future<PartyEntity> call(PartyFormInput input) {
    final name = input.name.trim();
    if (name.isEmpty) {
      throw const PartyFailure('يرجى إدخال اسم العميل أو المورد');
    }
    final phone = input.phone?.trim();
    final notes = input.notes?.trim();
    return _repository.addParty(
      PartyFormInput(
        name: name,
        type: input.type,
        phone: (phone == null || phone.isEmpty) ? null : phone,
        notes: (notes == null || notes.isEmpty) ? null : notes,
      ),
    );
  }
}
