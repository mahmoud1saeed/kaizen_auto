import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kaizen_auto/features/updates/domain/entities/update_failure.dart';
import 'package:kaizen_auto/features/updates/domain/repositories/updates_repository.dart';
import 'package:kaizen_auto/features/updates/domain/utils/app_updater_utils.dart';
import 'package:kaizen_auto/features/updates/presentation/controllers/update_state.dart';

/// Manages optional GitHub Releases update checks, APK downloads, and installs.
class UpdateCubit extends Cubit<UpdateState> {
  UpdateCubit({required this._repository}) : super(const UpdateState());

  final UpdatesRepository _repository;

  /// Ensures automatic Dashboard startup checks run at most once per launch.
  static bool _silentCheckDone = false;

  bool _cancelRequested = false;

  Future<void> loadCurrentVersion() async {
    final version = await _repository.getCurrentVersion();
    if (isClosed) return;
    emit(state.copyWith(currentVersion: version));
  }

  /// Checks GitHub Releases for a newer version.
  /// When [silent] is `true`, offline/API failures fail quietly without UI noise.
  Future<void> checkForUpdates({bool silent = false}) async {
    if (silent && _silentCheckDone) return;
    if (silent) _silentCheckDone = true;

    if (!silent) {
      emit(state.copyWith(status: UpdateStatus.checking, clearError: true));
    }

    final currentVersion = state.currentVersion.isNotEmpty
        ? state.currentVersion
        : await _repository.getCurrentVersion();
    if (isClosed) return;

    final result = await _repository.fetchLatestRelease();
    if (isClosed) return;

    switch (result) {
      case UpdateError(:final failure):
        emit(
          state.copyWith(
            status: silent ? UpdateStatus.idle : UpdateStatus.error,
            currentVersion: currentVersion,
            errorMessage: silent ? null : failure.message,
            clearError: silent,
          ),
        );
      case UpdateSuccess(data: final release):
        if (release == null ||
            !isNewerVersion(release.tagName, currentVersion)) {
          emit(
            state.copyWith(
              status: silent ? UpdateStatus.idle : UpdateStatus.upToDate,
              currentVersion: currentVersion,
              clearError: true,
              clearRelease: true,
            ),
          );
          return;
        }
        final abis = await _repository.getSupportedAbis();
        if (isClosed) return;
        final asset = selectApkAsset(release.assets, abis);
        if (asset == null) {
          emit(
            state.copyWith(
              status: silent ? UpdateStatus.idle : UpdateStatus.error,
              currentVersion: currentVersion,
              release: silent ? null : release,
              errorMessage: silent
                  ? null
                  : UpdateFailure.noCompatibleAsset.message,
              clearError: silent,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: UpdateStatus.available,
            currentVersion: currentVersion,
            release: release,
            selectedAsset: asset,
            clearError: true,
            clearDownload: true,
          ),
        );
    }
  }

  /// Streams the selected APK into the temp directory and launches the installer.
  Future<void> startDownload() async {
    final asset = state.selectedAsset;
    if (asset == null || state.status == UpdateStatus.downloading) return;
    _cancelRequested = false;
    emit(
      state.copyWith(
        status: UpdateStatus.downloading,
        progress: 0,
        receivedBytes: 0,
        totalBytes: asset.sizeBytes,
        clearError: true,
      ),
    );

    final result = await _repository.downloadApk(
      asset: asset,
      isCancelled: () => _cancelRequested || isClosed,
      onProgress: (progress, received, total) {
        if (isClosed) return;
        final shouldEmit =
            (received == total && total > 0) ||
            progress < 0 ||
            (progress - state.progress).abs() >= 0.01;
        if (!shouldEmit) return;
        emit(
          state.copyWith(
            status: UpdateStatus.downloading,
            progress: progress,
            receivedBytes: received,
            totalBytes: total,
          ),
        );
      },
    );
    if (isClosed) return;

    switch (result) {
      case UpdateError(:final failure):
        final cancelled = failure.type == UpdateFailureType.downloadCancelled;
        emit(
          state.copyWith(
            status: cancelled ? UpdateStatus.available : UpdateStatus.error,
            errorMessage: cancelled ? null : failure.message,
            clearDownload: cancelled,
            clearError: cancelled,
          ),
        );
      case UpdateSuccess(data: final filePath):
        emit(
          state.copyWith(
            status: UpdateStatus.readyToInstall,
            downloadedFilePath: filePath,
            progress: 1.0,
            clearError: true,
          ),
        );
        await installDownloadedApk();
    }
  }

  Future<void> installDownloadedApk() async {
    final filePath = state.downloadedFilePath;
    if (filePath == null) return;
    final result = await _repository.installApk(filePath);
    if (isClosed || result is! UpdateError<void>) return;
    emit(
      state.copyWith(
        status: UpdateStatus.error,
        errorMessage: result.failure.message,
      ),
    );
  }

  void cancelDownload() => _cancelRequested = true;

  void resetStatus() =>
      emit(state.copyWith(status: UpdateStatus.idle, clearError: true));
}
