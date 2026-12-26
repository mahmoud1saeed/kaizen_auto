import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/core/database/app_database.dart';
import 'package:kaizen_auto/core/widgets/date_range_filter_bar.dart';
import 'package:kaizen_auto/features/parties/data/datasources/parties_local_datasource.dart';
import 'package:kaizen_auto/features/parties/data/repositories/parties_repository_impl.dart';
import 'package:kaizen_auto/features/parties/domain/repositories/parties_repository.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/add_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/get_open_invoices_for_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/record_payment_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/update_party_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/watch_parties_ledger_usecase.dart';
import 'package:kaizen_auto/features/parties/domain/usecases/watch_party_details_usecase.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/parties_list/parties_list_cubit.dart';
import 'package:kaizen_auto/features/parties/presentation/controllers/party_details/party_details_cubit.dart';

/// Registers parties feature dependencies in [sl].
void registerPartiesFeature(GetIt sl) {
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
      () =>
          PartiesRepositoryImpl(localDataSource: sl<PartiesLocalDataSource>()),
    )
    ..registerLazySingleton<WatchPartiesLedgerUseCase>(
      () => WatchPartiesLedgerUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<WatchPartyDetailsUseCase>(
      () => WatchPartyDetailsUseCase(repository: sl<PartiesRepository>()),
    )
    ..registerLazySingleton<GetOpenInvoicesForPartyUseCase>(
      () => GetOpenInvoicesForPartyUseCase(repository: sl<PartiesRepository>()),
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
