import '../../../../../core/widgets/date_range_filter_bar.dart';
import '../../../domain/entities/party_entity.dart';

enum PartyDetailsStatus { initial, loading, loaded, notFound, error }

/// Active tab displayed inside the Party Details screen.
enum PartyDetailsSection { invoices, payments }

/// Immutable state for [PartyDetailsCubit].
class PartyDetailsState {
  const PartyDetailsState({
    this.status = PartyDetailsStatus.initial,
    this.dateFilter = DateRangeFilter.all,
    this.activeSection = PartyDetailsSection.invoices,
    this.details,
    this.errorMessage,
  });

  final PartyDetailsStatus status;
  final DateRangeFilter dateFilter;
  final PartyDetailsSection activeSection;
  final PartyDetailsEntity? details;
  final String? errorMessage;

  PartyDetailsState copyWith({
    PartyDetailsStatus? status,
    DateRangeFilter? dateFilter,
    PartyDetailsSection? activeSection,
    PartyDetailsEntity? details,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) => PartyDetailsState(
    status: status ?? this.status,
    dateFilter: dateFilter ?? this.dateFilter,
    activeSection: activeSection ?? this.activeSection,
    details: details ?? this.details,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
  );
}
