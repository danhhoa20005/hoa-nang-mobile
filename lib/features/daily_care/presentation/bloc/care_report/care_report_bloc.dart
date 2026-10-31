import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/core/utils/school_date_utils.dart';
import '../../../domain/entities/class_care_report.dart';
import '../../../domain/entities/student_daily_report.dart';
import '../../../domain/usecases/get_class_care_reports_usecase.dart';
import '../../../domain/usecases/get_student_daily_reports_usecase.dart';
import '../../../domain/usecases/save_class_care_report_usecase.dart';
import '../../../domain/usecases/save_student_daily_report_usecase.dart';
import 'care_report_event.dart';
import 'care_report_state.dart';

/// Bloc quản lý trạng thái Sổ chăm sóc cá nhân và Sổ chăm sóc lớp học.
///
/// Áp dụng mẫu `requestGeneration` (R06) để xóa dữ liệu cũ ngay khi đổi học sinh
/// hoặc đổi lớp và loại bỏ kết quả của truy vấn cũ trả về muộn.
class CareReportBloc extends Bloc<CareReportEvent, CareReportState> {
  CareReportBloc({
    this.getStudentDailyReportsUseCase,
    this.getClassCareReportsUseCase,
    this.saveStudentDailyReportUseCase,
    this.saveClassCareReportUseCase,
    String? initialStudentId,
    String? initialClassroomId,
  }) : super(
         CareReportState(
           activeStudentId: initialStudentId,
           activeClassroomId: initialClassroomId,
           reportDate: SchoolDateUtils.todayWorkDateKey(),
         ),
       ) {
    on<CareReportsRequested>(_onReportsRequested);
    on<CareReportFieldChanged>(_onFieldChanged);
    on<CareReportPrivateNoteUpserted>(_onPrivateNoteUpserted);
    on<CareReportPrivateNoteRemoved>(_onPrivateNoteRemoved);
    on<CareReportSubmitted>(_onSubmitted);
  }

  final GetStudentDailyReportsUseCase? getStudentDailyReportsUseCase;
  final GetClassCareReportsUseCase? getClassCareReportsUseCase;
  final SaveStudentDailyReportUseCase? saveStudentDailyReportUseCase;
  final SaveClassCareReportUseCase? saveClassCareReportUseCase;
  int _requestGeneration = 0;

  /// Xử lý nạp danh sách sổ chăm sóc cá nhân và sổ chăm sóc lớp:
  /// tăng `_requestGeneration`, xóa dữ liệu cũ, gọi UseCase và chống ghi đè kết quả muộn.
  Future<void> _onReportsRequested(
    CareReportsRequested event,
    Emitter<CareReportState> emit,
  ) async {
    final nextStudentId = (event.studentId ?? state.activeStudentId)?.trim();
    final nextClassId = (event.classroomId ?? state.activeClassroomId)?.trim();
    final currentGen = ++_requestGeneration;

    emit(
      state.copyWith(
        loadStatus: CareReportLoadStatus.loading,
        activeStudentId: nextStudentId,
        activeClassroomId: nextClassId,
        requestGeneration: currentGen,
        studentReports: const [],
        classReports: const [],
        clearError: true,
      ),
    );

    try {
      final hasStudent = nextStudentId != null && nextStudentId.isNotEmpty;
      final studentList = hasStudent && getStudentDailyReportsUseCase != null
          ? await getStudentDailyReportsUseCase!(nextStudentId)
          : const <StudentDailyReport>[];
      final shouldLoadClass =
          (nextClassId != null && nextClassId.isNotEmpty) || !hasStudent;
      final classList = shouldLoadClass && getClassCareReportsUseCase != null
          ? await getClassCareReportsUseCase!(classroomId: nextClassId)
          : const <ClassCareReport>[];

      if (emit.isDone || currentGen != _requestGeneration) return;
      final status = (studentList.isEmpty && classList.isEmpty)
          ? CareReportLoadStatus.empty
          : CareReportLoadStatus.success;
      emit(
        state.copyWith(
          loadStatus: status,
          studentReports: studentList,
          classReports: classList,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || currentGen != _requestGeneration) return;
      emit(
        state.copyWith(
          loadStatus: CareReportLoadStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Đồng bộ phạm vi và nội dung các ô nhập liệu vào trạng thái bản nháp, xóa lỗi cũ.
  void _onFieldChanged(
    CareReportFieldChanged event,
    Emitter<CareReportState> emit,
  ) {
    emit(
      state.copyWith(
        activeStudentId: event.studentId,
        activeClassroomId: event.classroomId,
        reportDate: event.reportDate,
        activities: event.activities,
        meals: event.meals,
        sleep: event.sleep,
        health: event.health,
        submissionStatus: CareReportSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Thêm mới hoặc cập nhật ghi chú riêng của một học sinh trong sổ chăm sóc lớp.
  void _onPrivateNoteUpserted(
    CareReportPrivateNoteUpserted event,
    Emitter<CareReportState> emit,
  ) {
    final id = event.studentId.trim();
    final note = event.note.trim();
    if (id.isEmpty || note.isEmpty) return;
    final updated = List<StudentPrivateNote>.from(state.studentNotes);
    final idx = updated.indexWhere((item) => item.studentId == id);
    final entry = StudentPrivateNote(
      studentId: id,
      studentName: event.studentName.trim(),
      note: note,
    );
    idx >= 0 ? updated[idx] = entry : updated.add(entry);
    emit(state.copyWith(studentNotes: updated, clearError: true));
  }

  /// Xóa một ghi chú riêng của học sinh khỏi danh sách bản nháp sổ lớp.
  void _onPrivateNoteRemoved(
    CareReportPrivateNoteRemoved event,
    Emitter<CareReportState> emit,
  ) {
    final notes = state.studentNotes
        .where((e) => e.studentId != event.studentId)
        .toList();
    emit(state.copyWith(studentNotes: notes));
  }

  /// Xử lý gửi biểu mẫu lưu sổ chăm sóc: chặn gửi trùng, kiểm tra ngày không ở tương lai,
  /// gọi UseCase lưu sổ cá nhân hoặc sổ lớp và xử lý ngoại lệ [AppException].
  Future<void> _onSubmitted(
    CareReportSubmitted event,
    Emitter<CareReportState> emit,
  ) async {
    if (state.submissionStatus == CareReportSubmissionStatus.submitting) return;
    final dateKey = state.reportDate.trim();
    final isFuture = dateKey.compareTo(SchoolDateUtils.todayWorkDateKey()) > 0;
    if (!state.canSubmit || isFuture) {
      return _failSubmit(
        emit,
        !state.canSubmit
            ? 'Vui lòng nhập đầy đủ hoạt động, ăn, ngủ và sức khỏe.'
            : 'Không được ghi sổ chăm sóc cho ngày trong tương lai.',
      );
    }

    const busy = CareReportSubmissionStatus.submitting;
    emit(state.copyWith(submissionStatus: busy, clearError: true));
    try {
      final nextState = await _persistReport(dateKey);
      if (!emit.isDone) emit(nextState);
    } on AppException catch (error) {
      if (!emit.isDone) _failSubmit(emit, error.userMessage);
    }
  }

  void _failSubmit(Emitter<CareReportState> emit, String msg) {
    const fail = CareReportSubmissionStatus.failure;
    emit(state.copyWith(submissionStatus: fail, errorMessage: msg));
  }

  Future<CareReportState> _persistReport(String dateKey) async {
    const ok = CareReportSubmissionStatus.success;
    if (state.isPersonalMode && saveStudentDailyReportUseCase != null) {
      final p = SaveStudentDailyReportParams(
        studentId: state.activeStudentId!.trim(),
        reportDate: dateKey,
        activities: state.activities.trim(),
        meals: state.meals.trim(),
        sleep: state.sleep.trim(),
        health: state.health.trim(),
      );
      final saved = await saveStudentDailyReportUseCase!(p);
      return state.copyWith(
        submissionStatus: ok,
        studentReports: [saved, ...state.studentReports],
      );
    }
    final p = SaveClassCareReportParams(
      classroomId: (state.activeClassroomId ?? '').trim(),
      reportDate: dateKey,
      activities: state.activities.trim(),
      meals: state.meals.trim(),
      sleep: state.sleep.trim(),
      health: state.health.trim(),
      studentNotes: state.studentNotes,
    );
    final saved = await saveClassCareReportUseCase!(p);
    return state.copyWith(
      submissionStatus: ok,
      classReports: [saved, ...state.classReports],
    );
  }
}
