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
    this.apkSha256,
  });

  static const String officialRepoHttpsPrefix = 'https://github.com/danhhoa20005/hoa-nang-mobile/';
  static const String officialDownloadHttpsPrefix =
      'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/';

  /// Giới hạn trần kích thước gói `.apk` tải trực tiếp (`180 MiB`) để chống cạn bộ nhớ/ổ đĩa (`AUD-02`).
  static const int maxApkSizeBytes = 180 * 1024 * 1024;

  static final RegExp _sha256HexPattern = RegExp(r'^[0-9a-f]{64}$');
  static final RegExp _nonNegativeIntNoLeadingZero = RegExp(r'^(0|[1-9][0-9]*)$');
  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');
  static final RegExp _semverIdentifier = RegExp(r'^[0-9A-Za-z-]+$');

  final String tagName;
  final String version;
  final String releaseNotes;
  final String htmlUrl;
  final DateTime? publishedAt;

  /// Đường dẫn HTTPS chính thức của tệp `.apk` đính kèm trên GitHub Release (chỉ có khi kênh tự cập nhật bật).
  final String? apkDownloadUrl;
  final String? apkFileName;
  final int? apkSizeBytes;

  /// Mã băm SHA-256 (64 ký tự hex chữ thường) đã xác minh từ siêu dữ liệu phát hành chính thức (`AUD-02`).
  final String? apkSha256;

  /// Chỉ cho phép tải & cài trực tiếp khi có đủ URL khớp `tagName`, kích thước hợp lệ (`<= 180 MiB`) và SHA-256 hợp lệ.
  bool get hasVerifiedDirectApk {
    final url = apkDownloadUrl?.trim() ?? '';
    final size = apkSizeBytes;
    final digest = normalizeSha256(apkSha256);
    if (url.isEmpty || size == null || size <= 0 || size > maxApkSizeBytes || digest == null) {
      return false;
    }
    return isValidOfficialApkDownloadUrl(url, expectedTag: tagName);
  }

  /// Bí danh bảo toàn tương thích nhưng luôn khóa cứng theo [hasVerifiedDirectApk] (`AUD-02`).
  bool get hasDirectApk => hasVerifiedDirectApk;

  static bool isValidSha256Hex(String raw) => _sha256HexPattern.hasMatch(raw.trim().toLowerCase());

  static String? normalizeSha256(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.trim().toLowerCase();
    if (cleaned.startsWith('sha256:')) {
      cleaned = cleaned.substring('sha256:'.length).trim();
    }
    return _sha256HexPattern.hasMatch(cleaned) ? cleaned : null;
  }

  /// Chuẩn hóa chuỗi phiên bản (bỏ tiền tố `v`/`V` và hậu tố build `+...`) để hiển thị và lưu đối chiếu.
  static String normalizeVersion(String raw) {
    final trimmed = raw.trim();
    final withoutPrefix = (trimmed.startsWith('v') || trimmed.startsWith('V')) ? trimmed.substring(1) : trimmed;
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

  /// Kiểm tra nghiêm ngặt đường dẫn tải gói `.apk` phải là HTTPS thuộc đúng `releases/download/<tag>/<file>.apk`
  /// của kho chính thức (khớp [expectedTag] khi truyền vào).
  static bool isValidOfficialApkDownloadUrl(String rawUrl, {String? expectedTag}) {
    final trimmed = rawUrl.trim();
    if (!trimmed.startsWith(officialDownloadHttpsPrefix)) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') return false;
    if (uri.userInfo.isNotEmpty ||
        uri.query.isNotEmpty ||
        uri.fragment.isNotEmpty ||
        uri.pathSegments.contains('..') ||
        uri.pathSegments.contains('.')) {
      return false;
    }
    if (uri.pathSegments.length != 6 ||
        uri.pathSegments[0] != 'danhhoa20005' ||
        uri.pathSegments[1] != 'hoa-nang-mobile' ||
        uri.pathSegments[2] != 'releases' ||
        uri.pathSegments[3] != 'download') {
      return false;
    }
    final urlTag = Uri.decodeComponent(uri.pathSegments[4]).trim();
    final fileName = uri.pathSegments[5].trim();
    if (urlTag.isEmpty || fileName.isEmpty || !fileName.toLowerCase().endsWith('.apk')) {
      return false;
    }
    if (expectedTag != null && expectedTag.trim().isNotEmpty && urlTag != expectedTag.trim()) {
      return false;
    }
    return true;
  }

  /// So sánh hai chuỗi phiên bản theo đúng chuẩn SemVer 2.0.0 (§2, §9, §10, §11 — `AUD-14`).
  /// Trả `null` nếu một trong hai chuỗi không hợp lệ (ví dụ thiếu patch, số có `0` đứng đầu, token rỗng).
  static int? compareSemver(String candidate, String baseline) {
    final a = _parseSemver(candidate);
    final b = _parseSemver(baseline);
    if (a == null || b == null) return null;
    if (a.major != b.major) return a.major.compareTo(b.major);
    if (a.minor != b.minor) return a.minor.compareTo(b.minor);
    if (a.patch != b.patch) return a.patch.compareTo(b.patch);
    final aPre = a.preRelease;
    final bPre = b.preRelease;
    if (aPre == null && bPre == null) return 0;
    if (aPre == null) return 1;
    if (bPre == null) return -1;

    final minLen = aPre.length < bPre.length ? aPre.length : bPre.length;
    for (var i = 0; i < minLen; i++) {
      final left = aPre[i];
      final right = bPre[i];
      if (left == right) continue;
      final leftIsNum = _digitsOnly.hasMatch(left);
      final rightIsNum = _digitsOnly.hasMatch(right);
      if (leftIsNum && rightIsNum) {
        return BigInt.parse(left).compareTo(BigInt.parse(right));
      }
      if (leftIsNum != rightIsNum) {
        // SemVer 2.0.0 §11.4.1.2: Numeric identifiers always have lower precedence than non-numeric.
        return leftIsNum ? -1 : 1;
      }
      return left.compareTo(right);
    }
    return aPre.length.compareTo(bPre.length);
  }

  /// Trả `true` khi phiên bản của bản phát hành này mới hơn [currentVersion].
  bool isNewerThan(String currentVersion) {
    final cmp = compareSemver(version, currentVersion);
    return cmp != null && cmp > 0;
  }

  static ({BigInt major, BigInt minor, BigInt patch, List<String>? preRelease})? _parseSemver(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final withoutPrefix = (trimmed.startsWith('v') || trimmed.startsWith('V')) ? trimmed.substring(1) : trimmed;
    if (withoutPrefix.isEmpty) return null;

    // Tách và xác thực build metadata `+...` (nếu có).
    final plusIdx = withoutPrefix.indexOf('+');
    final withoutBuild = plusIdx == -1 ? withoutPrefix : withoutPrefix.substring(0, plusIdx);
    if (plusIdx != -1) {
      final buildRaw = withoutPrefix.substring(plusIdx + 1);
      if (buildRaw.isEmpty || buildRaw.contains('+')) return null;
      for (final id in buildRaw.split('.')) {
        if (id.isEmpty || !_semverIdentifier.hasMatch(id)) return null;
      }
    }
    if (withoutBuild.isEmpty) return null;

    final dashIdx = withoutBuild.indexOf('-');
    final core = dashIdx == -1 ? withoutBuild : withoutBuild.substring(0, dashIdx);
    List<String>? preIds;
    if (dashIdx != -1) {
      final preRaw = withoutBuild.substring(dashIdx + 1);
      if (preRaw.isEmpty) return null;
      final tokens = preRaw.split('.');
      for (final id in tokens) {
        if (id.isEmpty || !_semverIdentifier.hasMatch(id)) return null;
        if (_digitsOnly.hasMatch(id) && !_nonNegativeIntNoLeadingZero.hasMatch(id)) {
          return null;
        }
      }
      preIds = tokens;
    }

    final parts = core.split('.');
    if (parts.length != 3) return null;
    for (final part in parts) {
      if (!_nonNegativeIntNoLeadingZero.hasMatch(part)) return null;
    }
    return (
      major: BigInt.parse(parts[0]),
      minor: BigInt.parse(parts[1]),
      patch: BigInt.parse(parts[2]),
      preRelease: preIds,
    );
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
    apkSha256,
  ];
}
