import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/app_update_entities.dart';
import '../repositories/app_update_repository.dart';

/// Kiểm tra phiên bản mới nhất trên GitHub Releases.
class CheckAppUpdate {
  const CheckAppUpdate(this._repo);

  final AppUpdateRepository _repo;

  bool get isConfigured => _repo.isConfigured;

  bool get supportsDirectApkInstall => _repo.supportsDirectApkInstall;

  Future<AppVersion> currentVersion() => _repo.getCurrentVersion();

  Future<Result<UpdateCheckResult>> call({
    bool respectThrottle = false,
    bool respectSkip = true,
    Cancellation? cancellation,
  }) => _repo.checkForUpdate(respectThrottle: respectThrottle, respectSkip: respectSkip, cancellation: cancellation);
}

/// Tải và xác minh toàn vẹn tệp APK mới.
class DownloadAppUpdate {
  const DownloadAppUpdate(this._repo);

  final AppUpdateRepository _repo;

  Future<Result<String>> call(
    AppReleaseInfo release, {
    required void Function(double progress) onProgress,
    Cancellation? cancellation,
  }) => _repo.downloadApk(release, onProgress: onProgress, cancellation: cancellation);
}

/// Mở trình cài đặt hệ thống (Android) hoặc trang GitHub Releases (iOS/fallback).
class InstallAppUpdate {
  const InstallAppUpdate(this._repo);

  final AppUpdateRepository _repo;

  Future<Result<void>> installApk(String filePath) => _repo.installApk(filePath);

  Future<Result<void>> openReleasePage(String url) => _repo.openReleasePage(url);

  Future<void> skipVersion(String tagName) => _repo.skipVersion(tagName);
}
