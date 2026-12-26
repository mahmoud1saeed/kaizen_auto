import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:kaizen_auto/features/dashboard/domain/usecases/watch_dashboard_summary_usecase.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_state.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/category_entity.dart';
import 'package:kaizen_auto/features/inventory/domain/entities/inventory_failure.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/add_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_categories_usecase.dart';

/// Streams live dashboard KPIs, alerts, recent invoices, and handles quick-add product.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required this._watchDashboardSummaryUseCase,
    required this._watchCategoriesUseCase,
    required this._addProductUseCase,
  }) : super(const DashboardState());

  final WatchDashboardSummaryUseCase _watchDashboardSummaryUseCase;
  final WatchCategoriesUseCase _watchCategoriesUseCase;
  final AddProductUseCase _addProductUseCase;

  StreamSubscription<DashboardSummary>? _summarySub;
  StreamSubscription<List<CategoryEntity>>? _categoriesSub;
  List<CategoryEntity> _categories = const [];

  List<CategoryEntity> get categories => _categories;

  void startWatching() {
    emit(
      state.copyWith(status: DashboardStatus.loading, clearErrorMessage: true),
    );
    _summarySub?.cancel();
    _summarySub = _watchDashboardSummaryUseCase().listen(
      (summary) {
        emit(
          state.copyWith(
            status: DashboardStatus.loaded,
            summary: summary,
            clearErrorMessage: true,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: DashboardStatus.error,
            errorMessage: 'تعذر تحميل ملخص لوحة التحكم',
          ),
        );
      },
    );

    _categoriesSub?.cancel();
    _categoriesSub = _watchCategoriesUseCase().listen(
      (cats) => _categories = cats,
      onError: (_) {},
    );
  }

  Future<InventoryResult<void>> addQuickProduct(ProductInput input) async {
    final result = await _addProductUseCase(input);
    return switch (result) {
      InventorySuccess() => const InventorySuccess<void>(null),
      InventoryError(:final failure) => InventoryError<void>(failure),
    };
  }

  @override
  Future<void> close() async {
    await _summarySub?.cancel();
    await _categoriesSub?.cancel();
    return super.close();
  }
}
