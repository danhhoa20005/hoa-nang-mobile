import 'package:equatable/equatable.dart';

/// Kết quả kích hoạt trình cài đặt gói cập nhật cấp hệ điều hành.
enum ApkInstallOutcome {
  /// Đã mở hộp thoại trình cài đặt gói của Android (`PackageInstaller`).
  launched,

  /// Cần người dùng bật quyền "Cài đặt ứng dụng không xác định" lần đầu; sẽ tự tiếp tục khi quay lại.
  permissionRequired,
}

/// Thông tin bản phát hành mới công khai từ kho chính thức của Hoa Nắng School.
class AppReleaseInfo extends Equatable {
  const AppReleaseInfo({
    required this.tagName,
    required this.version,
    required this.releaseNotes,
    required this.htmlUrl,
    this.publishedAt,
    this.apkDownloadUrl,
    this.apkFileName,
    this.apkSizeBytes,
  });

  static const String officialRepoHttpsPrefix = 'https://github.com/danhhoa20005/hoa-nang-mobile/';
  static const String officialDownloadHttpsPrefix =
      'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/';

  final String tagName;
  final String version;
  final String releaseNotes;
  final String htmlUrl;
  final DateTime? publishedAt;

  /// Đường dẫn HTTPS chính thức của tệp `.apk` đính kèm trên GitHub Release (chỉ có khi kênh tự cập nhật bật).
  final String? apkDownloadUrl;
  final String? apkFileName;
  final int? apkSizeBytes;

  bool get hasDirectApk => apkDownloadUrl != null && apkDownloadUrl!.isNotEmpty;

  /// Chuẩn hóa chuỗi phiên bản (bỏ tiền tố `v`/`V` và hậu tố build `+...`) để hiển thị và lưu đối chiếu.
  static String normalizeVersion(String raw) {
    final withoutPrefix = raw.trim().replaceFirst(RegExp(r'^[vV]'), '');
    return withoutPrefix.split('+').first.trim();
  }

  /// Kiểm tra nghiêm ngặt liên kết trang phát hành phải là HTTPS thuộc kho chính thức, không trỏ tới tệp nhị phân.
  static bool isValidOfficialReleaseUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (!trimmed.startsWith(officialRepoHttpsPrefix)) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') return false;
    if (uri.userInfo.isNotEmpty || uri.pathSegments.contains('..') || uri.pathSegments.contains('.')) {
      return false;
    }
    if (uri.pathSegments.length < 2 ||
        uri.pathSegments[0] != 'danhhoa20005' ||
        uri.pathSegments[1] != 'hoa-nang-mobile') {
      return false;
    }
    final lowerPath = uri.path.toLowerCase();
    return !lowerPath.endsWith('.apk') && !lowerPath.endsWith('.aab') && !lowerPath.endsWith('.ipa');
  }

  /// Kiểm tra nghiêm ngặt đường dẫn tải gói `.apk` phải là HTTPS thuộc đúng `releases/download/` của kho chính thức.
  static bool isValidOfficialApkDownloadUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (!trimmed.startsWith(officialDownloadHttpsPrefix)) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') return false;
    if (uri.userInfo.isNotEmpty || uri.pathSegments.contains('..') || uri.pathSegments.contains('.')) {
      return false;
    }
    if (uri.pathSegments.length < 6 ||
        uri.pathSegments[0] != 'danhhoa20005' ||
        uri.pathSegments[1] != 'hoa-nang-mobile' ||
        uri.pathSegments[2] != 'releases' ||
        uri.pathSegments[3] != 'download') {
      return false;
    }
    return uri.path.toLowerCase().endsWith('.apk');
  }

  /// So sánh hai chuỗi phiên bản theo chuẩn SemVer (`major.minor.patch`).
  /// Trả `null` nếu một trong hai chuỗi không hợp lệ.
  static int? compareSemver(String candidate, String baseline) {
    final a = _parseSemver(candidate);
    final b = _parseSemver(baseline);
    if (a == null || b == null) return null;
    if (a.major != b.major) return a.major.compareTo(b.major);
    if (a.minor != b.minor) return a.minor.compareTo(b.minor);
    if (a.patch != b.patch) return a.patch.compareTo(b.patch);
    if (a.preRelease == null && b.preRelease == null) return 0;
    if (a.preRelease == null) return 1;
    if (b.preRelease == null) return -1;
    return a.preRelease!.compareTo(b.preRelease!);
  }

  /// Trả `true` khi phiên bản của bản phát hành này mới hơn [currentVersion].
  bool isNewerThan(String currentVersion) {
    final cmp = compareSemver(version, currentVersion);
    return cmp != null && cmp > 0;
  }

  static ({int major, int minor, int patch, String? preRelease})? _parseSemver(String raw) {
    final withoutBuild = normalizeVersion(raw);
    if (withoutBuild.isEmpty) return null;
    final dashIdx = withoutBuild.indexOf('-');
    final core = dashIdx == -1 ? withoutBuild : withoutBuild.substring(0, dashIdx);
    final preRelease = dashIdx == -1 ? null : withoutBuild.substring(dashIdx + 1).trim();
    if (preRelease != null && preRelease.isEmpty) return null;

    final parts = core.split('.');
    if (parts.length < 2 || parts.length > 3) return null;
    final major = int.tryParse(parts[0]);
    final minor = int.tryParse(parts[1]);
    final patch = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (major == null || minor == null || patch == null || major < 0 || minor < 0 || patch < 0) {
      return null;
    }
    return (major: major, minor: minor, patch: patch, preRelease: preRelease);
  }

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
  ];
}
