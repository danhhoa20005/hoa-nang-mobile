import 'package:equatable/equatable.dart';

/// Kiểm tra URL tải/xem bản phát hành chỉ thuộc máy chủ GitHub tin cậy qua HTTPS.
///
/// SECURITY: Ngăn tấn công chuyển hướng tải APK từ nguồn giả mạo hoặc HTTP cleartext.
abstract final class AppUpdateUrlGuard {
  static const Set<String> trustedHosts = {
    'github.com',
    'api.github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
  };

  static bool isTrustedHttpsUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return false;
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https') return false;
    return trustedHosts.contains(uri.host.toLowerCase());
  }
}

/// Phiên bản ứng dụng chuẩn SemVer (`major.minor.patch+build`), hỗ trợ tiền tố `v`.
final class AppVersion extends Equatable implements Comparable<AppVersion> {
  const AppVersion({required this.major, required this.minor, required this.patch, this.buildNumber = 0});

  final int major;
  final int minor;
  final int patch;
  final int buildNumber;

  static final RegExp _pattern = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)(?:-[0-9A-Za-z.-]+)?(?:\+(\d+))?$');

  /// Phân tích chuỗi phiên bản (ví dụ `v0.2.0`, `0.2.0+5`); trả `null` nếu sai định dạng.
  static AppVersion? tryParse(String? raw, {int? overrideBuildNumber}) {
    if (raw == null) return null;
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;
    final major = int.tryParse(match.group(1)!);
    final minor = int.tryParse(match.group(2)!);
    final patch = int.tryParse(match.group(3)!);
    final parsedBuild = match.group(4) == null ? 0 : (int.tryParse(match.group(4)!) ?? 0);
    if (major == null || minor == null || patch == null) return null;
    return AppVersion(major: major, minor: minor, patch: patch, buildNumber: overrideBuildNumber ?? parsedBuild);
  }

  /// Nhãn ngắn hiển thị UI (ví dụ `v0.1.0+1` hoặc `v0.2.0`).
  String get label => buildNumber > 0 ? 'v$major.$minor.$patch+$buildNumber' : 'v$major.$minor.$patch';

  String get shortLabel => 'v$major.$minor.$patch';

  /// So sánh phiên bản: ưu tiên `major.minor.patch`, chỉ so `buildNumber` khi cả hai > 0.
  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major.compareTo(other.major);
    if (minor != other.minor) return minor.compareTo(other.minor);
    if (patch != other.patch) return patch.compareTo(other.patch);
    if (buildNumber > 0 && other.buildNumber > 0) {
      return buildNumber.compareTo(other.buildNumber);
    }
    return 0;
  }

  bool isNewerThan(AppVersion other) => compareTo(other) > 0;

  @override
  List<Object?> get props => [major, minor, patch, buildNumber];
}

/// Thông tin một bản phát hành mới đọc từ GitHub Releases.
final class AppReleaseInfo extends Equatable {
  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.releaseNotes,
    required this.htmlUrl,
    this.publishedAt,
    this.apkDownloadUrl,
    this.apkFileName,
    this.apkSizeBytes = 0,
    this.expectedSha256,
  });

  final String tagName;
  final AppVersion version;
  final String releaseNotes;
  final String htmlUrl;
  final DateTime? publishedAt;
  final String? apkDownloadUrl;
  final String? apkFileName;
  final int apkSizeBytes;

  /// Mã kiểm tra toàn vẹn SHA-256 (64 ký tự hex) nếu bản phát hành đính kèm.
  final String? expectedSha256;

  bool get hasDirectApk => AppUpdateUrlGuard.isTrustedHttpsUrl(apkDownloadUrl);

  @override
  List<Object?> get props => [
    tagName,
    version,
    releaseNotes,
    htmlUrl,
    publishedAt,
    apkDownloadUrl,
    apkFileName,
    apkSizeBytes,
    expectedSha256,
  ];
}

/// Kết quả kiểm tra cập nhật ứng dụng.
final class UpdateCheckResult extends Equatable {
  const UpdateCheckResult({
    required this.currentVersion,
    this.latestRelease,
    required this.hasUpdate,
    this.isSkipped = false,
  });

  final AppVersion currentVersion;
  final AppReleaseInfo? latestRelease;
  final bool hasUpdate;
  final bool isSkipped;

  @override
  List<Object?> get props => [currentVersion, latestRelease, hasUpdate, isSkipped];
}
