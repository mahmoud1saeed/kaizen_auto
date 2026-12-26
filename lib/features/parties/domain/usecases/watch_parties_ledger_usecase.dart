import '../entities/party_entity.dart';
import '../entities/party_enums.dart';
import '../repositories/parties_repository.dart';

/// Watches parties of a given type paired with non-voided balances for a period.
class WatchPartiesLedgerUseCase {
  const WatchPartiesLedgerUseCase({required this._repository});

  final PartiesRepository _repository;

  Stream<List<PartyLedgerSummary>> call({
    required LedgerPartyType type,
    DateTime? startDate,
    DateTime? endDate,
  }) => _repository.watchPartiesLedger(
    type: type,
    startDate: startDate,
    endDate: endDate,
  );
}
