import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../../../core/utils/school_date_utils.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/usecases/create_leave_request_usecase.dart';
import '../../../domain/usecases/get_leave_requests_usecase.dart';
import 'leave_request_event.dart';
import 'leave_request_state.dart';

/// Bloc quản lý danh sách đơn xin nghỉ học và biểu mẫu gửi đơn xin nghỉ mới.
class LeaveRequestBloc extends Bloc<LeaveRequestEvent, LeaveRequestState> {
  LeaveRequestBloc({
    this.getLeaveRequestsUseCase,
    this.createLeaveRequestUseCase,
    String? initialDate,
  }) : super(
         LeaveRequestState(
           startDate: initialDate ?? SchoolDateUtils.todayWorkDateKey(),
           endDate: initialDate ?? SchoolDateUtils.todayWorkDateKey(),
         ),
       ) {
    on<LeaveRequestsLoaded>(_onLoaded);
    on<LeaveRequestStatusFilterChanged>(_onStatusFilterChanged);
    on<LeaveRequestStartDateChanged>(_onStartDateChanged);
    on<LeaveRequestEndDateChanged>(_onEndDateChanged);
    on<LeaveRequestReasonChanged>(_onReasonChanged);
    on<LeaveRequestSubmitted>(_onSubmitted);
  }

  final GetLeaveRequestsUseCase? getLeaveRequestsUseCase;
  final CreateLeaveRequestUseCase? createLeaveRequestUseCase;
  int _requestGeneration = 0;

  /// Xử lý nạp danh sách đơn xin nghỉ học với bộ đếm `_requestGeneration`.
  Future<void> _onLoaded(
    LeaveRequestsLoaded event,
    Emitter<LeaveRequestState> emit,
  ) async {
    await _fetchLeaveRequests(
      emit,
      event.studentId ?? state.activeStudentId,
      event.statusFilter ?? state.statusFilter,
    );
  }

  /// Xử lý khi người dùng đổi bộ lọc trạng thái đơn nghỉ (`pending`, `approved`, `rejected`, `null`).
  Future<void> _onStatusFilterChanged(
    LeaveRequestStatusFilterChanged event,
    Emitter<LeaveRequestState> emit,
  ) async {
    await _fetchLeaveRequests(emit, state.activeStudentId, event.statusFilter);
  }

  /// Cập nhật ngày bắt đầu nghỉ trên biểu mẫu tạo đơn.
  void _onStartDateChanged(
    LeaveRequestStartDateChanged event,
    Emitter<LeaveRequestState> emit,
  ) {
    final adjustedEnd =
        state.endDate.isNotEmpty && state.endDate.compareTo(event.startDate) < 0
        ? event.startDate
        : state.endDate;
    emit(
      state.copyWith(
        startDate: event.startDate,
        endDate: adjustedEnd,
        submissionStatus: LeaveRequestSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Cập nhật ngày kết thúc nghỉ trên biểu mẫu tạo đơn.
  void _onEndDateChanged(
    LeaveRequestEndDateChanged event,
    Emitter<LeaveRequestState> emit,
  ) {
    emit(
      state.copyWith(
        endDate: event.endDate,
        submissionStatus: LeaveRequestSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Cập nhật lý do xin nghỉ học khi phụ huynh gõ phím.
  void _onReasonChanged(
    LeaveRequestReasonChanged event,
    Emitter<LeaveRequestState> emit,
  ) {
    emit(
      state.copyWith(
        reason: event.reason,
        submissionStatus: LeaveRequestSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Xử lý gửi đơn xin nghỉ mới: kiểm tra đầu vào, chặn gửi trùng và gọi [createLeaveRequestUseCase].
  Future<void> _onSubmitted(
    LeaveRequestSubmitted event,
    Emitter<LeaveRequestState> emit,
  ) async {
    if (state.submissionStatus == LeaveRequestSubmissionStatus.submitting) {
      return;
    }

    final reasonError = Validators.validateLeaveReason(state.reason);
    if (reasonError != null) {
      _emitSubmitFailure(emit, reasonError);
      return;
    }

    if (!SchoolDateUtils.hasAtLeastOneWeekday(state.startDate, state.endDate)) {
      _emitSubmitFailure(
        emit,
        'Khoảng ngày xin nghỉ phải hợp lệ và có ít nhất 1 ngày học từ Thứ Hai đến Thứ Sáu.',
      );
      return;
    }

    final createUseCase = createLeaveRequestUseCase;
    if (createUseCase == null) return;

    emit(
      state.copyWith(
        submissionStatus: LeaveRequestSubmissionStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final created = await createUseCase(
        CreateLeaveRequestParams(
          studentId: event.studentId,
          startDate: state.startDate,
          endDate: state.endDate,
          reason: state.reason.trim(),
        ),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          submissionStatus: LeaveRequestSubmissionStatus.success,
          createdRequest: created,
          requests: [created, ...state.requests],
        ),
      );
    } on AppException catch (error) {
      if (!emit.isDone) _emitSubmitFailure(emit, error.userMessage);
    }
  }

  void _emitSubmitFailure(Emitter<LeaveRequestState> emit, String message) {
    emit(
      state.copyWith(
        submissionStatus: LeaveRequestSubmissionStatus.failure,
        errorMessage: message,
      ),
    );
  }

  Future<void> _fetchLeaveRequests(
    Emitter<LeaveRequestState> emit,
    String? studentId,
    String? statusFilter,
  ) async {
    final getUseCase = getLeaveRequestsUseCase;
    if (getUseCase == null) return;

    final currentGen = ++_requestGeneration;
    emit(
      state.copyWith(
        activeStudentId: studentId,
        statusFilter: statusFilter,
        clearStatusFilter: statusFilter == null,
        requests: const [],
        loadStatus: LeaveRequestLoadStatus.loading,
        requestGeneration: currentGen,
        clearError: true,
      ),
    );

    try {
      final allRequests = await getUseCase(status: statusFilter);
      if (emit.isDone || currentGen != _requestGeneration) return;

      final filtered = (studentId != null && studentId.isNotEmpty)
          ? allRequests.where((item) => item.studentId == studentId).toList()
          : allRequests;

      emit(
        state.copyWith(
          requests: filtered,
          loadStatus: filtered.isEmpty
              ? LeaveRequestLoadStatus.empty
              : LeaveRequestLoadStatus.success,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: LeaveRequestLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }
}
