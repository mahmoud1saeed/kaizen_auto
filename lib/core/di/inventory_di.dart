import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/inventory/data/datasources/inventory_local_datasource.dart';
import 'package:kaizen_auto/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/add_category_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/add_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/adjust_stock_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/delete_category_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/delete_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/rename_category_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/update_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_active_products_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_categories_usecase.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/categories/categories_cubit.dart';
import 'package:kaizen_auto/features/inventory/presentation/controllers/inventory/inventory_cubit.dart';

/// Registers inventory feature dependencies in [sl].
void registerInventoryFeature(GetIt sl) {
  sl
    ..registerLazySingleton<InventoryLocalDataSource>(
      () => InventoryLocalDataSource(
        database: sl<AppDatabase>(),
        categoriesDao: sl<CategoriesDao>(),
        productsDao: sl<ProductsDao>(),
        stockMovementsDao: sl<StockMovementsDao>(),
      ),
    )
    ..registerLazySingleton<InventoryRepository>(
      () => InventoryRepositoryImpl(
        localDataSource: sl<InventoryLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<WatchCategoriesUseCase>(
      () => WatchCategoriesUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<WatchActiveProductsUseCase>(
      () => WatchActiveProductsUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<AddCategoryUseCase>(
      () => AddCategoryUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<RenameCategoryUseCase>(
      () => RenameCategoryUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<DeleteCategoryUseCase>(
      () => DeleteCategoryUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<AddProductUseCase>(
      () => AddProductUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<UpdateProductUseCase>(
      () => UpdateProductUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<DeleteProductUseCase>(
      () => DeleteProductUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerLazySingleton<AdjustStockUseCase>(
      () => AdjustStockUseCase(repository: sl<InventoryRepository>()),
    )
    ..registerFactory<InventoryCubit>(
      () => InventoryCubit(
        watchCategoriesUseCase: sl<WatchCategoriesUseCase>(),
        watchActiveProductsUseCase: sl<WatchActiveProductsUseCase>(),
        addProductUseCase: sl<AddProductUseCase>(),
        updateProductUseCase: sl<UpdateProductUseCase>(),
        deleteProductUseCase: sl<DeleteProductUseCase>(),
        adjustStockUseCase: sl<AdjustStockUseCase>(),
      ),
    )
    ..registerFactory<CategoriesCubit>(
      () => CategoriesCubit(
        watchCategoriesUseCase: sl<WatchCategoriesUseCase>(),
        watchActiveProductsUseCase: sl<WatchActiveProductsUseCase>(),
        addCategoryUseCase: sl<AddCategoryUseCase>(),
        renameCategoryUseCase: sl<RenameCategoryUseCase>(),
        deleteCategoryUseCase: sl<DeleteCategoryUseCase>(),
      ),
    );
}
