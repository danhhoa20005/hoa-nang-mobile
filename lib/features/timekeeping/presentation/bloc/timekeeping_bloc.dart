import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../domain/usecases/create_timekeeping_correction_usecase.dart';
import '../../domain/usecases/get_my_timekeeping_usecase.dart';
import '../../domain/usecases/manual_check_in_usecase.dart';
import 'timekeeping_event.dart';
import 'timekeeping_state.dart';

/// Bloc quản lý nghiệp vụ Chấm công & Đơn chấm công bù cho Giáo viên và Bảo vệ (`P2-02`).
class TimekeepingBloc extends Bloc<TimekeepingEvent, TimekeepingState> {
  TimekeepingBloc({
    this.getMyTimekeepingUseCase,
    this.manualCheckInUseCase,
    this.createCorrectionUseCase,
  }) : super(
         TimekeepingState(selectedWorkDate: SchoolDateUtils.todayWorkDateKey()),
       ) {
    on<MyTimekeepingRequested>(_onMyTimekeepingRequested);
    on<ManualCheckInSubmitted>(_onManualCheckInSubmitted);
    on<CorrectionWorkDateSelected>(_onCorrectionWorkDateSelected);
    on<TimekeepingCorrectionSubmitted>(_onCorrectionSubmitted);
  }

  final GetMyTimekeepingUseCase? getMyTimekeepingUseCase;
  final ManualCheckInUseCase? manualCheckInUseCase;
  final CreateTimekeepingCorrectionUseCase? createCorrectionUseCase;

  /// Tải lịch sử chấm công và đơn điều chỉnh cá nhân, bảo vệ bằng `requestGeneration`.
  Future<void> _onMyTimekeepingRequested(
    MyTimekeepingRequested event,
    Emitter<TimekeepingState> emit,
  ) async {
    final useCase = getMyTimekeepingUseCase;
    if (useCase == null) return;

    final nextGen = state.requestGeneration + 1;
    emit(
      state.copyWith(
        status: TimekeepingStatus.loading,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final overview = await useCase();
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: TimekeepingStatus.success,
          records: overview.records,
          corrections: overview.corrections,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: TimekeepingStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Thực hiện chấm công thủ công vào ca hôm nay, chặn gửi trùng bằng `isSubmitting`.
  Future<void> _onManualCheckInSubmitted(
    ManualCheckInSubmitted event,
    Emitter<TimekeepingState> emit,
  ) async {
    final useCase = manualCheckInUseCase;
    if (useCase == null || state.isSubmitting) return;

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );
    try {
      final saved = await useCase(note: event.note);
      if (emit.isDone) return;

      final existingIdx = state.records.indexWhere((r) => r.id == saved.id);
      final updated = [...state.records];
      if (existingIdx >= 0) {
        updated[existingIdx] = saved;
      } else {
        updated.insert(0, saved);
      }

      emit(
        state.copyWith(
          status: TimekeepingStatus.success,
          records: updated,
          isSubmitting: false,
          actionMessage: 'Đã ghi nhận chấm công hôm nay thành công.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }

  /// Cập nhật ngày công đang chọn trên biểu mẫu xin chấm công bù.
  void _onCorrectionWorkDateSelected(
    CorrectionWorkDateSelected event,
    Emitter<TimekeepingState> emit,
  ) {
    emit(state.copyWith(selectedWorkDate: event.workDate, clearError: true));
  }

  /// Kiểm tra lý do và gửi đơn chấm công bù chờ Ban giám hiệu phê duyệt.
  Future<void> _onCorrectionSubmitted(
    TimekeepingCorrectionSubmitted event,
    Emitter<TimekeepingState> emit,
  ) async {
    final useCase = createCorrectionUseCase;
    if (useCase == null || state.isSubmitting) return;

    if (event.reason.trim().length < 5) {
      emit(
        state.copyWith(
          errorMessage: 'Lý do xin điều chỉnh công cần ít nhất 5 ký tự.',
          clearAction: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );
    try {
      final created = await useCase(
        CreateTimekeepingCorrectionParams(
          workDate: state.selectedWorkDate,
          reason: event.reason.trim(),
          requestedCheckInTime: event.requestedCheckInTime,
          requestedCheckOutTime: event.requestedCheckOutTime,
        ),
      );
      if (emit.isDone) return;

      emit(
        state.copyWith(
          status: TimekeepingStatus.success,
          corrections: [created, ...state.corrections],
          isSubmitting: false,
          actionMessage:
              'Đã gửi đơn chấm công bù. Đơn đang chờ Ban giám hiệu phê duyệt.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }
}
