import '../../domain/entities/attendance_draft_item.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/entities/student_leave_request.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_remote_data_source.dart';
import '../models/bulk_attendance_request_model.dart';
import '../models/create_leave_request_model.dart';

/// Triển khai [AttendanceRepository] kết nối tầng `domain` với [AttendanceRemoteDataSource].
class AttendanceRepositoryImpl implements AttendanceRepository {
  const AttendanceRepositoryImpl({required this.remoteDataSource});

  final AttendanceRemoteDataSource remoteDataSource;

  @override
  Future<List<AttendanceRecord>> getStudentAttendance({
    required String studentId,
    String? startDate,
    String? endDate,
  }) async {
    final models = await remoteDataSource.getStudentAttendance(
      studentId: studentId,
      startDate: startDate,
      endDate: endDate,
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<AttendanceRecord>> getClassAttendance({
    required String classroomId,
    String? date,
  }) async {
    final models = await remoteDataSource.getClassAttendance(
      classroomId: classroomId,
      date: date,
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<AttendanceRecord>> submitBulkAttendance({
    required String classroomId,
    required String attendDate,
    required List<AttendanceDraftItem> items,
  }) async {
    final models = await remoteDataSource.submitBulkAttendance(
      BulkAttendanceRequestModel(
        classroomId: classroomId,
        attendDate: attendDate,
        items: items,
      ),
    );
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<AttendanceRecord> updateAttendanceRecord({
    required String recordId,
    required String status,
    String? note,
  }) async {
    final model = await remoteDataSource.updateAttendanceRecord(
      recordId: recordId,
      status: status,
      note: note,
    );
    return model.toEntity();
  }

  @override
  Future<List<StudentLeaveRequest>> getLeaveRequests({String? status}) async {
    final models = await remoteDataSource.getLeaveRequests(status: status);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<StudentLeaveRequest> createLeaveRequest({
    required String studentId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    final model = await remoteDataSource.createLeaveRequest(
      CreateLeaveRequestModel(
        studentId: studentId,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
      ),
    );
    return model.toEntity();
  }
}
