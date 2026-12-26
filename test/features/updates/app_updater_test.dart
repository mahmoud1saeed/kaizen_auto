import 'package:flutter_test/flutter_test.dart';
import 'package:kaizen_auto/features/updates/domain/entities/app_release.dart';
import 'package:kaizen_auto/features/updates/domain/utils/app_updater_utils.dart';

void main() {
  group('AppUpdaterConstants', () {
    test('points to mahmoud1saeed/kaizen_auto latest release endpoint', () {
      expect(AppUpdaterConstants.repoSlug, 'mahmoud1saeed/kaizen_auto');
      expect(
        AppUpdaterConstants.latestReleaseUrl,
        'https://api.github.com/repos/mahmoud1saeed/kaizen_auto/releases/latest',
      );
    });
  });

  group('Semver comparison', () {
    test('detects newer patch, minor, and major versions with v prefix', () {
      expect(isNewerVersion('v1.0.1', '1.0.0'), isTrue);
      expect(isNewerVersion('v1.10.0', 'v1.2.0'), isTrue);
      expect(isNewerVersion('1.10.0', 'v1.2.0'), isTrue);
      expect(isNewerVersion('v2.0.0', '1.99.99'), isTrue);
      expect(compareVersions('v1.2.0', '1.10.0'), lessThan(0));
    });

    test('treats equal versions and build metadata as equal', () {
      expect(compareVersions('v1.0.0', '1.0.0'), 0);
      expect(compareVersions('V2.3.4', '2.3.4'), 0);
      expect(compareVersions('v1.2.0+5', '1.2.0+1'), 0);
      expect(isNewerVersion('v1.0.0', '1.0.0'), isFalse);
      expect(isNewerVersion('1.0.0', '1.0.1'), isFalse);
    });

    test('handles pre-release identifiers according to SemVer', () {
      expect(isNewerVersion('1.0.0', '1.0.0-beta.1'), isTrue);
      expect(isNewerVersion('1.0.0-beta.1', '1.0.0'), isFalse);
      expect(isNewerVersion('1.0.0-beta.10', '1.0.0-beta.2'), isTrue);
    });

    test('rejects malformed version tags safely', () {
      const invalidTags = <String>[
        '',
        '   ',
        'latest',
        'v1',
        'v1.2',
        '1.2.x',
        'v-1.0.0',
        'vv1.0.0',
        '1.0.0-beta..1',
      ];
      for (final tag in invalidTags) {
        expect(SemverVersion.tryParse(tag), isNull, reason: 'tag="$tag"');
        expect(compareVersions(tag, '1.0.0'), isNull, reason: 'tag="$tag"');
        expect(isNewerVersion(tag, '1.0.0'), isFalse, reason: 'tag="$tag"');
        expect(isNewerVersion('1.0.1', tag), isFalse, reason: 'tag="$tag"');
      }
    });
  });

  group('selectApkAsset', () {
    const arm64 = ReleaseAsset(
      name: 'kaizen-auto-v1.0.1-arm64-v8a.apk',
      downloadUrl: 'https://example.com/arm64.apk',
      sizeBytes: 100,
    );
    const arm32 = ReleaseAsset(
      name: 'kaizen-auto-v1.0.1-armeabi-v7a.apk',
      downloadUrl: 'https://example.com/arm32.apk',
      sizeBytes: 90,
    );
    const x86 = ReleaseAsset(
      name: 'kaizen-auto-v1.0.1-x86_64.apk',
      downloadUrl: 'https://example.com/x86_64.apk',
      sizeBytes: 110,
    );
    const checksum = ReleaseAsset(
      name: 'kaizen-auto-v1.0.1-arm64-v8a.apk.sha256',
      downloadUrl: 'https://example.com/arm64.sha256',
      sizeBytes: 1,
    );
    const universal = ReleaseAsset(
      name: 'kaizen-auto-v1.0.1.apk',
      downloadUrl: 'https://example.com/universal.apk',
      sizeBytes: 150,
    );

    test('matches exact ABI and respects device ABI priority', () {
      const assets = <ReleaseAsset>[checksum, arm32, arm64, x86];
      expect(selectApkAsset(assets, const ['arm64-v8a', 'armeabi-v7a']), arm64);
      expect(selectApkAsset(assets, const ['armeabi-v7a', 'arm64-v8a']), arm32);
      expect(selectApkAsset(assets, const ['x86_64']), x86);
    });

    test('falls back to first APK asset when no ABI matches', () {
      const assets = <ReleaseAsset>[checksum, universal, arm64];
      expect(selectApkAsset(assets, const ['mips']), universal);
      expect(selectApkAsset(assets, const []), universal);
    });

    test('returns null when no APK assets are present', () {
      expect(selectApkAsset(const [checksum], const ['arm64-v8a']), isNull);
      expect(selectApkAsset(const [], const ['arm64-v8a']), isNull);
    });
  });
}
