import '../entities/party_entity.dart';
import '../repositories/parties_repository.dart';

/// Loads all non-voided open invoices for a party so payments can be settled.
class GetOpenInvoicesForPartyUseCase {
  const GetOpenInvoicesForPartyUseCase({required this._repository});

  final PartiesRepository _repository;

  Future<List<PartyInvoiceSummary>> call(int partyId) =>
      _repository.getOpenInvoicesForParty(partyId);
}
