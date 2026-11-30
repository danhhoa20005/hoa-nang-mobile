part of 'app_update_bloc.dart';

/// Trạng thái quy trình kiểm tra & cập nhật ứng dụng.
enum AppUpdateStatus { idle, checking, upToDate, available, downloading, installing, failure }

final class AppUpdateState extends Equatable {
  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.currentVersion = const AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1),
    this.release,
    this.progress = 0,
    this.failure,
    this.isManualCheck = false,
    this.supportsDirectApkInstall = false,
    this.promptSeq = 0,
    this.feedbackSeq = 0,
  });

  final AppUpdateStatus status;
  final AppVersion currentVersion;
  final AppReleaseInfo? release;
  final double progress;
  final Failure? failure;
  final bool isManualCheck;
  final bool supportsDirectApkInstall;

  /// Tăng mỗi khi cần tự động mở hộp thoại cập nhật (có bản mới chưa bị bỏ qua hoặc user bấm kiểm tra).
  final int promptSeq;

  /// Tăng mỗi khi hoàn tất kiểm tra thủ công với kết quả "đã mới nhất" hoặc lỗi cần thông báo.
  final int feedbackSeq;

  bool get hasUpdate => release != null && release!.version.isNewerThan(currentVersion);

  bool get canDirectInstall => supportsDirectApkInstall && (release?.hasDirectApk ?? false);

  bool get isDownloading => status == AppUpdateStatus.downloading;

  bool get isBusy =>
      status == AppUpdateStatus.checking ||
      status == AppUpdateStatus.downloading ||
      status == AppUpdateStatus.installing;

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    AppVersion? currentVersion,
    AppReleaseInfo? release,
    bool clearRelease = false,
    double? progress,
    Failure? failure,
    bool clearFailure = false,
    bool? isManualCheck,
    bool? supportsDirectApkInstall,
    int? promptSeq,
    int? feedbackSeq,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      currentVersion: currentVersion ?? this.currentVersion,
      release: clearRelease ? null : (release ?? this.release),
      progress: progress ?? this.progress,
      failure: clearFailure ? null : (failure ?? this.failure),
      isManualCheck: isManualCheck ?? this.isManualCheck,
      supportsDirectApkInstall: supportsDirectApkInstall ?? this.supportsDirectApkInstall,
      promptSeq: promptSeq ?? this.promptSeq,
      feedbackSeq: feedbackSeq ?? this.feedbackSeq,
    );
  }

  @override
  List<Object?> get props => [
    status,
    currentVersion,
    release,
    progress,
    failure,
    isManualCheck,
    supportsDirectApkInstall,
    promptSeq,
    feedbackSeq,
  ];
}
