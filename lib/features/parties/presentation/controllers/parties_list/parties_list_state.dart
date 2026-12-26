import '../../../../../core/widgets/date_range_filter_bar.dart';
import '../../../domain/entities/party_entity.dart';
import '../../../domain/entities/party_enums.dart';

enum PartiesListStatus { initial, loading, loaded, error }

/// Immutable state for [PartiesListCubit].
class PartiesListState {
  const PartiesListState({
    this.status = PartiesListStatus.initial,
    this.activeType = LedgerPartyType.customer,
    this.dateFilter = DateRangeFilter.all,
    this.parties = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  final PartiesListStatus status;
  final LedgerPartyType activeType;
  final DateRangeFilter dateFilter;
  final List<PartyLedgerSummary> parties;
  final String searchQuery;
  final String? errorMessage;

  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;

  /// Parties matching the current search query (by name or phone).
  List<PartyLedgerSummary> get filteredParties {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return parties;
    return parties
        .where((item) {
          final matchesName = item.party.name.toLowerCase().contains(query);
          final phone = item.party.phone?.toLowerCase() ?? '';
          final matchesPhone = phone.contains(query);
          return matchesName || matchesPhone;
        })
        .toList(growable: false);
  }

  /// Total remaining receivables/payables across all parties of [activeType]
  /// for the active date range (excluding voided invoices).
  double get totalRemainingBalance =>
      parties.fold(0, (sum, item) => sum + item.remainingBalance);

  PartiesListState copyWith({
    PartiesListStatus? status,
    LedgerPartyType? activeType,
    DateRangeFilter? dateFilter,
    List<PartyLedgerSummary>? parties,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => PartiesListState(
    status: status ?? this.status,
    activeType: activeType ?? this.activeType,
    dateFilter: dateFilter ?? this.dateFilter,
    parties: parties ?? this.parties,
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}
