import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/di/auth_di.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';
import 'package:kaizen_auto/features/dashboard/data/datasources/dashboard_local_datasource.dart';
import 'package:kaizen_auto/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:kaizen_auto/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:kaizen_auto/features/dashboard/domain/usecases/watch_dashboard_summary_usecase.dart';
import 'package:kaizen_auto/features/dashboard/presentation/controllers/dashboard_cubit.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_service.dart';
import 'package:kaizen_auto/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kaizen_auto/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/get_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/save_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/inventory/data/datasources/inventory_local_datasource.dart';
import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/domain/usecases/add_category_usecase.dart';
import '../../features/inventory/domain/usecases/add_product_usecase.dart';
import '../../features/inventory/domain/usecases/adjust_stock_usecase.dart';
import '../../features/inventory/domain/usecases/delete_category_usecase.dart';
import '../../features/inventory/domain/usecases/delete_product_usecase.dart';
import '../../features/inventory/domain/usecases/rename_category_usecase.dart';
import '../../features/inventory/domain/usecases/update_product_usecase.dart';
import '../../features/inventory/domain/usecases/watch_active_products_usecase.dart';
import '../../features/inventory/domain/usecases/watch_categories_usecase.dart';
import '../../features/inventory/presentation/controllers/categories/categories_cubit.dart';
import '../../features/inventory/presentation/controllers/inventory/inventory_cubit.dart';
import '../../features/invoices/data/datasources/invoices_local_datasource.dart';
import '../../features/invoices/data/repositories/invoices_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoices_repository.dart';
import '../../features/invoices/domain/usecases/create_invoice_usecase.dart';
import '../../features/invoices/domain/usecases/create_party_usecase.dart';
import '../../features/invoices/domain/usecases/void_invoice_usecase.dart';
import '../../features/invoices/domain/usecases/watch_invoice_details_usecase.dart';
import '../../features/invoices/domain/usecases/watch_invoice_products_usecase.dart';
import '../../features/invoices/domain/usecases/watch_invoices_usecase.dart';
import '../../features/invoices/domain/usecases/watch_parties_usecase.dart';
import '../../features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import '../../features/invoices/presentation/controllers/invoice_details/invoice_details_cubit.dart';
import '../../features/invoices/presentation/controllers/invoices_list/invoices_list_cubit.dart';
import '../../features/parties/data/datasources/parties_local_datasource.dart';
import '../../features/parties/data/repositories/parties_repository_impl.dart';
import '../../features/parties/domain/repositories/parties_repository.dart';
import '../../features/parties/domain/usecases/add_party_usecase.dart';
import '../../features/parties/domain/usecases/get_open_invoices_for_party_usecase.dart';
import '../../features/parties/domain/usecases/record_payment_usecase.dart';
import '../../features/parties/domain/usecases/update_party_usecase.dart';
import '../../features/parties/domain/usecases/watch_parties_ledger_usecase.dart';
import '../../features/parties/domain/usecases/watch_party_details_usecase.dart';
import '../../features/parties/presentation/controllers/parties_list/parties_list_cubit.dart';
import '../../features/parties/presentation/controllers/party_details/party_details_cubit.dart';
import '../database/app_database.dart';
import '../widgets/date_range_filter_bar.dart';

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

  _registerInventoryFeature();
  _registerInvoicesFeature();
  _registerPartiesFeature();
  _registerSettingsFeature();
  _registerDashboardFeature();
  registerAuthFeature(sl);
  await sl<AuthCubit>().initialize();
}

void _registerSettingsFeature() {
  sl
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSource(prefs: sl<SharedPreferences>()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(
        localDataSource: sl<SettingsLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<GetShopSettingsUseCase>(
      () => GetShopSettingsUseCase(repository: sl<SettingsRepository>()),
    )
    ..registerLazySingleton<SaveShopSettingsUseCase>(
      () => SaveShopSettingsUseCase(repository: sl<SettingsRepository>()),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(
        getShopSettingsUseCase: sl<GetShopSettingsUseCase>(),
        saveShopSettingsUseCase: sl<SaveShopSettingsUseCase>(),
      ),
    );
}

void _registerDashboardFeature() {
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

void _registerInventoryFeature() {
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

void _registerInvoicesFeature() {
  sl
    ..registerLazySingleton<InvoicesLocalDataSource>(
      () => InvoicesLocalDataSource(
        database: sl<AppDatabase>(),
        invoicesDao: sl<InvoicesDao>(),
        productsDao: sl<ProductsDao>(),
        stockMovementsDao: sl<StockMovementsDao>(),
        partiesDao: sl<PartiesDao>(),
        paymentsDao: sl<PaymentsDao>(),
      ),
    )
    ..registerLazySingleton<InvoicesRepository>(
      () => InvoicesRepositoryImpl(
        localDataSource: sl<InvoicesLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<WatchInvoicesUseCase>(
      () => WatchInvoicesUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<WatchInvoiceDetailsUseCase>(
      () => WatchInvoiceDetailsUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<WatchPartiesUseCase>(
      () => WatchPartiesUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<WatchInvoiceProductsUseCase>(
      () => WatchInvoiceProductsUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<CreatePartyUseCase>(
      () => CreatePartyUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<CreateInvoiceUseCase>(
      () => CreateInvoiceUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerLazySingleton<InvoicePdfService>(InvoicePdfService.new)
    ..registerLazySingleton<VoidInvoiceUseCase>(
      () => VoidInvoiceUseCase(repository: sl<InvoicesRepository>()),
    )
    ..registerFactory<InvoicesListCubit>(
      () => InvoicesListCubit(watchInvoicesUseCase: sl<WatchInvoicesUseCase>()),
    )
    ..registerFactory<CreateInvoiceCubit>(
      () => CreateInvoiceCubit(
        watchPartiesUseCase: sl<WatchPartiesUseCase>(),
        watchProductsUseCase: sl<WatchInvoiceProductsUseCase>(),
        createPartyUseCase: sl<CreatePartyUseCase>(),
        createInvoiceUseCase: sl<CreateInvoiceUseCase>(),
      ),
    )
    ..registerFactoryParam<InvoiceDetailsCubit, int, void>(
      (invoiceId, _) => InvoiceDetailsCubit(
        invoiceId: invoiceId,
        watchInvoiceDetailsUseCase: sl<WatchInvoiceDetailsUseCase>(),
        voidInvoiceUseCase: sl<VoidInvoiceUseCase>(),
      ),
    );
}

void _registerPartiesFeature() {
  sl
    ..registerLazySingleton<PartiesLocalDataSource>(
      () => PartiesLocalDataSource(
        database: sl<AppDatabase>(),
        partiesDao: sl<PartiesDao>(),
        invoicesDao: sl<InvoicesDao>(),
        paymentsDao: sl<PaymentsDao>(),
      ),
    )
    ..registerLazySingleton<PartiesRepository>(
      () => PartiesRepositoryImpl(
        localDataSource: sl<PartiesLocalDataSource>(),
      ),
    )
    ..registerLazySingleton<WatchPartiesLedgerUseCase>(
      () => WatchPartiesLedgerUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<WatchPartyDetailsUseCase>(
      () => WatchPartyDetailsUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<GetOpenInvoicesForPartyUseCase>(
      () =>
          GetOpenInvoicesForPartyUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<AddPartyUseCase>(
      () => AddPartyUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<UpdatePartyUseCase>(
      () => UpdatePartyUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<RecordPaymentUseCase>(
      () => RecordPaymentUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerFactory<PartiesListCubit>(
      () => PartiesListCubit(
        watchPartiesLedgerUseCase: sl<WatchPartiesLedgerUseCase>(),
        getOpenInvoicesForPartyUseCase: sl<GetOpenInvoicesForPartyUseCase>(),
        addPartyUseCase: sl<AddPartyUseCase>(),
        updatePartyUseCase: sl<UpdatePartyUseCase>(),
        recordPaymentUseCase: sl<RecordPaymentUseCase>(),
      ),
    )
    ..registerFactoryParam<PartyDetailsCubit, int, DateRangeFilter?>(
      (partyId, initialDateFilter) => PartyDetailsCubit(
        partyId: partyId,
        watchPartyDetailsUseCase: sl<WatchPartyDetailsUseCase>(),
        updatePartyUseCase: sl<UpdatePartyUseCase>(),
        recordPaymentUseCase: sl<RecordPaymentUseCase>(),
        initialDateFilter: initialDateFilter ?? DateRangeFilter.all,
      ),
    );
}
