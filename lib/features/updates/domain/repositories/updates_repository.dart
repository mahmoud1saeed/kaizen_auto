import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';
import 'package:kaizen_auto/features/updates/domain/entities/update_failure.dart';

/// Progress callback emitted while streaming an APK download.
/// [progress] is between `0.0` and `1.0`, or `-1.0` when total size is unknown.
typedef DownloadProgressCallback = void Function(
  double progress,
  int receivedBytes,
  int totalBytes,
);

/// Abstract contract for checking, downloading, and installing app updates.
abstract class UpdatesRepository {
  Future<String> getCurrentVersion();

  Future<List<String>> getSupportedAbis();

  /// Returns `UpdateSuccess(null)` when the repository has no published release.
  Future<UpdateResult<AppRelease?>> fetchLatestRelease();

  Future<UpdateResult<String>> downloadApk({
    required ReleaseAsset asset,
    required DownloadProgressCallback onProgress,
    bool Function()? isCancelled,
  });

  Future<UpdateResult<void>> installApk(String filePath);
}
