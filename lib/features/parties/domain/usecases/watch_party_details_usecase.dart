import '../entities/party_entity.dart';
import '../repositories/parties_repository.dart';

/// Watches a party's profile, linked invoices, open invoices, and payment history.
class WatchPartyDetailsUseCase {
  const WatchPartyDetailsUseCase({required this._repository});

  final PartiesRepository _repository;

  Stream<PartyDetailsEntity?> call({
    required int partyId,
    DateTime? startDate,
    DateTime? endDate,
  }) => _repository.watchPartyDetails(
    partyId: partyId,
    startDate: startDate,
    endDate: endDate,
  );
}
