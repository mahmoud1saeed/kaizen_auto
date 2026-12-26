import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:kaizen_auto/features/invoices/data/datasources/invoices_local_datasource.dart';
import 'package:kaizen_auto/features/invoices/data/repositories/invoices_repository_impl.dart';
import 'package:kaizen_auto/features/invoices/data/services/invoice_pdf_service.dart';
import 'package:kaizen_auto/features/invoices/domain/repositories/invoices_repository.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_invoice_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/create_party_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/void_invoice_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoice_details_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoice_products_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_invoices_usecase.dart';
import 'package:kaizen_auto/features/invoices/domain/usecases/watch_parties_usecase.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/create_invoice/create_invoice_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoice_details/invoice_details_cubit.dart';
import 'package:kaizen_auto/features/invoices/presentation/controllers/invoices_list/invoices_list_cubit.dart';

/// Registers invoices feature dependencies in [sl].
void registerInvoicesFeature(GetIt sl) {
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
        inventoryRepository: sl<InventoryRepository>(),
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
