import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/entities/inventory_failure.dart';
import '../../../domain/entities/product_entity.dart';
import '../../../domain/usecases/add_category_usecase.dart';
import '../../../domain/usecases/delete_category_usecase.dart';
import '../../../domain/usecases/rename_category_usecase.dart';
import '../../../domain/usecases/watch_active_products_usecase.dart';
import '../../../domain/usecases/watch_categories_usecase.dart';
import 'categories_state.dart';

/// Manages reactive category listing and CRUD operations.
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit({
    required this._watchCategoriesUseCase,
    required this._watchActiveProductsUseCase,
    required this._addCategoryUseCase,
    required this._renameCategoryUseCase,
    required this._deleteCategoryUseCase,
  }) : super(const CategoriesState());

  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final WatchActiveProductsUseCase _watchActiveProductsUseCase;
  final AddCategoryUseCase _addCategoryUseCase;
  final RenameCategoryUseCase _renameCategoryUseCase;
  final DeleteCategoryUseCase _deleteCategoryUseCase;

  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  StreamSubscription<List<ProductEntity>>? _productsSub;

  /// Begins watching categories and active product counts.
  void startWatching() {
    if (_categoriesSub != null || _productsSub != null) return;
    emit(state.copyWith(status: CategoriesStatus.loading, clearError: true));

    _categoriesSub = _watchCategoriesUseCase().listen(
      (categories) {
        emit(
          state.copyWith(
            status: CategoriesStatus.ready,
            categories: categories,
            clearError: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: CategoriesStatus.error,
            errorMessage: 'تعذر تحميل التصنيفات',
          ),
        );
      },
    );

    _productsSub = _watchActiveProductsUseCase().listen((products) {
      final counts = <int, int>{};
      for (final product in products) {
        counts[product.categoryId] = (counts[product.categoryId] ?? 0) + 1;
      }
      emit(state.copyWith(activeProductCounts: counts));
    });
  }

  /// Retries watching streams after a load error.
  Future<void> retry() async {
    await _categoriesSub?.cancel();
    await _productsSub?.cancel();
    _categoriesSub = null;
    _productsSub = null;
    startWatching();
  }

  Future<InventoryResult<int>> addCategory(String name) =>
      _addCategoryUseCase(name);

  Future<InventoryResult<void>> renameCategory({
    required int id,
    required String name,
  }) => _renameCategoryUseCase(id: id, name: name);

  Future<InventoryResult<void>> deleteCategory(int id) =>
      _deleteCategoryUseCase(id);

  @override
  Future<void> close() async {
    await _categoriesSub?.cancel();
    await _productsSub?.cancel();
    return super.close();
  }
}
