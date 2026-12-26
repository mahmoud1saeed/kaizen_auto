import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/core/di/auth_di.dart';
import 'package:kaizen_auto/core/di/dashboard_di.dart';
import 'package:kaizen_auto/core/di/inventory_di.dart';
import 'package:kaizen_auto/core/di/invoices_di.dart';
import 'package:kaizen_auto/core/di/parties_di.dart';
import 'package:kaizen_auto/core/di/settings_di.dart';
import 'package:kaizen_auto/core/di/updates_di.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// Registers core singletons (Drift database and DAOs) and feature dependencies
/// before `runApp()`.
Future<void> setupDependencies() async {
  if (sl.isRegistered<AppDatabase>()) return;

  final sharedPreferences = await SharedPreferences.getInstance();

  sl
    ..registerLazySingleton<SharedPreferences>(() => sharedPreferences)
    ..registerLazySingleton<AppDatabase>(
      AppDatabase.new,
      dispose: (db) => db.close(),
    )
    ..registerLazySingleton<CategoriesDao>(
      () => sl<AppDatabase>().categoriesDao,
    )
    ..registerLazySingleton<ProductsDao>(() => sl<AppDatabase>().productsDao)
    ..registerLazySingleton<PartiesDao>(() => sl<AppDatabase>().partiesDao)
    ..registerLazySingleton<InvoicesDao>(() => sl<AppDatabase>().invoicesDao)
    ..registerLazySingleton<PaymentsDao>(() => sl<AppDatabase>().paymentsDao)
    ..registerLazySingleton<StockMovementsDao>(
      () => sl<AppDatabase>().stockMovementsDao,
    );

  registerInventoryFeature(sl);
  registerInvoicesFeature(sl);
  registerPartiesFeature(sl);
  registerSettingsFeature(sl);
  registerDashboardFeature(sl);
  registerUpdatesFeature(sl);
  registerAuthFeature(sl);
  await sl<AuthCubit>().initialize();
}
