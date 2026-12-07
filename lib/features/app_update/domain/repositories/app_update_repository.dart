import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/app_release_info.dart';

typedef ApkDownloadProgressCallback = void Function(int receivedBytes, int totalBytes);

/// Hợp đồng kiểm tra bản phát hành mới, tải gói `.apk` chính thức và kích hoạt trình cài đặt Android.
abstract class AppUpdateRepository {
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation});

  String get currentVersion;

  String? get dismissedVersion;

  Future<void> dismissVersion(String version);

  DateTime? get lastAutoCheckAt;

  Future<void> markAutoChecked(DateTime at);

  /// `true` trên thiết bị Android khi kênh tự cập nhật nội bộ được bật.
  bool get supportsDirectInstall => false;

  /// Tải tệp `.apk` của [release] về thư mục đệm riêng của ứng dụng kèm kiểm tra chữ ký ZIP/kích thước.
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async => const Result.failure(ModuleUnavailableFailure());

  /// Mở trình cài đặt gói hệ thống của Android cho tệp [filePath] đã tải xong.
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath) async =>
      const Result.failure(ModuleUnavailableFailure());
}
