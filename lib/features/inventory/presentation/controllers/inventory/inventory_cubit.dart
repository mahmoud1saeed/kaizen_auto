import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/inventory_failure.dart';
import '../../../domain/entities/product_delete_outcome.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/repositories/inventory_repository.dart';
import '../../../domain/usecases/add_product_usecase.dart';
import '../../../domain/usecases/adjust_stock_usecase.dart';
import '../../../domain/usecases/delete_product_usecase.dart';
import '../../../domain/usecases/update_product_usecase.dart';
import '../../../domain/usecases/watch_active_products_usecase.dart';
import '../../../domain/usecases/watch_categories_usecase.dart';
import 'inventory_state.dart';

/// Manages reactive inventory state, filtering, product CRUD, and atomic stock
/// adjustments.
class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit({
    required this._watchCategoriesUseCase,
    required this._watchActiveProductsUseCase,
    required this._addProductUseCase,
    required this._updateProductUseCase,
    required this._deleteProductUseCase,
    required this._adjustStockUseCase,
  }) : super(const InventoryState());

  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final WatchActiveProductsUseCase _watchActiveProductsUseCase;
  final AddProductUseCase _addProductUseCase;
  final UpdateProductUseCase _updateProductUseCase;
  final DeleteProductUseCase _deleteProductUseCase;
  final AdjustStockUseCase _adjustStockUseCase;

  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  StreamSubscription<List<ProductEntity>>? _productsSub;
  bool _hasCategories = false;
  bool _hasProducts = false;

  /// Begins watching categories and active products from local storage.
  void startWatching() {
    if (_categoriesSub != null || _productsSub != null) return;
    emit(state.copyWith(status: InventoryStatus.loading, clearError: true));

    _categoriesSub = _watchCategoriesUseCase().listen(
      (categories) {
        _hasCategories = true;
        final stillExists =
            state.selectedCategoryId == null ||
            categories.any((c) => c.id == state.selectedCategoryId);
        emit(
          state.copyWith(
            status: _hasProducts ? InventoryStatus.ready : state.status,
            categories: categories,
            clearSelectedCategory: !stillExists,
            clearError: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: InventoryStatus.error,
            errorMessage: 'تعذر تحميل التصنيفات',
          ),
        );
      },
    );

    _productsSub = _watchActiveProductsUseCase().listen(
      (products) {
        _hasProducts = true;
        emit(
          state.copyWith(
            status: _hasCategories ? InventoryStatus.ready : state.status,
            allProducts: products,
            clearError: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: InventoryStatus.error,
            errorMessage: 'تعذر تحميل الأصناف',
          ),
        );
      },
    );
  }

  /// Retries watching streams after a load error.
  Future<void> retry() async {
    await _categoriesSub?.cancel();
    await _productsSub?.cancel();
    _categoriesSub = null;
    _productsSub = null;
    _hasCategories = false;
    _hasProducts = false;
    startWatching();
  }

  /// Updates the live search query.
  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  /// Selects a category filter chip (`null` selects `الكل`).
  void selectCategory(int? categoryId) {
    emit(
      state.copyWith(
        selectedCategoryId: categoryId,
        clearSelectedCategory: categoryId == null,
      ),
    );
  }

  /// Toggles the `نواقص فقط` filter chip.
  void toggleLowStockOnly() {
    emit(state.copyWith(lowStockOnly: !state.lowStockOnly));
  }

  /// Resets search query, selected category, and low-stock filter.
  void clearFilters() {
    emit(
      state.copyWith(
        searchQuery: '',
        clearSelectedCategory: true,
        lowStockOnly: false,
      ),
    );
  }

  Future<InventoryResult<int>> addProduct(ProductInput input) =>
      _addProductUseCase(input);

  Future<InventoryResult<void>> updateProduct({
    required int id,
    required ProductInput input,
  }) => _updateProductUseCase(id: id, input: input);

  Future<InventoryResult<ProductDeleteOutcome>> deleteProduct(int id) =>
      _deleteProductUseCase(id);

  Future<InventoryResult<void>> adjustStock({
    required int productId,
    required double delta,
    String? note,
  }) => _adjustStockUseCase(productId: productId, delta: delta, note: note);

  @override
  Future<void> close() async {
    await _categoriesSub?.cancel();
    await _productsSub?.cancel();
    return super.close();
  }
}
