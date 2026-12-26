/// Downloadable release asset metadata from GitHub Releases.
class ReleaseAsset {
  const ReleaseAsset({
    required this.name,
    required this.downloadUrl,
    required this.sizeBytes,
  });

  final String name;
  final String downloadUrl;
  final int sizeBytes;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReleaseAsset &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          downloadUrl == other.downloadUrl &&
          sizeBytes == other.sizeBytes;

  @override
  int get hashCode => Object.hash(name, downloadUrl, sizeBytes);
}

/// Pure domain representation of a published GitHub release.
class AppRelease {
  const AppRelease({
    required this.tagName,
    required this.releaseNotes,
    required this.htmlUrl,
    required this.assets,
  });

  final String tagName;
  final String releaseNotes;
  final String htmlUrl;
  final List<ReleaseAsset> assets;

  /// Display version without a leading `v` or `V` prefix.
  String get displayVersion {
    final trimmed = tagName.trim();
    if (trimmed.startsWith('v') || trimmed.startsWith('V')) {
      return trimmed.substring(1);
    }
    return trimmed;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppRelease &&
          runtimeType == other.runtimeType &&
          tagName == other.tagName &&
          releaseNotes == other.releaseNotes &&
          htmlUrl == other.htmlUrl &&
          _listEquals(assets, other.assets);

  @override
  int get hashCode =>
      Object.hash(tagName, releaseNotes, htmlUrl, Object.hashAll(assets));

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
