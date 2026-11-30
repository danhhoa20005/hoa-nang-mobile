import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/app_update_entities.dart';

/// Giao diện kết nối tầng native (Android/iOS) cho phiên bản app và cài đặt bản mới.
abstract interface class AppUpdatePlatform {
  /// Cho biết nền tảng có hỗ trợ tải & mở trực tiếp bộ cài APK hay không (chỉ Android).
  bool get supportsDirectApkInstall;

  /// Đọc phiên bản thật từ Android `PackageInfo` hoặc iOS `Info.plist`.
  Future<AppVersion> getCurrentVersion();

  /// Đường dẫn thư mục cache nội bộ (`<cacheDir>/updates`) chứa file APK tải về.
  Future<String> getUpdateCacheDir();

  /// Tính mã băm SHA-256 (lowercase hex) cho file APK vừa tải về.
  Future<String> sha256File(String filePath);

  /// Kích hoạt trình cài đặt APK hệ thống qua `FileProvider` (Android).
  Future<void> installApk(String filePath);

  /// Mở trang phát hành GitHub bằng trình duyệt hệ thống (iOS / fallback Android).
  Future<void> openExternalUrl(String url);
}

/// Hợp đồng kiểm tra, tải, xác minh toàn vẹn và cài đặt bản cập nhật ứng dụng.
abstract interface class AppUpdateRepository {
  bool get isConfigured;

  bool get supportsDirectApkInstall;

  Future<AppVersion> getCurrentVersion();

  /// Kiểm tra bản phát hành mới nhất trên GitHub Releases.
  ///
  /// [respectThrottle] = true khi tự động kiểm tra lúc khởi động (giới hạn 6 giờ/lần).
  Future<Result<UpdateCheckResult>> checkForUpdate({
    bool respectThrottle = false,
    bool respectSkip = true,
    Cancellation? cancellation,
  });

  /// Tải file APK từ GitHub Releases về thư mục cache tạm và kiểm tra SHA-256 (nếu có).
  Future<Result<String>> downloadApk(
    AppReleaseInfo release, {
    required void Function(double progress) onProgress,
    Cancellation? cancellation,
  });

  /// Mở trình cài đặt hệ thống cho file APK đã tải.
  Future<Result<void>> installApk(String filePath);

  /// Mở liên kết trang phát hành trên GitHub.
  Future<Result<void>> openReleasePage(String url);

  /// Ghi nhớ phiên bản người dùng chọn "Bỏ qua bản này".
  Future<void> skipVersion(String tagName);
}
