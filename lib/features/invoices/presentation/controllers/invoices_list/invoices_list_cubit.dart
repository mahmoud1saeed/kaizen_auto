import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/invoice_entity.dart';
import '../../../domain/entities/invoice_enums.dart';
import '../../../domain/usecases/watch_invoices_usecase.dart';
import 'invoices_list_state.dart';

/// Manages the reactive Invoices list screen and its type/status/search filters.
class InvoicesListCubit extends Cubit<InvoicesListState> {
  InvoicesListCubit({required this._watchInvoicesUseCase})
    : super(const InvoicesListState());

  final WatchInvoicesUseCase _watchInvoicesUseCase;

  StreamSubscription<List<InvoiceEntity>>? _invoicesSub;

  void startWatching() {
    if (state.status == InvoicesListStatus.loading) return;
    emit(
      state.copyWith(
        status: InvoicesListStatus.loading,
        clearErrorMessage: true,
      ),
    );
    _invoicesSub?.cancel();
    _invoicesSub = _watchInvoicesUseCase().listen(
      (invoices) {
        emit(
          state.copyWith(
            status: InvoicesListStatus.loaded,
            invoices: invoices,
            clearErrorMessage: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: InvoicesListStatus.error,
            errorMessage: 'تعذر تحميل قائمة الفواتير، يرجى المحاولة مرة أخرى',
          ),
        );
      },
    );
  }

  void retry() => startWatching();

  void setTypeFilter(InvoiceTypeFilter filter) =>
      emit(state.copyWith(typeFilter: filter));

  void setPaymentStatusFilter(InvoicePaymentStatus? status) {
    if (status == null || state.paymentStatusFilter == status) {
      emit(state.copyWith(clearPaymentStatusFilter: true));
    } else {
      emit(state.copyWith(paymentStatusFilter: status));
    }
  }

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void clearFilters() => emit(
    state.copyWith(
      typeFilter: InvoiceTypeFilter.all,
      clearPaymentStatusFilter: true,
      searchQuery: '',
    ),
  );

  @override
  Future<void> close() async {
    await _invoicesSub?.cancel();
    return super.close();
  }
}
