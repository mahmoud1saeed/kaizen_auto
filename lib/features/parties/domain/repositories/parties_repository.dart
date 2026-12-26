import '../entities/party_entity.dart';
import '../entities/party_enums.dart';

/// Repository contract for managing customers, suppliers, balances, and payments.
abstract interface class PartiesRepository {
  Stream<List<PartyLedgerSummary>> watchPartiesLedger({
    required LedgerPartyType type,
    DateTime? startDate,
    DateTime? endDate,
  });

  Stream<PartyDetailsEntity?> watchPartyDetails({
    required int partyId,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<List<PartyInvoiceSummary>> getOpenInvoicesForParty(int partyId);

  Future<PartyEntity> addParty(PartyFormInput input);

  Future<void> updateParty(PartyFormInput input);

  Future<void> recordPayment(RecordPaymentInput input);
}
