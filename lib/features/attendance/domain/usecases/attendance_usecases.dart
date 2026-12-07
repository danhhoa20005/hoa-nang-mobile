import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/attendance_entities.dart';
import '../repositories/attendance_repository.dart';

class GetStudentAttendance {
  const GetStudentAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<AttendanceRecord>>> call(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  }) async {
    final result = await _repository.getStudentAttendance(
      studentId,
      startDateKey: startDateKey,
      endDateKey: endDateKey,
      cancellation: cancellation,
    );
    // NOTE: sắp xếp mới nhất trước theo dateKey để UI không phụ thuộc thứ tự server.
    return result.map((list) => [...list]..sort((a, b) => b.dateKey.compareTo(a.dateKey)));
  }
}

class GetClassAttendance {
  const GetClassAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<Result<List<AttendanceRecord>>> call(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) => _repository.getClassAttendance(classroomId, dateKey: dateKey, cancellation: cancellation);
}

/// Lưu điểm danh theo diff: bulk cho dòng tạo mới, PUT TUẦN TỰ cho dòng cập nhật.
///
/// SECURITY/NOTE: Không retry thao tác ghi; mỗi dòng có kết quả riêng để UI chỉ
/// ra dòng lỗi. Timeout ⇒ [RowSaveStatus.unknown] (chưa rõ), caller phải tải lại
/// từ server trước khi cho phép gửi lại. Không có optimistic update.
class SaveClassAttendance {
  const SaveClassAttendance(this._repository);

  final AttendanceRepository _repository;

  Future<AttendanceSaveOutcome> call({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
  }) async {
    final results = <RowSaveResult>[];
    final creates = changes.where((c) => c.isCreate).toList(growable: false);
    final updates = changes.where((c) => !c.isCreate).toList(growable: false);
    Failure? abortFailure;

    if (creates.isNotEmpty) {
      final createdRows = await _create(classroomId, dateKey, creates);
      results.addAll(createdRows);
      final firstCreateFailure = createdRows.firstOrNull?.failure;
      if (firstCreateFailure != null && _shouldAbortRemainingWrites(firstCreateFailure)) {
        abortFailure = firstCreateFailure;
      }
    }

    for (var i = 0; i < updates.length; i++) {
      final change = updates[i];
      if (abortFailure != null) {
        results.add(RowSaveResult(studentId: change.studentId, status: RowSaveStatus.failed, failure: abortFailure));
        continue;
      }
      final result = await _repository.update(change.recordId!, status: change.status, note: change.note);
      result.fold((f) {
        results.add(RowSaveResult(studentId: change.studentId, status: _failedStatus(f), failure: f));
        if (_shouldAbortRemainingWrites(f)) abortFailure = f;
      }, (_) => results.add(RowSaveResult(studentId: change.studentId, status: RowSaveStatus.saved)));
    }
    return AttendanceSaveOutcome(results);
  }

  static bool _shouldAbortRemainingWrites(Failure f) =>
      f is TimeoutFailure ||
      f is NetworkFailure ||
      f is MaintenanceFailure ||
      f is CancelledFailure ||
      f.isSessionInvalidated;

  Future<List<RowSaveResult>> _create(String classroomId, String dateKey, List<AttendanceChange> creates) async {
    final result = await _repository.createBulk(classroomId: classroomId, dateKey: dateKey, changes: creates);
    return result.fold(
      (f) => [for (final c in creates) RowSaveResult(studentId: c.studentId, status: _failedStatus(f), failure: f)],
      (created) {
        final createdIds = created.map((r) => r.studentId).toSet();
        return [
          for (final c in creates)
            RowSaveResult(
              studentId: c.studentId,
              status: createdIds.contains(c.studentId) ? RowSaveStatus.saved : RowSaveStatus.alreadyExists,
            ),
        ];
      },
    );
  }

  static RowSaveStatus _failedStatus(Failure f) =>
      (f is TimeoutFailure || f is NetworkFailure) ? RowSaveStatus.unknown : RowSaveStatus.failed;
}
