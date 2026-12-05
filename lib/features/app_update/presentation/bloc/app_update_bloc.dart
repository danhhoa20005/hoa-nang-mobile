import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/app_release_info.dart';
import '../../domain/repositories/app_update_repository.dart';

part 'app_update_event.dart';
part 'app_update_state.dart';

/// Quản lý kiểm tra phiên bản ứng dụng tự động (giới hạn 6 giờ/lần, im lặng khi lỗi mạng)
/// và kiểm tra thủ công từ màn Tài khoản/Menu.
class AppUpdateBloc extends Bloc<AppUpdateEvent, AppUpdateState> {
  AppUpdateBloc({required AppUpdateRepository repository, DateTime Function()? now})
    : _repository = repository,
      _now = now ?? DateTime.now,
      super(AppUpdateState(currentVersion: repository.currentVersion, dismissedVersion: repository.dismissedVersion)) {
    on<AppUpdateAutoCheckRequested>(_onAutoCheck, transformer: droppable());
    on<AppUpdateManualCheckRequested>(_onManualCheck, transformer: droppable());
    on<AppUpdateDismissed>(_onDismissed, transformer: sequential());
  }

  static const Duration autoCheckThrottle = Duration(hours: 6);

  final AppUpdateRepository _repository;
  final DateTime Function() _now;
  Cancellation? _activeCancellation;

  Future<void> _onAutoCheck(AppUpdateAutoCheckRequested event, Emitter<AppUpdateState> emit) async {
    final checkedAt = _now();
    final lastCheck = _repository.lastAutoCheckAt;
    if (lastCheck != null && checkedAt.difference(lastCheck) < autoCheckThrottle) {
      return;
    }

    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    final result = await _repository.checkLatestRelease(cancellation: cancellation);
    if (cancellation.isCancelled) return;

    switch (result) {
      case Err<AppReleaseInfo?>(:final failure):
        if (failure is RateLimitedFailure) {
          await _repository.markAutoChecked(checkedAt);
        }
        return;
      case Success<AppReleaseInfo?>(:final value):
        await _repository.markAutoChecked(checkedAt);
        if (value == null || !value.isNewerThan(_repository.currentVersion)) {
          return;
        }
        final dismissed = _repository.dismissedVersion;
        if (dismissed != null &&
            AppReleaseInfo.normalizeVersion(dismissed) == AppReleaseInfo.normalizeVersion(value.version)) {
          return;
        }
        emit(
          state.copyWith(
            availableRelease: value,
            dismissedVersion: dismissed,
            autoPromptTick: state.autoPromptTick + 1,
          ),
        );
    }
  }

  Future<void> _onManualCheck(AppUpdateManualCheckRequested event, Emitter<AppUpdateState> emit) async {
    _activeCancellation?.cancel();
    final cancellation = Cancellation();
    _activeCancellation = cancellation;

    emit(state.copyWith(isChecking: true, clearManualFailure: true));
    final result = await _repository.checkLatestRelease(cancellation: cancellation);
    if (cancellation.isCancelled) {
      emit(state.copyWith(isChecking: false));
      return;
    }

    switch (result) {
      case Err<AppReleaseInfo?>(:final failure):
        if (failure is CancelledFailure) {
          emit(state.copyWith(isChecking: false));
          return;
        }
        emit(
          state.copyWith(
            isChecking: false,
            manualStatus: AppUpdateManualStatus.failed,
            manualFailure: failure,
            manualCheckResultTick: state.manualCheckResultTick + 1,
          ),
        );
      case Success<AppReleaseInfo?>(:final value):
        await _repository.markAutoChecked(_now());
        if (value != null && value.isNewerThan(_repository.currentVersion)) {
          emit(
            state.copyWith(
              isChecking: false,
              availableRelease: value,
              manualStatus: AppUpdateManualStatus.updateAvailable,
              clearManualFailure: true,
              manualCheckResultTick: state.manualCheckResultTick + 1,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            isChecking: false,
            clearAvailableRelease: true,
            manualStatus: AppUpdateManualStatus.upToDate,
            clearManualFailure: true,
            manualCheckResultTick: state.manualCheckResultTick + 1,
          ),
        );
    }
  }

  Future<void> _onDismissed(AppUpdateDismissed event, Emitter<AppUpdateState> emit) async {
    final normalized = AppReleaseInfo.normalizeVersion(event.version);
    await _repository.dismissVersion(normalized);
    emit(state.copyWith(dismissedVersion: normalized));
  }

  @override
  Future<void> close() {
    _activeCancellation?.cancel();
    return super.close();
  }
}
