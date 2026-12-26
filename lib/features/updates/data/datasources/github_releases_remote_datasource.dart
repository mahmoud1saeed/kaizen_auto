import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';
import 'package:kaizen_auto/features/updates/domain/entities/update_failure.dart';
import 'package:kaizen_auto/features/updates/domain/repositories/updates_repository.dart';
import 'package:kaizen_auto/features/updates/domain/utils/app_updater_utils.dart';
import 'package:path_provider/path_provider.dart';

/// Remote datasource communicating with the GitHub Releases API and downloading
/// APK assets to the app temporary directory.
class GitHubReleasesRemoteDataSource {
  GitHubReleasesRemoteDataSource({required this._client});

  final http.Client _client;

  static const Duration _requestTimeout = Duration(seconds: 12);
  static const Map<String, String> _githubHeaders = <String, String>{
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
  };

  /// Fetches the latest GitHub release for Kaizen Auto.
  /// Returns `null` when the repository has no published releases (HTTP 404).
  Future<AppRelease?> fetchLatestRelease() async {
    final uri = Uri.parse(AppUpdaterConstants.latestReleaseUrl);
    final response = await _client
        .get(uri, headers: _githubHeaders)
        .timeout(_requestTimeout);

    if (response.statusCode == 404) return null;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpException(
        'GitHub Releases request failed with status ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected release JSON payload.');
    }
    return _mapRelease(decoded);
  }

  /// Streams [asset] into the temporary directory while reporting progress.
  Future<String> downloadApk({
    required ReleaseAsset asset,
    required DownloadProgressCallback onProgress,
    bool Function()? isCancelled,
  }) async {
    final uri = Uri.parse(asset.downloadUrl);
    final request = http.Request('GET', uri);
    final streamedResponse = await _client
        .send(request)
        .timeout(_requestTimeout);

    if (streamedResponse.statusCode < 200 ||
        streamedResponse.statusCode >= 300) {
      throw HttpException(
        'APK download failed with status ${streamedResponse.statusCode}.',
      );
    }

    final tempDir = await getTemporaryDirectory();
    final safeName = asset.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final fileName = safeName.toLowerCase().endsWith('.apk')
        ? safeName
        : '$safeName.apk';
    final file = File('${tempDir.path}${Platform.pathSeparator}$fileName');
    if (await file.exists()) {
      await file.delete();
    }

    final totalBytes = streamedResponse.contentLength ?? asset.sizeBytes;
    var receivedBytes = 0;
    final sink = file.openWrite();

    try {
      await for (final chunk in streamedResponse.stream) {
        if (isCancelled?.call() ?? false) {
          throw const _DownloadCancelledException();
        }
        sink.add(chunk);
        receivedBytes += chunk.length;
        final progress = totalBytes > 0
            ? (receivedBytes / totalBytes).clamp(0.0, 1.0)
            : -1.0;
        onProgress(progress, receivedBytes, totalBytes);
      }
      await sink.flush();
      await sink.close();
      return file.path;
    } catch (_) {
      await sink.close();
      if (await file.exists()) {
        await file.delete();
      }
      rethrow;
    }
  }

  AppRelease _mapRelease(Map<String, dynamic> json) {
    final tagName = (json['tag_name'] as String?)?.trim() ?? '';
    if (tagName.isEmpty) {
      throw const FormatException('Missing tag_name in release payload.');
    }

    final rawAssets = json['assets'];
    final assets = <ReleaseAsset>[];
    if (rawAssets is List) {
      for (final item in rawAssets) {
        if (item is! Map<String, dynamic>) continue;
        final name = (item['name'] as String?)?.trim() ?? '';
        final url = (item['browser_download_url'] as String?)?.trim() ?? '';
        final size = (item['size'] as num?)?.toInt() ?? 0;
        if (name.isEmpty || url.isEmpty) continue;
        assets.add(ReleaseAsset(name: name, downloadUrl: url, sizeBytes: size));
      }
    }

    return AppRelease(
      tagName: tagName,
      releaseNotes: (json['body'] as String?)?.trim() ?? '',
      htmlUrl: (json['html_url'] as String?)?.trim() ?? '',
      assets: assets,
    );
  }
}

/// Internal sentinel thrown when a streaming download is cancelled by the user.
class _DownloadCancelledException implements Exception {
  const _DownloadCancelledException();
}

/// Helper used by the repository to recognize cancellation without leaking types.
bool isDownloadCancelledError(Object error) =>
    error is _DownloadCancelledException;

/// Maps common network/HTTP exceptions to typed [UpdateFailure] values.
UpdateFailure mapReleaseException(Object error) {
  if (error is SocketException ||
      error is TimeoutException ||
      error is http.ClientException) {
    return UpdateFailure.network;
  }
  if (error is FormatException) return UpdateFailure.invalidResponse;
  if (error is HttpException) return UpdateFailure.server;
  return UpdateFailure.server;
}
