import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/date_range_filter_bar.dart';
import '../../../domain/entities/party_entity.dart';
import '../../../domain/entities/party_enums.dart';
import '../../../domain/entities/party_failure.dart';
import '../../../domain/usecases/add_party_usecase.dart';
import '../../../domain/usecases/get_open_invoices_for_party_usecase.dart';
import '../../../domain/usecases/record_payment_usecase.dart';
import '../../../domain/usecases/update_party_usecase.dart';
import '../../../domain/usecases/watch_parties_ledger_usecase.dart';
import 'parties_list_state.dart';

/// Manages the reactive Parties (`الحسابات`) ledger screen, filters, and quick actions.
class PartiesListCubit extends Cubit<PartiesListState> {
  PartiesListCubit({
    required this._watchPartiesLedgerUseCase,
    required this._getOpenInvoicesForPartyUseCase,
    required this._addPartyUseCase,
    required this._updatePartyUseCase,
    required this._recordPaymentUseCase,
  }) : super(const PartiesListState());

  final WatchPartiesLedgerUseCase _watchPartiesLedgerUseCase;
  final GetOpenInvoicesForPartyUseCase _getOpenInvoicesForPartyUseCase;
  final AddPartyUseCase _addPartyUseCase;
  final UpdatePartyUseCase _updatePartyUseCase;
  final RecordPaymentUseCase _recordPaymentUseCase;

  StreamSubscription<List<PartyLedgerSummary>>? _partiesSub;

  void startWatching() {
    _subscribe(type: state.activeType, filter: state.dateFilter);
  }

  void retry() => _subscribe(type: state.activeType, filter: state.dateFilter);

  void setActiveType(LedgerPartyType type) {
    if (state.activeType == type) return;
    emit(state.copyWith(activeType: type, clearErrorMessage: true));
    _subscribe(type: type, filter: state.dateFilter);
  }

  void setDateFilter(DateRangeFilter filter) {
    if (state.dateFilter == filter) return;
    emit(state.copyWith(dateFilter: filter, clearErrorMessage: true));
    _subscribe(type: state.activeType, filter: filter);
  }

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void clearSearch() => emit(state.copyWith(searchQuery: ''));

  Future<List<PartyInvoiceSummary>> getOpenInvoices(int partyId) =>
      _getOpenInvoicesForPartyUseCase(partyId);

  Future<String?> addParty(PartyFormInput input) async {
    try {
      await _addPartyUseCase(input);
      return null;
    } on PartyFailure catch (e) {
      return e.message;
    } catch (_) {
      return 'تعذر حفظ الحساب الجديد، يرجى المحاولة مرة أخرى';
    }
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

  void _subscribe({
    required LedgerPartyType type,
    required DateRangeFilter filter,
  }) {
    emit(
      state.copyWith(
        status: PartiesListStatus.loading,
        clearErrorMessage: true,
      ),
    );
    _partiesSub?.cancel();
    _partiesSub =
        _watchPartiesLedgerUseCase(
          type: type,
          startDate: filter.startDate,
          endDate: filter.endDate,
        ).listen(
          (parties) {
            emit(
              state.copyWith(
                status: PartiesListStatus.loaded,
                parties: parties,
                clearErrorMessage: true,
              ),
            );
          },
          onError: (_) {
            emit(
              state.copyWith(
                status: PartiesListStatus.error,
                errorMessage: 'تعذر تحميل الحسابات، يرجى المحاولة مرة أخرى',
              ),
            );
          },
        );
  }

  @override
  Future<void> close() async {
    await _partiesSub?.cancel();
    return super.close();
  }
}
