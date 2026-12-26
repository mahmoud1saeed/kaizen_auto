import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:kaizen_auto/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:kaizen_auto/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:kaizen_auto/features/dashboard/domain/usecases/watch_dashboard_summary_usecase.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_cubit.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/add_product_usecase.dart';
import 'package:kaizen_auto/features/inventory/domain/usecases/watch_categories_usecase.dart';

/// Registers dashboard feature dependencies in [sl].
void registerDashboardFeature(GetIt sl) {
  sl
    ..registerLazySingleton<DashboardLocalDataSource>(
      () => DashboardLocalDataSource(database: sl<AppDatabase>()),
    )
    ..registerLazySingleton<DashboardRepository>(
      () => DashboardRepositoryImpl(
        localDataSource: sl<DashboardLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<WatchDashboardSummaryUseCase>(
      () => WatchDashboardSummaryUseCase(repository: sl<DashboardRepository>()),
    )
    ..registerFactory<DashboardCubit>(
      () => DashboardCubit(
        watchDashboardSummaryUseCase: sl<WatchDashboardSummaryUseCase>(),
        watchCategoriesUseCase: sl<WatchCategoriesUseCase>(),
        addProductUseCase: sl<AddProductUseCase>(),
      ),
    );
}
