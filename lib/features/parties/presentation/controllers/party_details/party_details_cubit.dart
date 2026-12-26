import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/date_range_filter_bar.dart';
import '../../../domain/entities/party_entity.dart';
import '../../../domain/entities/party_failure.dart';
import '../../../domain/usecases/record_payment_usecase.dart';
import '../../../domain/usecases/update_party_usecase.dart';
import '../../../domain/usecases/watch_party_details_usecase.dart';
import 'party_details_state.dart';

/// Manages the reactive Party Details ledger screen, period filter, and settlement.
class PartyDetailsCubit extends Cubit<PartyDetailsState> {
  PartyDetailsCubit({
    required this._partyId,
    required this._watchPartyDetailsUseCase,
    required this._updatePartyUseCase,
    required this._recordPaymentUseCase,
    DateRangeFilter initialDateFilter = DateRangeFilter.all,
  }) : super(PartyDetailsState(dateFilter: initialDateFilter));

  final int _partyId;
  final WatchPartyDetailsUseCase _watchPartyDetailsUseCase;
  final UpdatePartyUseCase _updatePartyUseCase;
  final RecordPaymentUseCase _recordPaymentUseCase;

  StreamSubscription<PartyDetailsEntity?>? _detailsSub;

  void startWatching() => _subscribe(state.dateFilter);

  void retry() => _subscribe(state.dateFilter);

  void setDateFilter(DateRangeFilter filter) {
    if (state.dateFilter == filter) return;
    emit(state.copyWith(dateFilter: filter, clearErrorMessage: true));
    _subscribe(filter);
  }

  void setActiveSection(PartyDetailsSection section) {
    if (state.activeSection == section) return;
    emit(state.copyWith(activeSection: section));
  }

  Future<String?> updateParty(PartyFormInput input) async {
    try {
      await _updatePartyUseCase(input);
      return null;
    } on PartyFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'تعذر تعديل بيانات الحساب، يرجى المحاولة مرة أخرى';
    }
  }

  Future<String?> recordPayment(RecordPaymentInput input) async {
    try {
      await _recordPaymentUseCase(input);
      return null;
    } on PartyFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'تعذر تسجيل دفعة السداد، يرجى المحاولة مرة أخرى';
    }
  }

  void _subscribe(DateRangeFilter filter) {
    emit(
      state.copyWith(
        status: PartyDetailsStatus.loading,
        clearErrorMessage: true,
      ),
    );
    _detailsSub?.cancel();
    _detailsSub =
        _watchPartyDetailsUseCase(
          partyId: _partyId,
          startDate: filter.startDate,
          endDate: filter.endDate,
        ).listen(
          (details) {
            if (details == null) {
              emit(
                state.copyWith(
                  status: PartyDetailsStatus.notFound,
                  clearErrorMessage: true,
                ),
              );
              return;
            }
            emit(
              state.copyWith(
                status: PartyDetailsStatus.loaded,
                details: details,
                clearErrorMessage: true,
              ),
            );
          },
          onError: (_) {
            emit(
              state.copyWith(
                status: PartyDetailsStatus.error,
                errorMessage:
                    'تعذر تحميل تفاصيل الحساب، يرجى المحاولة مرة أخرى',
              ),
            );
          },
        );
  }

  @override
  Future<void> close() async {
    await _detailsSub?.cancel();
    return super.close();
  }
}
