import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/app_update/data/mappers/github_release_mapper.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_update_entities.dart';

void main() {
  group('AppVersion SemVer', () {
    test('phân tích đúng các dạng tag hợp lệ và từ chối chuỗi sai định dạng', () {
      expect(AppVersion.tryParse('v0.2.0'), const AppVersion(major: 0, minor: 2, patch: 0));
      expect(AppVersion.tryParse('0.1.5+12'), const AppVersion(major: 0, minor: 1, patch: 5, buildNumber: 12));
      expect(
        AppVersion.tryParse('1.2.3', overrideBuildNumber: 9),
        const AppVersion(major: 1, minor: 2, patch: 3, buildNumber: 9),
      );
      expect(AppVersion.tryParse('invalid'), isNull);
      expect(AppVersion.tryParse(''), isNull);
    });

    test('so sánh phiên bản chính xác cả major/minor/patch và buildNumber', () {
      const v010b1 = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1);
      const v010b2 = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 2);
      const v010Tag = AppVersion(major: 0, minor: 1, patch: 0);
      const v020Tag = AppVersion(major: 0, minor: 2, patch: 0);

      expect(v020Tag.isNewerThan(v010b1), isTrue);
      expect(v010b2.isNewerThan(v010b1), isTrue);
      // Tag GitHub `v0.1.0` không có buildNumber không được xem là cũ/mới hơn bản cài `0.1.0+1`.
      expect(v010Tag.isNewerThan(v010b1), isFalse);
      expect(v010b1.isNewerThan(v010Tag), isFalse);
    });
  });

  group('AppUpdateUrlGuard (SECURITY)', () {
    test('chỉ chấp nhận HTTPS trên các host GitHub tin cậy', () {
      expect(
        AppUpdateUrlGuard.isTrustedHttpsUrl('https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0'),
        isTrue,
      );
      expect(
        AppUpdateUrlGuard.isTrustedHttpsUrl('https://objects.githubusercontent.com/github-production-release-asset/1'),
        isTrue,
      );
      expect(AppUpdateUrlGuard.isTrustedHttpsUrl('http://github.com/danhhoa20005/hoa-nang-mobile'), isFalse);
      expect(AppUpdateUrlGuard.isTrustedHttpsUrl('https://evil.example.com/fake.apk'), isFalse);
      expect(AppUpdateUrlGuard.isTrustedHttpsUrl(''), isFalse);
    });
  });

  group('GitHubReleaseMapper', () {
    const validSha = 'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2';

    test('giải mã đầy đủ APK release, dung lượng và mã kiểm tra SHA-256', () {
      final info = GitHubReleaseMapper.fromJson({
        'tag_name': 'v0.2.0',
        'draft': false,
        'prerelease': false,
        'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0',
        'body': '## Thay đổi\n- Sửa lỗi đón trả\nSHA-256: `$validSha`',
        'published_at': '2026-12-01T08:00:00Z',
        'assets': [
          {
            'name': 'hoa-nang-v0.2.0-release.apk',
            'size': 28500000,
            'browser_download_url':
                'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.0/hoa-nang-v0.2.0-release.apk',
          },
        ],
      });

      expect(info, isNotNull);
      expect(info!.version, const AppVersion(major: 0, minor: 2, patch: 0));
      expect(info.hasDirectApk, isTrue);
      expect(info.apkSizeBytes, 28500000);
      expect(info.expectedSha256, validSha);
    });

    test('bỏ qua bản draft, prerelease và bỏ qua asset có URL không tin cậy', () {
      expect(
        GitHubReleaseMapper.fromJson({
          'tag_name': 'v0.2.0',
          'draft': true,
          'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0',
        }),
        isNull,
      );
      expect(
        GitHubReleaseMapper.fromJson({
          'tag_name': 'v0.2.0-beta.1',
          'prerelease': true,
          'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0-beta.1',
        }),
        isNull,
      );

      final stripped = GitHubReleaseMapper.fromJson({
        'tag_name': 'v0.2.0',
        'draft': false,
        'prerelease': false,
        'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0',
        'assets': [
          {'name': 'evil.apk', 'size': 1024, 'browser_download_url': 'https://evil.example.com/evil.apk'},
        ],
      });
      expect(stripped, isNotNull);
      expect(stripped!.hasDirectApk, isFalse);
      expect(stripped.apkDownloadUrl, isNull);
    });
  });
}
