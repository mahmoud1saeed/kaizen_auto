import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';

/// Repository and API constants for Kaizen Auto GitHub Releases updates.
abstract final class AppUpdaterConstants {
  static const String repoSlug = 'mahmoud1saeed/kaizen_auto';
  static const String latestReleaseUrl =
      'https://api.github.com/repos/$repoSlug/releases/latest';
  static const List<String> supportedAbis = <String>[
    'arm64-v8a',
    'armeabi-v7a',
    'x86_64',
  ];
}

/// Parsed SemVer 2.0.0 version triple with optional pre-release identifiers.
class SemverVersion implements Comparable<SemverVersion> {
  const SemverVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.preRelease = const <String>[],
  });

  final int major;
  final int minor;
  final int patch;
  final List<String> preRelease;

  static final RegExp _semverPattern = RegExp(
    r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.-]+))?(?:\+[0-9A-Za-z.-]+)?$',
  );

  /// Parses strings such as `v1.0.1`, `1.2.0+4`, or `2.0.0-beta.1`.
  /// Returns `null` when [raw] is malformed.
  static SemverVersion? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final match = _semverPattern.firstMatch(trimmed);
    if (match == null) return null;

    final major = int.tryParse(match.group(1)!);
    final minor = int.tryParse(match.group(2)!);
    final patch = int.tryParse(match.group(3)!);
    if (major == null || minor == null || patch == null) return null;

    final preRaw = match.group(4);
    final preParts = preRaw == null || preRaw.isEmpty
        ? const <String>[]
        : preRaw.split('.');
    if (preParts.any((part) => part.isEmpty)) return null;

    return SemverVersion(
      major: major,
      minor: minor,
      patch: patch,
      preRelease: preParts,
    );
  }

  @override
  int compareTo(SemverVersion other) {
    final majorDiff = major.compareTo(other.major);
    if (majorDiff != 0) return majorDiff;

    final minorDiff = minor.compareTo(other.minor);
    if (minorDiff != 0) return minorDiff;

    final patchDiff = patch.compareTo(other.patch);
    if (patchDiff != 0) return patchDiff;

    if (preRelease.isEmpty && other.preRelease.isEmpty) return 0;
    if (preRelease.isEmpty) return 1;
    if (other.preRelease.isEmpty) return -1;

    final len = preRelease.length < other.preRelease.length
        ? preRelease.length
        : other.preRelease.length;
    for (var i = 0; i < len; i++) {
      final a = preRelease[i];
      final b = other.preRelease[i];
      if (a == b) continue;

      final aNum = int.tryParse(a);
      final bNum = int.tryParse(b);
      if (aNum != null && bNum != null) return aNum.compareTo(bNum);
      if (aNum != null) return -1;
      if (bNum != null) return 1;
      return a.compareTo(b);
    }
    return preRelease.length.compareTo(other.preRelease.length);
  }
}

/// Compares two version strings. Returns `null` if either is malformed.
int? compareVersions(String candidate, String current) {
  final parsedCandidate = SemverVersion.tryParse(candidate);
  final parsedCurrent = SemverVersion.tryParse(current);
  if (parsedCandidate == null || parsedCurrent == null) return null;
  return parsedCandidate.compareTo(parsedCurrent);
}

/// Returns `true` only when both versions are valid and [candidateTag] >
/// [currentVersion].
bool isNewerVersion(String candidateTag, String currentVersion) {
  final comparison = compareVersions(candidateTag, currentVersion);
  return comparison != null && comparison > 0;
}

/// Selects the best APK asset for [deviceAbis] (`arm64-v8a`, `armeabi-v7a`,
/// `x86_64`), falling back to the first `.apk` asset or `null` if none exist.
ReleaseAsset? selectApkAsset(
  List<ReleaseAsset> assets,
  List<String> deviceAbis,
) {
  final apkAssets = assets
      .where((asset) => asset.name.trim().toLowerCase().endsWith('.apk'))
      .toList(growable: false);
  if (apkAssets.isEmpty) return null;

  for (final rawAbi in deviceAbis) {
    final abi = rawAbi.trim().toLowerCase();
    if (abi.isEmpty) continue;
    for (final asset in apkAssets) {
      if (asset.name.toLowerCase().contains(abi)) {
        return asset;
      }
    }
  }

  return apkAssets.first;
}
