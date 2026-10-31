import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/entities/attendance_draft_item.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/entities/attendance_record.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/entities/student_leave_request.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/create_leave_request_usecase.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/get_class_attendance_usecase.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/get_leave_requests_usecase.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/submit_bulk_attendance_usecase.dart';
import 'package:hoa_nang_mobile/features/attendance/domain/usecases/update_attendance_record_usecase.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/class_attendance/class_attendance_bloc.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/class_attendance/class_attendance_event.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/class_attendance/class_attendance_state.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/leave_request/leave_request_bloc.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/leave_request/leave_request_event.dart';
import 'package:hoa_nang_mobile/features/attendance/presentation/bloc/leave_request/leave_request_state.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_summary.dart';

class _FakeAttendanceRepository implements AttendanceRepository {
  AppException? error;

  @override
  Future<List<AttendanceRecord>> getClassAttendance({
    required String classroomId,
    String? date,
  }) async {
    if (error != null) throw error!;
    return const [];
  }

  @override
  Future<List<AttendanceRecord>> submitBulkAttendance({
    required String classroomId,
    required String attendDate,
    required List<AttendanceDraftItem> items,
  }) async {
    if (error != null) throw error!;
    return items
        .map(
          (i) => AttendanceRecord(
            id: 'rec_${i.studentId}',
            studentId: i.studentId,
            studentName: i.studentName,
            classroomId: classroomId,
            className: 'Lớp Mầm 1',
            attendDate: attendDate,
            attendanceDateKey: attendDate,
            status: i.status,
            note: i.note,
          ),
        )
        .toList();
  }

  @override
  Future<AttendanceRecord> updateAttendanceRecord({
    required String recordId,
    required String status,
    String? note,
  }) => throw UnimplementedError();

  @override
  Future<List<AttendanceRecord>> getStudentAttendance({
    required String studentId,
    String? startDate,
    String? endDate,
  }) => throw UnimplementedError();

  @override
  Future<List<StudentLeaveRequest>> getLeaveRequests({String? status}) async =>
      const [];

  @override
  Future<StudentLeaveRequest> createLeaveRequest({
    required String studentId,
    required String startDate,
    required String endDate,
    required String reason,
  }) async {
    if (error != null) throw error!;
    return StudentLeaveRequest(
      id: 'lv_01',
      studentId: studentId,
      studentName: 'Bé Nguyễn Minh An',
      classroomId: 'cls_01',
      className: 'Lớp Mầm 1',
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      status: 'pending',
    );
  }
}

void main() {
  const sampleStudent = StudentSummary(
    id: 'st_01',
    studentCode: 'HS-2026-0001',
    fullName: 'Bé Nguyễn Minh An',
    birthDate: '2022-05-12',
    gender: 'female',
    classroomId: 'cls_01',
    className: 'Mầm 1',
    status: 'enrolled',
  );

  group('LeaveRequestBloc (M2-04)', () {
    late _FakeAttendanceRepository repo;

    setUp(() {
      repo = _FakeAttendanceRepository();
    });

    blocTest<LeaveRequestBloc, LeaveRequestState>(
      'chặn gửi đơn xin nghỉ nếu chỉ chọn ngày cuối tuần (Thứ Bảy - Chủ Nhật)',
      build: () => LeaveRequestBloc(
        getLeaveRequestsUseCase: GetLeaveRequestsUseCase(repo),
        createLeaveRequestUseCase: CreateLeaveRequestUseCase(repo),
        initialDate: '2026-10-31', // Thứ Bảy
      ),
      act: (b) {
        b.add(const LeaveRequestEndDateChanged('2026-11-01')); // Chủ Nhật
        b.add(const LeaveRequestReasonChanged('Bé bị sốt nhẹ cần nghỉ ở nhà'));
        b.add(const LeaveRequestSubmitted(studentId: 'st_01'));
      },
      verify: (b) {
        expect(b.state.submissionStatus, LeaveRequestSubmissionStatus.failure);
        expect(b.state.errorMessage, contains('Thứ Hai đến Thứ Sáu'));
      },
    );
  });

  group('ClassAttendanceBloc (M3-03, M3-07)', () {
    late _FakeAttendanceRepository repo;

    setUp(() {
      repo = _FakeAttendanceRepository();
    });

    blocTest<ClassAttendanceBloc, ClassAttendanceState>(
      'gửi điểm danh hàng loạt thành công và cập nhật existingRecordId',
      build: () => ClassAttendanceBloc(
        getClassAttendanceUseCase: GetClassAttendanceUseCase(repo),
        submitBulkAttendanceUseCase: SubmitBulkAttendanceUseCase(repo),
        updateAttendanceRecordUseCase: UpdateAttendanceRecordUseCase(repo),
      ),
      act: (b) async {
        b.add(
          const ClassAttendanceStarted(
            classroomId: 'cls_01',
            date: '2026-10-29',
            roster: [sampleStudent],
          ),
        );
        await Future<void>.delayed(Duration.zero);
        b.add(const ClassAttendanceSubmitted());
      },
      verify: (b) {
        expect(
          b.state.submissionStatus,
          ClassAttendanceSubmissionStatus.success,
        );
        expect(b.state.items.first.existingRecordId, 'rec_st_01');
      },
    );
  });
}
