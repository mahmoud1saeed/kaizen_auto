import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/invoice_entity.dart';
import '../../../domain/entities/invoice_failure.dart';
import '../../../domain/usecases/void_invoice_usecase.dart';
import '../../../domain/usecases/watch_invoice_details_usecase.dart';
import 'invoice_details_state.dart';

/// Watches a single invoice aggregate and handles atomic void/cancel actions.
class InvoiceDetailsCubit extends Cubit<InvoiceDetailsState> {
  InvoiceDetailsCubit({
    required this._invoiceId,
    required this._watchInvoiceDetailsUseCase,
    required this._voidInvoiceUseCase,
  }) : super(const InvoiceDetailsState());

  final int _invoiceId;
  final WatchInvoiceDetailsUseCase _watchInvoiceDetailsUseCase;
  final VoidInvoiceUseCase _voidInvoiceUseCase;

  StreamSubscription<InvoiceDetailsEntity?>? _detailsSub;

  void startWatching() {
    emit(
      state.copyWith(
        status: InvoiceDetailsStatus.loading,
        clearErrorMessage: true,
      ),
    );
    _detailsSub?.cancel();
    _detailsSub = _watchInvoiceDetailsUseCase(_invoiceId).listen(
      (details) {
        if (details == null) {
          emit(state.copyWith(status: InvoiceDetailsStatus.notFound));
          return;
        }
        emit(
          state.copyWith(
            status: InvoiceDetailsStatus.loaded,
            details: details,
            clearErrorMessage: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: InvoiceDetailsStatus.error,
            errorMessage: 'تعذر تحميل تفاصيل الفاتورة',
          ),
        );
      },
    );
  }

  Future<InvoiceResult<void>> voidInvoice() async {
    if (state.isVoiding) {
      return const InvoiceError(InvoiceFailure('جاري إلغاء الفاتورة...'));
    }

    emit(state.copyWith(isVoiding: true, clearErrorMessage: true));
    final result = await _voidInvoiceUseCase(_invoiceId);
    switch (result) {
      case InvoiceSuccess():
        emit(state.copyWith(isVoiding: false, clearErrorMessage: true));
      case InvoiceError(:final failure):
        emit(state.copyWith(isVoiding: false, errorMessage: failure.message));
    }
    return result;
  }

  @override
  Future<void> close() async {
    await _detailsSub?.cancel();
    return super.close();
  }
}
