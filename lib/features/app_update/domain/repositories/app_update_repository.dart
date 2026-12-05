import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/app_release_info.dart';

/// Hợp đồng kiểm tra bản phát hành mới và quản lý trạng thái nhắc cập nhật cục bộ.
abstract interface class AppUpdateRepository {
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation});

  String get currentVersion;

  String? get dismissedVersion;

  Future<void> dismissVersion(String version);

  DateTime? get lastAutoCheckAt;

  Future<void> markAutoChecked(DateTime at);
}
