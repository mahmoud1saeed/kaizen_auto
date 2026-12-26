import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kaizen_auto/features/updates/data/datasources/github_releases_remote_datasource.dart';
import 'package:kaizen_auto/features/updates/data/datasources/platform_info_datasource.dart';
import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';
import 'package:kaizen_auto/features/updates/domain/entities/update_failure.dart';
import 'package:kaizen_auto/features/updates/domain/repositories/updates_repository.dart';

/// Repository implementation bridging GitHub Releases and platform services.
class UpdatesRepositoryImpl implements UpdatesRepository {
  UpdatesRepositoryImpl({
    required this._remoteDataSource,
    required this._platformDataSource,
  });

  final GitHubReleasesRemoteDataSource _remoteDataSource;
  final PlatformInfoDataSource _platformDataSource;

  @override
  Future<String> getCurrentVersion() async {
    try {
      return await _platformDataSource.getCurrentVersion();
    } catch (_) {
      return '0.0.0';
    }
  }

  @override
  Future<List<String>> getSupportedAbis() async {
    try {
      return await _platformDataSource.getSupportedAbis();
    } catch (_) {
      return const <String>[];
    }
  }

  @override
  Future<UpdateResult<AppRelease?>> fetchLatestRelease() async {
    try {
      final release = await _remoteDataSource.fetchLatestRelease();
      return UpdateSuccess<AppRelease?>(release);
    } catch (error) {
      return UpdateError<AppRelease?>(mapReleaseException(error));
    }
  }

  @override
  Future<UpdateResult<String>> downloadApk({
    required ReleaseAsset asset,
    required DownloadProgressCallback onProgress,
    bool Function()? isCancelled,
  }) async {
    try {
      final filePath = await _remoteDataSource.downloadApk(
        asset: asset,
        onProgress: onProgress,
        isCancelled: isCancelled,
      );
      return UpdateSuccess<String>(filePath);
    } catch (error) {
      if (isDownloadCancelledError(error)) {
        return const UpdateError<String>(UpdateFailure.downloadCancelled);
      }
      if (error is SocketException ||
          error is TimeoutException ||
          error is http.ClientException) {
        return const UpdateError<String>(UpdateFailure.network);
      }
      return const UpdateError<String>(UpdateFailure.downloadFailed);
    }
  }

  @override
  Future<UpdateResult<void>> installApk(String filePath) async {
    try {
      final launched = await _platformDataSource.openApkInstaller(filePath);
      if (!launched) {
        return const UpdateError<void>(UpdateFailure.installFailed);
      }
      return const UpdateSuccess<void>(null);
    } catch (_) {
      return const UpdateError<void>(UpdateFailure.installFailed);
    }
  }
}
