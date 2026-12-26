import 'package:device_info_plus/device_info_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:kaizen_auto/features/updates/data/datasources/github_releases_remote_datasource.dart';
import 'package:kaizen_auto/features/updates/data/datasources/platform_info_datasource.dart';
import 'package:kaizen_auto/features/updates/data/repositories/updates_repository_impl.dart';
import 'package:kaizen_auto/features/updates/domain/repositories/updates_repository.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_cubit.dart';

/// Registers optional GitHub Releases in-app updater dependencies.
void registerUpdatesFeature(GetIt sl) {
  sl
    ..registerLazySingleton<http.Client>(
      http.Client.new,
      dispose: (client) => client.close(),
    )
    ..registerLazySingleton<DeviceInfoPlugin>(DeviceInfoPlugin.new)
    ..registerLazySingleton<GitHubReleasesRemoteDataSource>(
      () => GitHubReleasesRemoteDataSource(client: sl<http.Client>()),
    )
    ..registerLazySingleton<PlatformInfoDataSource>(
      () => PlatformInfoDataSource(deviceInfo: sl<DeviceInfoPlugin>()),
    )
    ..registerLazySingleton<UpdatesRepository>(
      () => UpdatesRepositoryImpl(
        remoteDataSource: sl<GitHubReleasesRemoteDataSource>(),
        platformDataSource: sl<PlatformInfoDataSource>(),
      ),
    )
    ..registerFactory<UpdateCubit>(
      () => UpdateCubit(repository: sl<UpdatesRepository>()),
    );
}
