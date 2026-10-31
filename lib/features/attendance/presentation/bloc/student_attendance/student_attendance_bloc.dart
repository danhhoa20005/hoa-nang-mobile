import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../domain/usecases/get_student_attendance_usecase.dart';
import 'student_attendance_event.dart';
import 'student_attendance_state.dart';

/// Bloc quản lý lịch sử điểm danh của một học sinh dành cho Phụ huynh và Giáo viên.
///
/// Áp dụng cơ chế `_requestGeneration` theo quy tắc `R06` để xóa ngay dữ liệu cũ
/// và bỏ qua phản hồi trễ khi người dùng đổi học sinh hoặc đổi khoảng ngày lọc.
class StudentAttendanceBloc
    extends Bloc<StudentAttendanceEvent, StudentAttendanceState> {
  StudentAttendanceBloc({required this.getStudentAttendanceUseCase})
    : super(const StudentAttendanceState()) {
    on<StudentAttendanceStarted>(_onStarted);
    on<StudentAttendanceDateRangeChanged>(_onDateRangeChanged);
    on<StudentAttendanceRefreshed>(_onRefreshed);
  }

  final GetStudentAttendanceUseCase getStudentAttendanceUseCase;
  int _requestGeneration = 0;

  /// Xử lý sự kiện khởi tạo hoặc đổi học sinh:
  /// 1. Xóa ngay danh sách điểm danh cũ để tránh hiển thị nhầm giữa các con.
  /// 2. Tăng `_requestGeneration` và phát trạng thái `loading`.
  /// 3. Gọi [getStudentAttendanceUseCase] và cập nhật `success` / `empty` / `failure`.
  Future<void> _onStarted(
    StudentAttendanceStarted event,
    Emitter<StudentAttendanceState> emit,
  ) async {
    await _fetchAttendance(
      emit: emit,
      studentId: event.studentId,
      startDate: event.startDate ?? state.startDate,
      endDate: event.endDate ?? state.endDate,
    );
  }

  /// Xử lý sự kiện đổi khoảng ngày lọc (`startDate`, `endDate`):
  /// Kiểm tra hợp lệ cơ bản trước khi tải lại lịch sử điểm danh của học sinh hiện tại.
  Future<void> _onDateRangeChanged(
    StudentAttendanceDateRangeChanged event,
    Emitter<StudentAttendanceState> emit,
  ) async {
    if (state.activeStudentId.isEmpty) return;
    await _fetchAttendance(
      emit: emit,
      studentId: state.activeStudentId,
      startDate: event.startDate,
      endDate: event.endDate,
    );
  }

  /// Xử lý sự kiện làm mới danh sách điểm danh với cùng bộ lọc hiện tại.
  Future<void> _onRefreshed(
    StudentAttendanceRefreshed event,
    Emitter<StudentAttendanceState> emit,
  ) async {
    if (state.activeStudentId.isEmpty) return;
    await _fetchAttendance(
      emit: emit,
      studentId: state.activeStudentId,
      startDate: state.startDate,
      endDate: state.endDate,
    );
  }

  /// Hàm nội bộ thực thi truy vấn lịch sử điểm danh có bảo vệ chống ghi đè bằng `_requestGeneration`.
  Future<void> _fetchAttendance({
    required Emitter<StudentAttendanceState> emit,
    required String studentId,
    required String? startDate,
    required String? endDate,
  }) async {
    final currentGeneration = ++_requestGeneration;

    emit(
      StudentAttendanceState(
        activeStudentId: studentId,
        startDate: startDate,
        endDate: endDate,
        records: const [],
        status: StudentAttendanceLoadStatus.loading,
        requestGeneration: currentGeneration,
      ),
    );

    try {
      final records = await getStudentAttendanceUseCase(
        GetStudentAttendanceParams(
          studentId: studentId,
          startDate: startDate,
          endDate: endDate,
        ),
      );
      if (emit.isDone || currentGeneration != _requestGeneration) return;

      emit(
        state.copyWith(
          records: records,
          status: records.isEmpty
              ? StudentAttendanceLoadStatus.empty
              : StudentAttendanceLoadStatus.success,
          clearError: true,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGeneration != _requestGeneration) return;
      emit(
        state.copyWith(
          status: StudentAttendanceLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }
}
