import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/features/auth/data/datasources/pin_local_datasource.dart';
import 'package:kaizen_auto/features/auth/data/datasources/secure_storage_client.dart';
import 'package:kaizen_auto/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kaizen_auto/features/auth/domain/repositories/auth_repository.dart';
import 'package:kaizen_auto/features/auth/presentation/controllers/auth_cubit.dart';

/// Registers the local 4-digit PIN app lock dependencies in [sl].
void registerAuthFeature(GetIt sl) {
  sl
    ..registerLazySingleton<SecureStorageClient>(
      () => const FlutterSecureStorageClient(FlutterSecureStorage()),
    )
    ..registerLazySingleton<PinLocalDataSource>(
      () => PinLocalDataSource(storage: sl<SecureStorageClient>()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(localDataSource: sl<PinLocalDataSource>()),
    )
    ..registerLazySingleton<AuthCubit>(
      () => AuthCubit(repository: sl<AuthRepository>()),
      dispose: (cubit) => cubit.close(),
    );
}
