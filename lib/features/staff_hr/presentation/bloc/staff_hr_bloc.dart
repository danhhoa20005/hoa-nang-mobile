import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../domain/usecases/create_staff_leave_request_usecase.dart';
import '../../domain/usecases/get_my_payroll_usecase.dart';
import '../../domain/usecases/get_my_staff_leave_requests_usecase.dart';
import 'staff_hr_event.dart';
import 'staff_hr_state.dart';

/// Bloc quản lý nghiệp vụ Nhân sự Cá nhân: Đơn nghỉ phép & Phiếu lương (`P3-02`).
class StaffHrBloc extends Bloc<StaffHrEvent, StaffHrState> {
  StaffHrBloc({
    this.getMyLeaveRequestsUseCase,
    this.createLeaveRequestUseCase,
    this.getMyPayrollUseCase,
  }) : super(
         StaffHrState(
           selectedMonth: DateTime.now().month,
           selectedYear: DateTime.now().year,
           draftStartDate: SchoolDateUtils.todayWorkDateKey(),
           draftEndDate: SchoolDateUtils.todayWorkDateKey(),
         ),
       ) {
    on<StaffHrOverviewRequested>(_onOverviewRequested);
    on<StaffLeaveDraftUpdated>(_onLeaveDraftUpdated);
    on<StaffLeaveRequestSubmitted>(_onLeaveRequestSubmitted);
  }

  final GetMyStaffLeaveRequestsUseCase? getMyLeaveRequestsUseCase;
  final CreateStaffLeaveRequestUseCase? createLeaveRequestUseCase;
  final GetMyPayrollUseCase? getMyPayrollUseCase;

  /// Tải hồ sơ nghỉ phép và phiếu lương cá nhân, bảo vệ bằng `requestGeneration`.
  Future<void> _onOverviewRequested(
    StaffHrOverviewRequested event,
    Emitter<StaffHrState> emit,
  ) async {
    final leaveUseCase = getMyLeaveRequestsUseCase;
    if (leaveUseCase == null) return;

    final month = event.month ?? state.selectedMonth;
    final year = event.year ?? state.selectedYear;
    final nextGen = state.requestGeneration + 1;

    emit(
      state.copyWith(
        status: StaffHrStatus.loading,
        selectedMonth: month,
        selectedYear: year,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final overview = await leaveUseCase();
      if (emit.isDone || state.requestGeneration != nextGen) return;

      final payrollUseCase = getMyPayrollUseCase;
      final payroll = payrollUseCase != null
          ? await payrollUseCase(month: month, year: year)
          : null;
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: StaffHrStatus.success,
          employee: overview.employee,
          leaveRequests: overview.requests,
          payroll: payroll,
          clearPayroll: payroll == null,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: StaffHrStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Cập nhật loại nghỉ hoặc ngày bắt đầu/kết thúc trên biểu mẫu tạo đơn.
  void _onLeaveDraftUpdated(
    StaffLeaveDraftUpdated event,
    Emitter<StaffHrState> emit,
  ) {
    emit(
      state.copyWith(
        draftLeaveType: event.leaveType,
        draftStartDate: event.startDate,
        draftEndDate: event.endDate,
        clearError: true,
      ),
    );
  }

  /// Kiểm tra hợp lệ và gửi đơn xin nghỉ phép nhân sự.
  Future<void> _onLeaveRequestSubmitted(
    StaffLeaveRequestSubmitted event,
    Emitter<StaffHrState> emit,
  ) async {
    final useCase = createLeaveRequestUseCase;
    if (useCase == null || state.isSubmitting) return;

    final cleanReason = event.reason.trim();
    if (cleanReason.length < 5 || cleanReason.length > 500) {
      emit(
        state.copyWith(
          errorMessage: 'Lý do xin nghỉ phép cần từ 5 đến 500 ký tự.',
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
        CreateStaffLeaveParams(
          employeeId: event.employeeId,
          leaveType: state.draftLeaveType,
          startDate: state.draftStartDate,
          endDate: state.draftEndDate,
          reason: cleanReason,
        ),
      );
      if (emit.isDone) return;

      emit(
        state.copyWith(
          status: StaffHrStatus.success,
          leaveRequests: [created, ...state.leaveRequests],
          isSubmitting: false,
          actionMessage: 'Đã gửi đơn xin nghỉ phép chờ Ban giám hiệu duyệt.',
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
