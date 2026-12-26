import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_entity.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_enums.dart';
import 'package:kaizen_auto/features/invoices/domain/entities/invoice_failure.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_invoice_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_party_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoice_products_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_parties_usecase.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_state.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/draft_invoice_item_ops.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/quick_product_helper.dart';

/// Drives the Create Invoice form (`فاتورة جديدة`) matching `kaizen_auto_4`.
class CreateInvoiceCubit extends Cubit<CreateInvoiceState> {
  CreateInvoiceCubit({
    required this._watchPartiesUseCase,
    required this._watchProductsUseCase,
    required this._createPartyUseCase,
    required this._createInvoiceUseCase,
    required this._inventoryRepository,
  }) : super(const CreateInvoiceState());

  final WatchPartiesUseCase _watchPartiesUseCase;
  final WatchInvoiceProductsUseCase _watchProductsUseCase;
  final CreatePartyUseCase _createPartyUseCase;
  final CreateInvoiceUseCase _createInvoiceUseCase;
  final InventoryRepository _inventoryRepository;

  StreamSubscription<List<InvoicePartyOption>>? _customersSub;
  StreamSubscription<List<InvoicePartyOption>>? _suppliersSub;
  StreamSubscription<List<InvoiceProductOption>>? _productsSub;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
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
    _categoriesSub?.cancel();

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
      emit(
        state.copyWith(
          products: products,
          items: DraftInvoiceItemOps.syncWithProducts(state.items, products),
          loadStatus: _resolvedLoadStatus(),
        ),
      );
    }, onError: (_) => _emitLoadError());

    _categoriesSub = _inventoryRepository.watchCategories().listen(
      (categories) => emit(state.copyWith(categories: categories)),
      onError: (_) {},
    );
  }

  CreateInvoiceLoadStatus _resolvedLoadStatus() =>
      (_hasCustomers && _hasSuppliers && _hasProducts)
      ? CreateInvoiceLoadStatus.ready
      : CreateInvoiceLoadStatus.loading;

  void _emitLoadError() => emit(
    state.copyWith(
      loadStatus: CreateInvoiceLoadStatus.error,
      errorMessage: 'تعذر تحميل البيانات اللازمة لإنشاء الفاتورة',
    ),
  );

  void setType(InvoiceDirection nextType) {
    if (state.type == nextType) return;
    emit(
      state.copyWith(
        type: nextType,
        clearSelectedParty: true,
        items: DraftInvoiceItemOps.applyDirectionPrices(state.items, nextType),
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

  void addProduct(InvoiceProductOption product) => emit(
    state.copyWith(
      items: DraftInvoiceItemOps.addOrIncrement(
        state.items,
        product,
        state.type,
      ),
      clearErrorMessage: true,
    ),
  );

  void stepItemQuantity(int productId, double delta) => emit(
    state.copyWith(
      items: DraftInvoiceItemOps.stepQuantity(state.items, productId, delta),
      clearErrorMessage: true,
    ),
  );

  void updateItemUnitPrice(int productId, double price) => emit(
    state.copyWith(
      items: DraftInvoiceItemOps.updateUnitPrice(state.items, productId, price),
      clearErrorMessage: true,
    ),
  );

  void removeItem(int productId) => emit(
    state.copyWith(
      items: state.items
          .where((i) => i.productId != productId)
          .toList(growable: false),
      clearErrorMessage: true,
    ),
  );

  void setDiscount(double d) =>
      emit(state.copyWith(discount: d < 0 ? 0 : d, clearErrorMessage: true));
  void setPaymentStatus(InvoicePaymentStatus s) =>
      emit(state.copyWith(paymentStatus: s, clearErrorMessage: true));
  void setPaidAmount(double a) =>
      emit(state.copyWith(paidAmount: a < 0 ? 0 : a, clearErrorMessage: true));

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

  /// Creates a product with `quantity = 0` to avoid double-counting on save.
  Future<InvoiceResult<InvoiceProductOption>> createQuickProduct({
    required int categoryId,
    required String name,
    double? purchasePrice,
    double? sellPrice,
    double? minStock,
  }) async {
    final result = await createQuickProductWithZeroStock(
      inventoryRepository: _inventoryRepository,
      categoryId: categoryId,
      name: name,
      purchasePrice: purchasePrice,
      sellPrice: sellPrice,
      minStock: minStock,
    );
    if (result case InvoiceSuccess(:final value)) addProduct(value);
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
              (i) => CreateInvoiceLineInput(
                productId: i.productId,
                quantity: i.quantity,
                unitPrice: i.unitPrice,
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
    await _categoriesSub?.cancel();
    return super.close();
  }
}
