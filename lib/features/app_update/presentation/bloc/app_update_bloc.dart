import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_update_entities.dart';
import '../../domain/usecases/app_update_usecases.dart';

part 'app_update_event.dart';
part 'app_update_state.dart';

/// BLoC kiểm tra và cài đặt bản cập nhật từ GitHub Releases.
///
/// NOTE:
/// - Tự động kiểm tra lúc khởi động chỉ thực hiện nếu đã cấu hình repo (`isConfigured`),
///   tôn trọng throttle 6 giờ và KHÔNG làm phiền người dùng bằng lỗi mạng nền.
/// - Kiểm tra thủ công từ Tài khoản luôn gọi lại ngay và trả phản hồi rõ ràng.
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc({
    required CheckAppUpdate checkAppUpdate,
    required DownloadAppUpdate downloadAppUpdate,
    required InstallAppUpdate installAppUpdate,
  }) : _check = checkAppUpdate,
       _download = downloadAppUpdate,
       _install = installAppUpdate,
       super(AppUpdateState(supportsDirectApkInstall: checkAppUpdate.supportsDirectApkInstall)) {
    on<AppUpdateStartupChecked>(_onStartupChecked, transformer: droppable());
    on<AppUpdateManualChecked>(_onManualChecked, transformer: droppable());
    on<AppUpdateDownloadRequested>(_onDownloadRequested, transformer: droppable());
    on<AppUpdateDownloadCancelled>(_onDownloadCancelled);
    on<_AppUpdateDownloadProgressReported>(_onProgressReported);
    on<AppUpdateOpenReleaseRequested>(_onOpenReleaseRequested, transformer: droppable());
    on<AppUpdateVersionSkipped>(_onVersionSkipped, transformer: droppable());
  }

  final CheckAppUpdate _check;
  final DownloadAppUpdate _download;
  final InstallAppUpdate _install;

  Cancellation? _checkCancellation;
  Cancellation? _downloadCancellation;

  Future<void> _onStartupChecked(AppUpdateStartupChecked event, Emitter<AppUpdateState> emit) async {
    final version = await _check.currentVersion();
    if (emit.isDone) return;
    emit(state.copyWith(currentVersion: version));
    if (!_check.isConfigured || state.isBusy) return;
    await _runCheck(emit, isManual: false);
  }

  Future<void> _onManualChecked(AppUpdateManualChecked event, Emitter<AppUpdateState> emit) async {
    if (state.isDownloading || state.status == AppUpdateStatus.installing) return;
    await _runCheck(emit, isManual: true);
  }

  Future<void> _runCheck(Emitter<AppUpdateState> emit, {required bool isManual}) async {
    _checkCancellation?.cancel();
    final cancel = _checkCancellation = Cancellation();
    emit(state.copyWith(status: AppUpdateStatus.checking, isManualCheck: isManual, clearFailure: true));
    final res = await _check(respectThrottle: !isManual, respectSkip: !isManual, cancellation: cancel);
    if (emit.isDone || cancel.isCancelled) return;
    switch (res) {
      case Success<UpdateCheckResult>(value: final data):
        if (data.hasUpdate && data.latestRelease != null) {
          final shouldPrompt = isManual || !data.isSkipped;
          emit(
            state.copyWith(
              status: AppUpdateStatus.available,
              currentVersion: data.currentVersion,
              release: data.latestRelease,
              progress: 0,
              clearFailure: true,
              promptSeq: shouldPrompt ? state.promptSeq + 1 : state.promptSeq,
            ),
          );
        } else {
          emit(
            state.copyWith(
              status: AppUpdateStatus.upToDate,
              currentVersion: data.currentVersion,
              clearRelease: true,
              clearFailure: true,
              feedbackSeq: isManual ? state.feedbackSeq + 1 : state.feedbackSeq,
            ),
          );
        }
      case Err<UpdateCheckResult>(failure: final f):
        if (f is CancelledFailure) return;
        // NOTE: Kiểm tra nền im lặng khi offline/lỗi mạng; chỉ hiện lỗi khi người dùng bấm thủ công.
        emit(
          state.copyWith(
            status: isManual ? AppUpdateStatus.failure : AppUpdateStatus.idle,
            failure: isManual ? f : null,
            clearFailure: !isManual,
            feedbackSeq: isManual ? state.feedbackSeq + 1 : state.feedbackSeq,
          ),
        );
    }
  }

  Future<void> _onDownloadRequested(AppUpdateDownloadRequested event, Emitter<AppUpdateState> emit) async {
    final release = state.release;
    if (release == null) return;
    if (!state.canDirectInstall) {
      await _openReleaseUrl(release.htmlUrl, emit);
      return;
    }

    _downloadCancellation?.cancel();
    final cancel = _downloadCancellation = Cancellation();
    emit(state.copyWith(status: AppUpdateStatus.downloading, progress: 0, clearFailure: true));

    final downloadRes = await _download(
      release,
      cancellation: cancel,
      onProgress: (p) {
        if (!isClosed && !cancel.isCancelled) {
          add(_AppUpdateDownloadProgressReported(p));
        }
      },
    );
    if (emit.isDone) return;

    switch (downloadRes) {
      case Success<String>(value: final filePath):
        if (emit.isDone || cancel.isCancelled) return;
        emit(state.copyWith(status: AppUpdateStatus.installing, progress: 1, clearFailure: true));
        final installRes = await _install.installApk(filePath);
        if (emit.isDone) return;
        switch (installRes) {
          case Success<void>():
            emit(state.copyWith(status: AppUpdateStatus.available, progress: 1, clearFailure: true));
          case Err<void>(failure: final f):
            emit(state.copyWith(status: AppUpdateStatus.failure, failure: f, feedbackSeq: state.feedbackSeq + 1));
        }
      case Err<String>(failure: final f):
        if (f is CancelledFailure) {
          emit(state.copyWith(status: AppUpdateStatus.available, progress: 0, clearFailure: true));
        } else {
          emit(
            state.copyWith(
              status: AppUpdateStatus.failure,
              progress: 0,
              failure: f,
              feedbackSeq: state.feedbackSeq + 1,
            ),
          );
        }
    }
  }

  void _onDownloadCancelled(AppUpdateDownloadCancelled event, Emitter<AppUpdateState> emit) {
    _downloadCancellation?.cancel();
    _downloadCancellation = null;
    if (state.isDownloading) {
      emit(state.copyWith(status: AppUpdateStatus.available, progress: 0, clearFailure: true));
    }
  }

  void _onProgressReported(_AppUpdateDownloadProgressReported event, Emitter<AppUpdateState> emit) {
    if (!state.isDownloading) return;
    // PERFORMANCE: giảm tần suất phát state xuống mỗi bước ≥ 1% để tránh rebuild dày.
    if ((event.progress - state.progress).abs() < 0.01 && event.progress < 1.0) return;
    emit(state.copyWith(progress: event.progress));
  }

  Future<void> _onOpenReleaseRequested(AppUpdateOpenReleaseRequested event, Emitter<AppUpdateState> emit) async {
    final url = state.release?.htmlUrl;
    if (url == null || url.isEmpty) return;
    await _openReleaseUrl(url, emit);
  }

  Future<void> _openReleaseUrl(String url, Emitter<AppUpdateState> emit) async {
    final res = await _install.openReleasePage(url);
    if (emit.isDone) return;
    if (res case Err<void>(failure: final f)) {
      emit(state.copyWith(status: AppUpdateStatus.failure, failure: f, feedbackSeq: state.feedbackSeq + 1));
    }
  }

  Future<void> _onVersionSkipped(AppUpdateVersionSkipped event, Emitter<AppUpdateState> emit) async {
    final tag = state.release?.tagName;
    if (tag != null && tag.isNotEmpty) {
      await _install.skipVersion(tag);
    }
  }

  @override
  Future<void> close() {
    _checkCancellation?.cancel();
    _downloadCancellation?.cancel();
    return super.close();
  }
}
