import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/invoice_entity.dart';
import '../../../domain/entities/invoice_enums.dart';
import '../../../domain/entities/invoice_failure.dart';
import '../../../domain/usecases/create_invoice_usecase.dart';
import '../../../domain/usecases/create_party_usecase.dart';
import '../../../domain/usecases/watch_invoice_products_usecase.dart';
import '../../../domain/usecases/watch_parties_usecase.dart';
import 'create_invoice_state.dart';

/// Drives the Create Invoice form (`فاتورة جديدة`) matching `kaizen_auto_4`.
class CreateInvoiceCubit extends Cubit<CreateInvoiceState> {
  CreateInvoiceCubit({
    required this._watchPartiesUseCase,
    required this._watchProductsUseCase,
    required this._createPartyUseCase,
    required this._createInvoiceUseCase,
  }) : super(const CreateInvoiceState());

  final WatchPartiesUseCase _watchPartiesUseCase;
  final WatchInvoiceProductsUseCase _watchProductsUseCase;
  final CreatePartyUseCase _createPartyUseCase;
  final CreateInvoiceUseCase _createInvoiceUseCase;

  StreamSubscription<List<InvoicePartyOption>>? _customersSub;
  StreamSubscription<List<InvoicePartyOption>>? _suppliersSub;
  StreamSubscription<List<InvoiceProductOption>>? _productsSub;

  bool _hasCustomers = false;
  bool _hasSuppliers = false;
  bool _hasProducts = false;

  void startWatching({InvoiceDirection initialType = InvoiceDirection.sale}) {
    emit(
      state.copyWith(
        loadStatus: CreateInvoiceLoadStatus.loading,
        type: initialType,
        clearErrorMessage: true,
      ),
    );

    _customersSub?.cancel();
    _suppliersSub?.cancel();
    _productsSub?.cancel();

    _customersSub = _watchPartiesUseCase(InvoicePartyType.customer).listen((
      customers,
    ) {
      _hasCustomers = true;
      emit(
        state.copyWith(customers: customers, loadStatus: _resolvedLoadStatus()),
      );
    }, onError: (_) => _emitLoadError());

    _suppliersSub = _watchPartiesUseCase(InvoicePartyType.supplier).listen((
      suppliers,
    ) {
      _hasSuppliers = true;
      emit(
        state.copyWith(suppliers: suppliers, loadStatus: _resolvedLoadStatus()),
      );
    }, onError: (_) => _emitLoadError());

    _productsSub = _watchProductsUseCase().listen((products) {
      _hasProducts = true;
      final byId = {for (final p in products) p.id: p};
      final syncedItems = state.items
          .map((item) {
            final latest = byId[item.productId];
            if (latest == null) return item;
            return item.copyWith(
              productName: latest.name,
              availableStock: latest.quantity,
              defaultSellPrice: latest.sellPrice,
              defaultPurchasePrice: latest.purchasePrice,
            );
          })
          .toList(growable: false);

      emit(
        state.copyWith(
          products: products,
          items: syncedItems,
          loadStatus: _resolvedLoadStatus(),
        ),
      );
    }, onError: (_) => _emitLoadError());
  }

  CreateInvoiceLoadStatus _resolvedLoadStatus() =>
      (_hasCustomers && _hasSuppliers && _hasProducts)
      ? CreateInvoiceLoadStatus.ready
      : CreateInvoiceLoadStatus.loading;

  void _emitLoadError() {
    emit(
      state.copyWith(
        loadStatus: CreateInvoiceLoadStatus.error,
        errorMessage: 'تعذر تحميل البيانات اللازمة لإنشاء الفاتورة',
      ),
    );
  }

  void setType(InvoiceDirection nextType) {
    if (state.type == nextType) return;

    final updatedItems = state.items
        .map((item) {
          final nextDefault = nextType == InvoiceDirection.sale
              ? item.defaultSellPrice
              : item.defaultPurchasePrice;
          return item.copyWith(unitPrice: nextDefault ?? item.unitPrice);
        })
        .toList(growable: false);

    emit(
      state.copyWith(
        type: nextType,
        clearSelectedParty: true,
        items: updatedItems,
        priceSyncRevision: state.priceSyncRevision + 1,
        clearErrorMessage: true,
      ),
    );
  }

  void selectParty(int? partyId) => emit(
    state.copyWith(
      selectedPartyId: partyId,
      clearSelectedParty: partyId == null,
      clearErrorMessage: true,
    ),
  );

  void addProduct(InvoiceProductOption product) {
    final existingIdx = state.items.indexWhere(
      (i) => i.productId == product.id,
    );
    if (existingIdx != -1) {
      final updated = [...state.items];
      final existing = updated[existingIdx];
      updated[existingIdx] = existing.copyWith(quantity: existing.quantity + 1);
      emit(state.copyWith(items: updated, clearErrorMessage: true));
      return;
    }

    final defaultPrice = product.defaultUnitPriceFor(state.type) ?? 0;
    final nextItem = DraftInvoiceItem(
      productId: product.id,
      productName: product.name,
      availableStock: product.quantity,
      quantity: 1,
      unitPrice: defaultPrice,
      defaultSellPrice: product.sellPrice,
      defaultPurchasePrice: product.purchasePrice,
    );
    emit(
      state.copyWith(
        items: [...state.items, nextItem],
        clearErrorMessage: true,
      ),
    );
  }

  void stepItemQuantity(int productId, double delta) {
    final updated = state.items
        .map((item) {
          if (item.productId != productId) return item;
          final nextQty = (item.quantity + delta).clamp(1.0, 999999.0);
          return item.copyWith(quantity: nextQty);
        })
        .toList(growable: false);
    emit(state.copyWith(items: updated, clearErrorMessage: true));
  }

  void updateItemUnitPrice(int productId, double price) {
    final sanitized = price < 0 ? 0.0 : price;
    final updated = state.items
        .map(
          (item) => item.productId == productId
              ? item.copyWith(unitPrice: sanitized)
              : item,
        )
        .toList(growable: false);
    emit(state.copyWith(items: updated, clearErrorMessage: true));
  }

  void removeItem(int productId) {
    final updated = state.items
        .where((i) => i.productId != productId)
        .toList(growable: false);
    emit(state.copyWith(items: updated, clearErrorMessage: true));
  }

  void setDiscount(double discount) {
    emit(
      state.copyWith(
        discount: discount < 0 ? 0 : discount,
        clearErrorMessage: true,
      ),
    );
  }

  void setPaymentStatus(InvoicePaymentStatus status) {
    emit(state.copyWith(paymentStatus: status, clearErrorMessage: true));
  }

  void setPaidAmount(double amount) {
    emit(
      state.copyWith(
        paidAmount: amount < 0 ? 0 : amount,
        clearErrorMessage: true,
      ),
    );
  }

  Future<InvoiceResult<InvoicePartyOption>> createQuickParty({
    required String name,
    String? phone,
    String? notes,
  }) async {
    final result = await _createPartyUseCase(
      CreatePartyInput(
        name: name,
        type: state.type.partyType,
        phone: phone,
        notes: notes,
      ),
    );
    if (result case InvoiceSuccess(:final value)) {
      emit(state.copyWith(selectedPartyId: value.id, clearErrorMessage: true));
    }
    return result;
  }

  Future<InvoiceResult<InvoiceEntity>> saveInvoice() async {
    if (state.isSubmitting) {
      return const InvoiceError(InvoiceFailure('جاري حفظ الفاتورة...'));
    }

    emit(state.copyWith(isSubmitting: true, clearErrorMessage: true));

    final result = await _createInvoiceUseCase(
      CreateInvoiceInput(
        type: state.type,
        partyId: state.selectedPartyId,
        items: state.items
            .map(
              (item) => CreateInvoiceLineInput(
                productId: item.productId,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
              ),
            )
            .toList(growable: false),
        discount: state.discount,
        paymentStatus: state.paymentStatus,
        paidAmount: state.paidAmount,
      ),
    );

    switch (result) {
      case InvoiceSuccess():
        emit(state.copyWith(isSubmitting: false, clearErrorMessage: true));
      case InvoiceError(:final failure):
        emit(
          state.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
    }
    return result;
  }

  @override
  Future<void> close() async {
    await _customersSub?.cancel();
    await _suppliersSub?.cancel();
    await _productsSub?.cancel();
    return super.close();
  }
}
