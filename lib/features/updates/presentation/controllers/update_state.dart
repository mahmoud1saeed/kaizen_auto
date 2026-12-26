import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';

enum UpdateStatus {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  readyToInstall,
  error,
}

/// Immutable state for [UpdateCubit].
class UpdateState {
  const UpdateState({
    this.status = UpdateStatus.idle,
    this.currentVersion = '',
    this.release,
    this.selectedAsset,
    this.downloadedFilePath,
    this.progress = 0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.errorMessage,
  });

  final UpdateStatus status;
  final String currentVersion;
  final AppRelease? release;
  final ReleaseAsset? selectedAsset;
  final String? downloadedFilePath;
  final double progress;
  final int receivedBytes;
  final int totalBytes;
  final String? errorMessage;

  UpdateState copyWith({
    UpdateStatus? status,
    String? currentVersion,
    AppRelease? release,
    ReleaseAsset? selectedAsset,
    String? downloadedFilePath,
    double? progress,
    int? receivedBytes,
    int? totalBytes,
    String? errorMessage,
    bool clearError = false,
    bool clearDownload = false,
    bool clearRelease = false,
  }) => UpdateState(
    status: status ?? this.status,
    currentVersion: currentVersion ?? this.currentVersion,
    release: clearRelease ? null : (release ?? this.release),
    selectedAsset: clearRelease ? null : (selectedAsset ?? this.selectedAsset),
    downloadedFilePath: clearDownload
        ? null
        : (downloadedFilePath ?? this.downloadedFilePath),
    progress: clearDownload ? 0 : (progress ?? this.progress),
    receivedBytes: clearDownload ? 0 : (receivedBytes ?? this.receivedBytes),
    totalBytes: clearDownload ? 0 : (totalBytes ?? this.totalBytes),
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}
