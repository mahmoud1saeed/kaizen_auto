import 'package:get_it/get_it.dart';
import 'package:kaizen_auto/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:kaizen_auto/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:kaizen_auto/features/settings/domain/repositories/settings_repository.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/get_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/domain/usecases/save_shop_settings_usecase.dart';
import 'package:kaizen_auto/features/settings/presentation/controllers/settings_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Registers settings feature dependencies in [sl].
void registerSettingsFeature(GetIt sl) {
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
