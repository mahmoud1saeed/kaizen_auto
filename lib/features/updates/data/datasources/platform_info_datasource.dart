import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Platform datasource exposing installed app version, device ABIs, and APK
/// installer launching via `open_filex`.
class PlatformInfoDataSource {
  PlatformInfoDataSource({required this._deviceInfo});

  final DeviceInfoPlugin _deviceInfo;

  Future<String> getCurrentVersion() async {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  }

  Future<List<String>> getSupportedAbis() async {
    if (!Platform.isAndroid) return const <String>[];
    final androidInfo = await _deviceInfo.androidInfo;
    return androidInfo.supportedAbis;
  }

  /// Opens the downloaded APK with the Android package installer.
  /// Returns `true` when the installer intent launched successfully.
  Future<bool> openApkInstaller(String filePath) async {
    final result = await OpenFilex.open(
      filePath,
      type: 'application/vnd.android.package-archive',
    );
    return result.type == ResultType.done;
  }
}
