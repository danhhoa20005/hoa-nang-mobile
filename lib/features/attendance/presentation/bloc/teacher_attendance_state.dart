part of 'teacher_attendance_bloc.dart';

final class TeacherAttendanceState extends Equatable {
  const TeacherAttendanceState({
    this.classroomId,
    this.dateKey,
    this.status = LoadStatus.initial,
    this.rows = const [],
    this.failure,
    this.lastUpdated,
    this.submitStatus = SubmitStatus.idle,
    this.rowResults = const {},
    this.outcome,
    this.submitSeq = 0,
  });

  final String? classroomId;

  /// Ngày đang điểm danh `YYYY-MM-DD`.
  final String? dateKey;
  final LoadStatus status;
  final List<AttendanceRow> rows;

  /// Lỗi tải (hoặc lỗi tải lại sau khi lưu) — hiện SnackBar khi đã có dữ liệu.
  final Failure? failure;
  final DateTime? lastUpdated;
  final SubmitStatus submitStatus;

  /// Kết quả lỗi theo học sinh của lần lưu gần nhất (chỉ dòng không thành công).
  final Map<String, RowSaveResult> rowResults;
  final AttendanceSaveOutcome? outcome;

  /// Tăng mỗi lần lưu xong để listener phát hiện kết quả mới.
  final int submitSeq;

  /// Kết quả của lần lưu gần nhất (đồng danh thuận tiện cho kiểm tra trạng thái unknown-write).
  AttendanceSaveOutcome? get lastOutcome => outcome;

  bool get isSubmitting => submitStatus == SubmitStatus.submitting;
  bool get isDirty => rows.any((r) => r.isDirty);
  int get dirtyCount => rows.where((r) => r.isDirty).length;
  int get unmarkedCount => rows.where((r) => r.draftStatus == null).length;
  List<AttendanceChange> get pendingChanges => rows.map((r) => r.toChange()).whereType<AttendanceChange>().toList();

  bool isScope(String classroomId, String dateKey) => this.classroomId == classroomId && this.dateKey == dateKey;

  TeacherAttendanceState updateRow(String studentId, AttendanceRow Function(AttendanceRow) update) {
    final nextResults = rowResults.containsKey(studentId)
        ? (Map<String, RowSaveResult>.of(rowResults)..remove(studentId))
        : rowResults;
    return copyWith(rows: [for (final r in rows) r.studentId == studentId ? update(r) : r], rowResults: nextResults);
  }

  TeacherAttendanceState copyWith({
    LoadStatus? status,
    List<AttendanceRow>? rows,
    Failure? failure,
    DateTime? lastUpdated,
    SubmitStatus? submitStatus,
    Map<String, RowSaveResult>? rowResults,
    AttendanceSaveOutcome? outcome,
    bool clearOutcome = false,
    int? submitSeq,
  }) {
    return TeacherAttendanceState(
      classroomId: classroomId,
      dateKey: dateKey,
      status: status ?? this.status,
      rows: rows ?? this.rows,
      failure: failure,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      submitStatus: submitStatus ?? this.submitStatus,
      rowResults: rowResults ?? this.rowResults,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
      submitSeq: submitSeq ?? this.submitSeq,
    );
  }

  @override
  List<Object?> get props => [
    classroomId,
    dateKey,
    status,
    rows,
    failure,
    lastUpdated,
    submitStatus,
    rowResults,
    outcome,
    submitSeq,
  ];
}
