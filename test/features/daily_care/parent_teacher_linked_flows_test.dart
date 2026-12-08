import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/shell/session_scope.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/shell/unread_badges_bloc.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcements_page.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/parent_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/parent_leave_requests_page.dart';
import 'package:school_mobile/features/leave_requests/presentation/pages/teacher_leave_requests_page.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/pages/teacher_home_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

const String _kDateKey = '2026-12-04'; // Thứ Sáu (ngày học hợp lệ theo giờ trường Asia/Ho_Chi_Minh).
final DateTime _kSchoolMorningUtc = DateTime.utc(2026, 12, 4, 0, 45); // 07:45 ICT.

const Tenant _kTenantA = Tenant(
  id: 'tn-a',
  code: 'HOANANG-A',
  name: 'Mầm non Hoa Nắng Cơ Sở A',
  status: 'active',
  moduleGateConfigured: true,
  enabledModules: [
    TenantModules.students,
    TenantModules.classrooms,
    TenantModules.attendance,
    TenantModules.dailyCare,
    TenantModules.pickups,
    TenantModules.nutrition,
    TenantModules.finance,
    TenantModules.reports,
    TenantModules.notifications,
    TenantModules.chat,
  ],
);

const Tenant _kTenantB = Tenant(
  id: 'tn-b',
  code: 'HOANANG-B',
  name: 'Mầm non Hoa Nắng Cơ Sở B',
  status: 'active',
  moduleGateConfigured: true,
  enabledModules: [
    TenantModules.students,
    TenantModules.classrooms,
    TenantModules.attendance,
    TenantModules.dailyCare,
    TenantModules.pickups,
    TenantModules.nutrition,
    TenantModules.finance,
    TenantModules.reports,
    TenantModules.notifications,
    TenantModules.chat,
  ],
);

class _Actor {
  const _Actor({
    required this.userId,
    required this.fullName,
    required this.role,
    required this.tenantId,
    this.linkedStudentIds = const [],
    this.assignedClassroomIds = const [],
    this.requestTenantHeaderId,
  });

  final String userId;
  final String fullName;
  final UserRole role;
  final String tenantId;
  final List<String> linkedStudentIds;
  final List<String> assignedClassroomIds;

  /// Cho phép mô phỏng lệch header/token trường để kiểm chứng `403 TENANT_MISMATCH`.
  final String? requestTenantHeaderId;
}

class _StoredOtpChallenge {
  const _StoredOtpChallenge({
    required this.challengeId,
    required this.tenantId,
    required this.studentId,
    required this.otpCode,
    required this.params,
    required this.expiresAt,
  });

  final String challengeId;
  final String tenantId;
  final String studentId;
  final String otpCode;
  final RequestPickupOtpParams params;
  final DateTime expiresAt;
}

class _TenantBucket {
  final Map<String, Classroom> classrooms = {};
  final Map<String, StudentDetail> students = {};
  final List<AttendanceRecord> attendance = [];
  final List<ClassCareReport> classCareReports = [];
  final Map<String, List<StudentDailyReport>> personalDailyReports = {};
  final List<LeaveRequest> leaveRequests = [];
  final List<PickupRecord> pickups = [];
  final Map<String, _StoredOtpChallenge> otpChallenges = {};
  final List<Announcement> announcements = [];
  final Map<String, int> unreadNotificationsByUser = {};
  final Map<String, int> unreadChatByUser = {};
}

/// Máy chủ giả lập trong bộ nhớ dùng chung giữa hai vai trò Phụ huynh <-> Giáo viên.
///
/// Áp đặt kiểm tra tenant, quyền theo vai trò, liên kết con/lớp (BOLA/IDOR), cổng `Completer`
/// cho các thao tác đang bay (in-flight) và tiêm lỗi mạng/timeout/xung đột tất định.
class _InMemorySchoolServer {
  _InMemorySchoolServer({DateTime Function()? clock}) : _clock = clock ?? (() => _kSchoolMorningUtc) {
    _seedDefaults();
  }

  final DateTime Function() _clock;
  final Map<String, _TenantBucket> _buckets = {'tn-a': _TenantBucket(), 'tn-b': _TenantBucket()};
  int _seq = 100;

  /// Bộ đếm số lần gọi API để xác minh ngắt gọi khi module bị tắt (`E2E-11`).
  final Map<String, int> endpointCalls = {};

  /// Cổng `Completer` tùy chọn cho các kịch bản đua (race) / chờ xác nhận từ máy chủ.
  Future<void> Function(_Actor actor, ConfirmPickupParams params)? beforeConfirmPickup;
  Future<Result<List<StudentSummary>>> Function(_Actor actor, Cancellation? cancellation)? overrideGetMyChildren;
  Result<List<AttendanceRecord>> Function(
    _Actor actor,
    String classroomId,
    String dateKey,
    List<AttendanceChange> changes,
  )?
  overrideCreateBulkAttendance;
  Result<String?> Function(_Actor actor, CareReportDraft draft)? overrideSaveClassCareReport;

  String nextId(String prefix) => '$prefix-${++_seq}';

  void bumpCall(String endpoint) {
    endpointCalls[endpoint] = (endpointCalls[endpoint] ?? 0) + 1;
  }

  int callCount(String endpoint) => endpointCalls[endpoint] ?? 0;

  _TenantBucket bucketOf(String tenantId) => _buckets[tenantId]!;

  void _seedDefaults() {
    final a = _buckets['tn-a']!;
    a.classrooms['cls-3c'] = const Classroom(id: 'cls-3c', name: 'MGB3C', studentCount: 2);
    a.classrooms['cls-4a'] = const Classroom(id: 'cls-4a', name: 'MGN4A', studentCount: 1);

    a.students['child-a'] = const StudentDetail(
      summary: StudentSummary(
        id: 'child-a',
        fullName: 'Nguyễn Minh Anh',
        studentCode: 'HN-A01',
        classroomId: 'cls-3c',
        className: 'MGB3C',
      ),
      authorizedPickers: [
        AuthorizedPicker(
          id: 'pk-a1',
          fullName: 'Ông Ngoại Trần Văn Bình',
          phone: '0901234567',
          relationship: 'Ông ngoại',
          hasIdentityCard: true,
          vehicleType: 'Xe máy',
          vehiclePlate: '29A1-12345',
        ),
      ],
    );
    a.students['child-b'] = const StudentDetail(
      summary: StudentSummary(
        id: 'child-b',
        fullName: 'Trần Bảo An',
        studentCode: 'HN-A02',
        classroomId: 'cls-3c',
        className: 'MGB3C',
      ),
      authorizedPickers: [
        AuthorizedPicker(
          id: 'pk-b1',
          fullName: 'Bà Nội Lê Thị Hoa',
          phone: '0909888777',
          relationship: 'Bà nội',
          hasIdentityCard: true,
        ),
      ],
    );
    a.students['child-c'] = const StudentDetail(
      summary: StudentSummary(
        id: 'child-c',
        fullName: 'Lê Gia Huy',
        studentCode: 'HN-A03',
        classroomId: 'cls-4a',
        className: 'MGN4A',
      ),
    );
    a.unreadNotificationsByUser['u-pa'] = 0;
    a.unreadNotificationsByUser['u-pb'] = 0;
    a.unreadNotificationsByUser['u-pc'] = 0;

    final b = _buckets['tn-b']!;
    b.classrooms['cls-b1'] = const Classroom(id: 'cls-b1', name: 'Lớp Chồi B1', studentCount: 1);
    b.students['child-tnb-1'] = const StudentDetail(
      summary: StudentSummary(
        id: 'child-tnb-1',
        fullName: 'Phạm Khánh Ngân',
        studentCode: 'HN-B01',
        classroomId: 'cls-b1',
        className: 'Lớp Chồi B1',
      ),
    );
    b.unreadNotificationsByUser['u-parent-b'] = 1;
  }

  Failure? guardTenant(_Actor actor) {
    if (actor.requestTenantHeaderId != null && actor.requestTenantHeaderId != actor.tenantId) {
      return const ForbiddenFailure(
        code: 'TENANT_MISMATCH',
        message: 'Phiên đăng nhập không khớp mã trường đang truy cập',
      );
    }
    if (!_buckets.containsKey(actor.tenantId)) {
      return const ForbiddenFailure(code: 'TENANT_MISMATCH');
    }
    return null;
  }

  Failure? guardStudentRead(_Actor actor, String studentId, {bool notFoundAcrossTenant = true}) {
    final tf = guardTenant(actor);
    if (tf != null) return tf;
    final b = bucketOf(actor.tenantId);
    final detail = b.students[studentId];
    if (detail == null) {
      return notFoundAcrossTenant
          ? const NotFoundFailure(code: 'STUDENT_NOT_FOUND', message: 'Không tìm thấy học sinh trong trường')
          : const ForbiddenFailure(code: 'TENANT_MISMATCH');
    }
    if (actor.role == UserRole.parent && !actor.linkedStudentIds.contains(studentId)) {
      return const ForbiddenFailure(code: 'FORBIDDEN_STUDENT_SCOPE', message: 'Không có quyền truy cập hồ sơ bé khác');
    }
    if (actor.role == UserRole.teacher && !actor.assignedClassroomIds.contains(detail.summary.classroomId)) {
      return const ForbiddenFailure(code: 'FORBIDDEN_CLASS_SCOPE', message: 'Học sinh không thuộc lớp phụ trách');
    }
    return null;
  }

  Failure? guardClassAccess(_Actor actor, String classroomId) {
    final tf = guardTenant(actor);
    if (tf != null) return tf;
    final b = bucketOf(actor.tenantId);
    if (!b.classrooms.containsKey(classroomId)) {
      final existsInOtherTenant = _buckets.entries.any(
        (e) => e.key != actor.tenantId && e.value.classrooms.containsKey(classroomId),
      );
      if (existsInOtherTenant) {
        return const ForbiddenFailure(code: 'TENANT_MISMATCH', message: 'Lớp học thuộc trường khác');
      }
      return const NotFoundFailure(code: 'CLASSROOM_NOT_FOUND');
    }
    if (actor.role == UserRole.teacher && !actor.assignedClassroomIds.contains(classroomId)) {
      return const ForbiddenFailure(code: 'FORBIDDEN_CLASS_SCOPE');
    }
    if (actor.role == UserRole.parent) {
      final hasChildInClass = actor.linkedStudentIds.any((sid) => b.students[sid]?.summary.classroomId == classroomId);
      if (!hasChildInClass) {
        return const ForbiddenFailure(code: 'FORBIDDEN_CLASS_SCOPE');
      }
    }
    return null;
  }

  /// Mô phỏng Ban giám hiệu duyệt đơn xin nghỉ trên backend (`E2E-04`).
  void approveLeaveByPrincipal({
    required String tenantId,
    required String leaveId,
    String reviewerName = 'Hiệu trưởng Lê Thu Trang',
    String reviewNote = 'Ban giám hiệu đồng ý đơn xin nghỉ phép',
    bool syncAttendance = false,
  }) {
    final b = bucketOf(tenantId);
    final idx = b.leaveRequests.indexWhere((lr) => lr.id == leaveId);
    if (idx < 0) return;
    final current = b.leaveRequests[idx];
    b.leaveRequests[idx] = LeaveRequest(
      id: current.id,
      studentId: current.studentId,
      studentName: current.studentName,
      classroomId: current.classroomId,
      className: current.className,
      requesterId: current.requesterId,
      requesterName: current.requesterName,
      startDate: current.startDate,
      endDate: current.endDate,
      reason: current.reason,
      status: 'approved',
      reviewerName: reviewerName,
      reviewNote: reviewNote,
      reviewedAt: _clock(),
      createdAt: current.createdAt,
    );
    if (syncAttendance) {
      upsertAttendanceDirect(
        tenantId: tenantId,
        studentId: current.studentId,
        dateKey: current.startDate,
        status: AttendanceStatus.absentPermission,
        note: 'Đồng bộ từ đơn xin nghỉ đã duyệt',
        recordedByName: reviewerName,
      );
    }
  }

  AttendanceRecord upsertAttendanceDirect({
    required String tenantId,
    required String studentId,
    required String dateKey,
    required AttendanceStatus status,
    String note = '',
    String recordedByName = '',
  }) {
    final b = bucketOf(tenantId);
    final student = b.students[studentId]!.summary;
    final idx = b.attendance.indexWhere((r) => r.studentId == studentId && r.dateKey == dateKey);
    final checkIn = (status == AttendanceStatus.present || status == AttendanceStatus.late) ? _clock() : null;
    final record = AttendanceRecord(
      id: idx >= 0 ? b.attendance[idx].id : nextId('att'),
      studentId: studentId,
      studentName: student.fullName,
      dateKey: dateKey,
      rawStatus: status.apiValue,
      checkInTime: checkIn,
      note: note,
      recordedByName: recordedByName,
    );
    if (idx >= 0) {
      b.attendance[idx] = record;
    } else {
      b.attendance.add(record);
    }
    return record;
  }

  ClassCareReport upsertClassCareDirect({
    required String tenantId,
    required CareReportDraft draft,
    String author = '',
  }) {
    final b = bucketOf(tenantId);
    final cls = b.classrooms[draft.classroomId]!;
    final idx = b.classCareReports.indexWhere((r) => r.classroomId == draft.classroomId && r.dateKey == draft.dateKey);
    final enrichedNotes = [
      for (final n in draft.nonEmptyNotes)
        StudentCareNote(
          studentId: n.studentId,
          studentName: b.students[n.studentId]?.summary.fullName ?? '',
          note: n.note,
        ),
    ];
    final report = ClassCareReport(
      id: idx >= 0 ? b.classCareReports[idx].id : nextId('ccr'),
      classroomId: draft.classroomId,
      className: cls.name,
      dateKey: draft.dateKey,
      content: draft.content.trimmed,
      studentNotes: enrichedNotes,
      recordedByName: author,
      sentAt: _clock(),
    );
    if (idx >= 0) {
      b.classCareReports[idx] = report;
    } else {
      b.classCareReports.insert(0, report);
    }
    return report;
  }

  _ServerPortal portalFor(_Actor actor) => _ServerPortal(server: this, actor: actor);
}

class _ServerPortal extends Fake
    implements
        StudentRepository,
        ClassroomRepository,
        AttendanceRepository,
        DailyCareRepository,
        LeaveRequestRepository,
        PickupRepository,
        AnnouncementsRepository,
        NotificationsRepository,
        ChatRepository,
        ParentHomeRepository,
        TeacherHomeRepository {
  _ServerPortal({required this.server, required this.actor});

  final _InMemorySchoolServer server;
  final _Actor actor;

  _TenantBucket get _b => server.bucketOf(actor.tenantId);

  @override
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation}) async {
    server.bumpCall('students.getMyChildren');
    if (server.overrideGetMyChildren != null) {
      return server.overrideGetMyChildren!(actor, cancellation);
    }
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final items = [
      for (final sid in actor.linkedStudentIds)
        if (_b.students[sid] != null) _b.students[sid]!.summary,
    ];
    return Result.success(items);
  }

  @override
  Future<Result<StudentPage>> getClassStudents({
    required String classroomId,
    String search = '',
    int page = 1,
    int limit = 50,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('students.getClassStudents');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final q = search.trim().toLowerCase();
    final items = [
      for (final d in _b.students.values)
        if (d.summary.classroomId == classroomId &&
            (q.isEmpty ||
                d.summary.fullName.toLowerCase().contains(q) ||
                d.summary.studentCode.toLowerCase().contains(q)))
          d.summary,
    ];
    return Result.success(StudentPage(items: items, page: 1, hasMore: false, total: items.length));
  }

  @override
  Future<Result<StudentDetail>> getStudentDetail(String studentId, {Cancellation? cancellation}) async {
    server.bumpCall('students.getStudentDetail');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    return Result.success(_b.students[studentId]!);
  }

  @override
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation}) async {
    server.bumpCall('classrooms.getMyClassrooms');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final items = [
      for (final cid in actor.assignedClassroomIds)
        if (_b.classrooms[cid] != null) _b.classrooms[cid]!,
    ];
    return Result.success(items);
  }

  @override
  Future<Result<List<AttendanceRecord>>> getStudentAttendance(
    String studentId, {
    required String startDateKey,
    required String endDateKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('attendance.getStudentAttendance');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    final list = [
      for (final r in _b.attendance)
        if (r.studentId == studentId && r.dateKey.compareTo(startDateKey) >= 0 && r.dateKey.compareTo(endDateKey) <= 0)
          r,
    ];
    return Result.success(list);
  }

  @override
  Future<Result<List<AttendanceRecord>>> getClassAttendance(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('attendance.getClassAttendance');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final classStudentIds = {
      for (final s in _b.students.values)
        if (s.summary.classroomId == classroomId) s.summary.id,
    };
    final list = [
      for (final r in _b.attendance)
        if (classStudentIds.contains(r.studentId) && r.dateKey == dateKey) r,
    ];
    return Result.success(list);
  }

  @override
  Future<Result<List<AttendanceRecord>>> createBulk({
    required String classroomId,
    required String dateKey,
    required List<AttendanceChange> changes,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('attendance.createBulk');
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    if (server.overrideCreateBulkAttendance != null) {
      return server.overrideCreateBulkAttendance!(actor, classroomId, dateKey, changes);
    }
    final created = <AttendanceRecord>[];
    for (final change in changes) {
      final exists = _b.attendance.any((r) => r.studentId == change.studentId && r.dateKey == dateKey);
      if (exists) continue;
      created.add(
        server.upsertAttendanceDirect(
          tenantId: actor.tenantId,
          studentId: change.studentId,
          dateKey: dateKey,
          status: change.status,
          note: change.note,
          recordedByName: actor.fullName,
        ),
      );
    }
    return Result.success(created);
  }

  @override
  Future<Result<AttendanceRecord>> update(
    String recordId, {
    required AttendanceStatus status,
    required String note,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('attendance.update');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final idx = _b.attendance.indexWhere((r) => r.id == recordId);
    if (idx < 0) return const Result.failure(NotFoundFailure(code: 'ATTENDANCE_NOT_FOUND'));
    final existing = _b.attendance[idx];
    final updated = server.upsertAttendanceDirect(
      tenantId: actor.tenantId,
      studentId: existing.studentId,
      dateKey: existing.dateKey,
      status: status,
      note: note,
      recordedByName: actor.fullName,
    );
    return Result.success(updated);
  }

  @override
  Future<Result<List<ClassCareReport>>> getClassCareReports(String classroomId, {Cancellation? cancellation}) async {
    server.bumpCall('dailyCare.getClassCareReports');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final reports = [
      for (final r in _b.classCareReports)
        if (r.classroomId == classroomId)
          actor.role == UserRole.parent
              ? ClassCareReport(
                  id: r.id,
                  classroomId: r.classroomId,
                  className: r.className,
                  dateKey: r.dateKey,
                  content: r.content,
                  studentNotes: [
                    for (final n in r.studentNotes)
                      if (actor.linkedStudentIds.contains(n.studentId)) n,
                  ],
                  recordedByName: r.recordedByName,
                  sentAt: r.sentAt,
                )
              : r,
    ];
    return Result.success(reports);
  }

  @override
  Future<Result<String?>> saveClassCareReport(CareReportDraft draft) async {
    server.bumpCall('dailyCare.saveClassCareReport');
    final cf = server.guardClassAccess(actor, draft.classroomId);
    if (cf != null) return Result.failure(cf);
    if (server.overrideSaveClassCareReport != null) {
      return server.overrideSaveClassCareReport!(actor, draft);
    }
    server.upsertClassCareDirect(tenantId: actor.tenantId, draft: draft, author: actor.fullName);
    return const Result.success('Đã gửi sổ chăm sóc lớp');
  }

  @override
  Future<Result<List<StudentDailyReport>>> getStudentDailyReports(
    String studentId, {
    Cancellation? cancellation,
  }) async {
    server.bumpCall('dailyCare.getStudentDailyReports');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    return Result.success(List.unmodifiable(_b.personalDailyReports[studentId] ?? const <StudentDailyReport>[]));
  }

  @override
  Future<Result<String?>> saveStudentDailyReport({
    required String studentId,
    required String dateKey,
    required CareContent content,
  }) async {
    server.bumpCall('dailyCare.saveStudentDailyReport');
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    final list = _b.personalDailyReports.putIfAbsent(studentId, () => <StudentDailyReport>[]);
    final idx = list.indexWhere((r) => r.dateKey == dateKey);
    final report = StudentDailyReport(
      id: idx >= 0 ? list[idx].id : server.nextId('sdr'),
      dateKey: dateKey,
      content: content.trimmed,
      recordedByName: actor.fullName,
      sentAt: server._clock(),
    );
    if (idx >= 0) {
      list[idx] = report;
    } else {
      list.insert(0, report);
    }
    return const Result.success('Đã lưu nhật ký riêng của bé');
  }

  @override
  Future<Result<List<LeaveRequest>>> getLeaveRequests({String? status, Cancellation? cancellation}) async {
    server.bumpCall('leave.getLeaveRequests');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final scoped = [
      for (final lr in _b.leaveRequests)
        if ((status == null || lr.status == status) &&
            (actor.role == UserRole.parent
                ? actor.linkedStudentIds.contains(lr.studentId)
                : (actor.role != UserRole.teacher || actor.assignedClassroomIds.contains(lr.classroomId))))
          lr,
    ];
    return Result.success(scoped);
  }

  @override
  Future<Result<LeaveRequest>> submitLeaveRequest(LeaveRequestDraft draft) async {
    server.bumpCall('leave.submitLeaveRequest');
    final sf = server.guardStudentRead(actor, draft.studentId);
    if (sf != null) return Result.failure(sf);
    final student = _b.students[draft.studentId]!.summary;
    String fmtDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final created = LeaveRequest(
      id: server.nextId('lr'),
      studentId: student.id,
      studentName: student.fullName,
      classroomId: student.classroomId,
      className: student.className,
      requesterId: actor.userId,
      requesterName: actor.fullName,
      startDate: fmtDate(draft.startDate),
      endDate: fmtDate(draft.endDate),
      reason: draft.reason.trim(),
      status: 'pending',
      createdAt: server._clock(),
    );
    _b.leaveRequests.insert(0, created);
    return Result.success(created);
  }

  @override
  Future<Result<void>> cancelLeaveRequest(String id) async {
    server.bumpCall('leave.cancelLeaveRequest');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final idx = _b.leaveRequests.indexWhere((lr) => lr.id == id);
    if (idx < 0) return const Result.failure(NotFoundFailure(code: 'LEAVE_NOT_FOUND'));
    final current = _b.leaveRequests[idx];
    if (current.requesterId != actor.userId) {
      return const Result.failure(ForbiddenFailure(code: 'FORBIDDEN_LEAVE_CANCEL'));
    }
    if (current.status != 'pending') {
      return const Result.failure(ConflictFailure(code: 'LEAVE_ALREADY_REVIEWED'));
    }
    _b.leaveRequests[idx] = LeaveRequest(
      id: current.id,
      studentId: current.studentId,
      studentName: current.studentName,
      classroomId: current.classroomId,
      className: current.className,
      requesterId: current.requesterId,
      requesterName: current.requesterName,
      startDate: current.startDate,
      endDate: current.endDate,
      reason: current.reason,
      status: 'cancelled',
      createdAt: current.createdAt,
    );
    return const Result.success(null);
  }

  @override
  Future<Result<Map<String, String>>> getClassAttendanceStatuses({
    required String classroomId,
    required String dateKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('leave.getClassAttendanceStatuses');
    final attRes = await getClassAttendance(classroomId, dateKey: dateKey, cancellation: cancellation);
    return attRes.map((list) => {for (final r in list) r.studentId: r.rawStatus});
  }

  @override
  Future<Result<List<PickupRecord>>> getPickups({
    required String studentId,
    String? pickupDate,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('pickups.getPickups');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    final items = [
      for (final p in _b.pickups)
        if (p.studentId == studentId && (pickupDate == null || pickupDate.isEmpty || p.pickupDate == pickupDate)) p,
    ];
    return Result.success(items);
  }

  @override
  Future<Result<PickupRecord>> createPickup(CreatePickupParams params) async {
    server.bumpCall('pickups.createPickup');
    final sf = server.guardStudentRead(actor, params.studentId);
    if (sf != null) return Result.failure(sf);
    final detail = _b.students[params.studentId]!;
    AuthorizedPicker? verifiedPicker;
    for (final p in detail.authorizedPickers) {
      if (p.id == params.pickerId && p.isActive) verifiedPicker = p;
    }
    if (verifiedPicker == null) {
      return const Result.failure(ValidationFailure(code: 'PICKER_NOT_VERIFIED'));
    }
    final record = PickupRecord(
      id: server.nextId('pu'),
      studentId: detail.summary.id,
      studentName: detail.summary.fullName,
      className: detail.summary.className,
      pickupDate: params.pickupDate,
      expectedPickupTime: params.expectedPickupTime,
      note: params.note,
      status: 'scheduled',
      authorizationMethod: 'registered',
      picker: PickerInfo(
        pickerId: verifiedPicker.id,
        fullName: verifiedPicker.fullName,
        phone: verifiedPicker.phone,
        relationship: verifiedPicker.relationship,
        hasPhoto: verifiedPicker.photoUrl.isNotEmpty,
        photoUrl: verifiedPicker.photoUrl.isEmpty ? null : verifiedPicker.photoUrl,
        vehicleType: verifiedPicker.vehicleType,
        vehiclePlate: verifiedPicker.vehiclePlate,
      ),
    );
    _b.pickups.removeWhere(
      (p) => p.studentId == params.studentId && p.pickupDate == params.pickupDate && p.isScheduled,
    );
    _b.pickups.add(record);
    return Result.success(record);
  }

  @override
  Future<Result<String?>> cancelPickup({required String pickupId, required String reason}) async {
    server.bumpCall('pickups.cancelPickup');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final idx = _b.pickups.indexWhere((p) => p.id == pickupId);
    if (idx < 0) return const Result.failure(NotFoundFailure(code: 'PICKUP_NOT_FOUND'));
    final cur = _b.pickups[idx];
    if (!cur.isScheduled) return const Result.failure(ConflictFailure(code: 'PICKUP_NOT_CANCELLABLE'));
    _b.pickups[idx] = PickupRecord(
      id: cur.id,
      studentId: cur.studentId,
      studentName: cur.studentName,
      className: cur.className,
      pickupDate: cur.pickupDate,
      expectedPickupTime: cur.expectedPickupTime,
      picker: cur.picker,
      status: 'cancelled',
      note: cur.note,
      cancellationReason: reason,
      authorizationMethod: cur.authorizationMethod,
    );
    return const Result.success('Đã hủy lịch đón');
  }

  @override
  Future<Result<PickupClassRoster>> getClassRoster({
    required String classroomId,
    required String pickupDate,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('pickups.getClassRoster');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final cls = _b.classrooms[classroomId]!;
    final classStudents = [
      for (final d in _b.students.values)
        if (d.summary.classroomId == classroomId) d,
    ];
    final rosterItems = <PickupRosterItem>[];
    var presentCount = 0;
    var departedCount = 0;
    var waitingCount = 0;

    for (final detail in classStudents) {
      final sid = detail.summary.id;
      AttendanceRecord? att;
      for (final r in _b.attendance) {
        if (r.studentId == sid && r.dateKey == pickupDate) att = r;
      }
      PickupRecord? scheduled;
      PickupRecord? confirmed;
      for (final p in _b.pickups) {
        if (p.studentId == sid && p.pickupDate == pickupDate) {
          if (p.isScheduled) scheduled = p;
          if (p.isConfirmed) confirmed = p;
        }
      }
      final rawAtt = att?.rawStatus ?? 'unmarked';
      final isPresent = rawAtt == 'present' || rawAtt == 'late';
      final departed = confirmed != null;
      if (isPresent) presentCount++;
      if (departed) {
        departedCount++;
      } else if (isPresent) {
        waitingCount++;
      }
      rosterItems.add(
        PickupRosterItem(
          studentId: sid,
          studentCode: detail.summary.studentCode,
          fullName: detail.summary.fullName,
          className: cls.name,
          attendanceStatus: rawAtt,
          isPresentToday: isPresent,
          checkInTime: att?.checkInTime,
          pickerOptions: [
            for (final ap in detail.authorizedPickers)
              PickupOption(
                key: ap.id,
                pickerId: ap.id,
                fullName: ap.fullName,
                phone: ap.phone,
                relationship: ap.relationship,
              ),
          ],
          scheduledPickup: scheduled,
          confirmedPickup: confirmed,
          confirmedPickupId: confirmed?.id,
          departed: departed,
          departedAt: confirmed?.confirmedAt,
          departedPickerName: confirmed?.picker.fullName ?? '',
          departedRelationship: confirmed?.picker.relationship ?? '',
          departedConfirmedBy: confirmed?.confirmedByName ?? '',
        ),
      );
    }

    return Result.success(
      PickupClassRoster(
        classroomId: classroomId,
        classroomName: cls.name,
        pickupDate: pickupDate,
        summary: PickupRosterSummary(
          totalStudents: rosterItems.length,
          presentCount: presentCount,
          departedCount: departedCount,
          waitingCount: waitingCount,
        ),
        roster: rosterItems,
      ),
    );
  }

  @override
  Future<Result<String?>> confirmPickup(ConfirmPickupParams params) async {
    server.bumpCall('pickups.confirmPickup');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    if (server.beforeConfirmPickup != null) {
      await server.beforeConfirmPickup!(actor, params);
    }
    final idx = _b.pickups.indexWhere((p) => p.id == params.pickupId);
    if (idx < 0) return const Result.failure(NotFoundFailure(code: 'PICKUP_NOT_FOUND'));
    final current = _b.pickups[idx];
    if (current.isConfirmed) {
      return const Result.failure(
        ConflictFailure(
          code: 'PICKUP_ALREADY_CONFIRMED',
          message: 'Học sinh đã được bàn giao bởi giáo viên khác trên hệ thống',
        ),
      );
    }
    if (!current.isScheduled) {
      return const Result.failure(ConflictFailure(code: 'PICKUP_INVALID_STATE'));
    }
    _b.pickups[idx] = PickupRecord(
      id: current.id,
      studentId: current.studentId,
      studentName: current.studentName,
      className: current.className,
      pickupDate: current.pickupDate,
      expectedPickupTime: current.expectedPickupTime,
      picker: current.picker,
      status: 'confirmed',
      note: current.note,
      confirmationNote: params.confirmationNote,
      confirmedByName: actor.fullName,
      confirmedAt: server._clock(),
      authorizationMethod: current.authorizationMethod,
    );
    return const Result.success('Đã xác nhận bàn giao trẻ an toàn');
  }

  @override
  Future<Result<String?>> undoHandover({required String pickupId, required String reason}) async {
    server.bumpCall('pickups.undoHandover');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final idx = _b.pickups.indexWhere((p) => p.id == pickupId);
    if (idx < 0) return const Result.failure(NotFoundFailure(code: 'PICKUP_NOT_FOUND'));
    final current = _b.pickups[idx];
    if (!current.isConfirmed) {
      return const Result.failure(ConflictFailure(code: 'PICKUP_NOT_CONFIRMED'));
    }
    _b.pickups[idx] = PickupRecord(
      id: current.id,
      studentId: current.studentId,
      studentName: current.studentName,
      className: current.className,
      pickupDate: current.pickupDate,
      expectedPickupTime: current.expectedPickupTime,
      picker: current.picker,
      status: 'cancelled',
      note: current.note,
      cancellationReason: reason,
      authorizationMethod: current.authorizationMethod,
    );
    return const Result.success('Đã hoàn tác bàn giao và đưa trẻ về danh sách chờ');
  }

  @override
  Future<Result<PickupStudentSearchPage>> searchStudents({
    required String search,
    int page = 1,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('pickups.searchStudents');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final q = search.trim().toLowerCase();
    final items = [
      for (final d in _b.students.values)
        if (actor.assignedClassroomIds.contains(d.summary.classroomId) &&
            (q.isEmpty ||
                d.summary.fullName.toLowerCase().contains(q) ||
                d.summary.studentCode.toLowerCase().contains(q)))
          PickupStudentSearchItem(
            id: d.summary.id,
            fullName: d.summary.fullName,
            studentCode: d.summary.studentCode,
            classroomId: d.summary.classroomId ?? '',
            className: d.summary.className,
            authorizedPickers: [
              for (final ap in d.authorizedPickers)
                PickupMaskedPicker(
                  id: ap.id,
                  fullName: ap.fullName,
                  relationship: ap.relationship,
                  phoneLast4: ap.phone.length >= 4 ? ap.phone.substring(ap.phone.length - 4) : ap.phone,
                  vehicleType: ap.vehicleType,
                  vehiclePlate: ap.vehiclePlate,
                ),
            ],
          ),
    ];
    return Result.success(PickupStudentSearchPage(items: items, page: 1, total: items.length, totalPages: 1));
  }

  @override
  Future<Result<PickupOtpChallenge>> requestPickupOtp(RequestPickupOtpParams params) async {
    server.bumpCall('pickups.requestPickupOtp');
    final sf = server.guardStudentRead(actor, params.studentId);
    if (sf != null) return Result.failure(sf);
    final challengeId = server.nextId('otp-ch');
    final expiresAt = server._clock().add(const Duration(minutes: 10));
    final phone = params.phone.trim();
    final last4 = phone.length >= 4 ? phone.substring(phone.length - 4) : phone;
    _b.otpChallenges[challengeId] = _StoredOtpChallenge(
      challengeId: challengeId,
      tenantId: actor.tenantId,
      studentId: params.studentId,
      otpCode: '482910',
      params: params,
      expiresAt: expiresAt,
    );
    return Result.success(
      PickupOtpChallenge(
        challengeId: challengeId,
        expiresAt: expiresAt,
        phoneLast4: last4,
        message: 'Đã gửi mã OTP 6 chữ số tới phụ huynh',
      ),
    );
  }

  @override
  Future<Result<PickupRecord>> verifyPickupOtp({required String challengeId, required String otp}) async {
    server.bumpCall('pickups.verifyPickupOtp');
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final stored = _b.otpChallenges[challengeId];
    if (stored == null) return const Result.failure(NotFoundFailure(code: 'OTP_CHALLENGE_NOT_FOUND'));
    if (stored.otpCode != otp.trim()) {
      return const Result.failure(ValidationFailure(code: 'OTP_INVALID', message: 'Mã OTP không chính xác'));
    }
    final detail = _b.students[stored.studentId]!;
    final created = PickupRecord(
      id: server.nextId('pu-otp'),
      studentId: detail.summary.id,
      studentName: detail.summary.fullName,
      className: detail.summary.className,
      pickupDate: _kDateKey,
      status: 'scheduled',
      authorizationMethod: 'otp',
      picker: PickerInfo(
        fullName: stored.params.fullName,
        phone: stored.params.phone,
        relationship: stored.params.relationship,
        vehicleType: stored.params.vehicleType,
        vehiclePlate: stored.params.vehiclePlate,
      ),
    );
    _b.pickups.removeWhere((p) => p.studentId == detail.summary.id && p.pickupDate == _kDateKey && p.isScheduled);
    _b.pickups.add(created);
    _b.otpChallenges.remove(challengeId);
    return Result.success(created);
  }

  @override
  Future<Result<List<Announcement>>> getAnnouncements({String? classroomId, Cancellation? cancellation}) async {
    server.bumpCall('announcements.getAnnouncements');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    if (classroomId != null && classroomId.isNotEmpty) {
      final cf = server.guardClassAccess(actor, classroomId);
      if (cf != null) return Result.failure(cf);
    }
    final list = [
      for (final a in _b.announcements)
        if (classroomId == null || classroomId.isEmpty || a.classroomId == classroomId) a,
    ];
    return Result.success(list);
  }

  @override
  Future<Result<Announcement>> createAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) async {
    server.bumpCall('announcements.createAnnouncement');
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final cls = _b.classrooms[classroomId]!;
    final created = Announcement(
      id: server.nextId('ann'),
      classroomId: classroomId,
      className: cls.name,
      title: title,
      content: content,
      createdByName: actor.fullName,
      publishedAt: server._clock(),
    );
    _b.announcements.insert(0, created);
    // Chỉ tăng unread cho phụ huynh có con thuộc đúng lớp đó.
    if (classroomId == 'cls-3c' && actor.tenantId == 'tn-a') {
      _b.unreadNotificationsByUser['u-pa'] = (_b.unreadNotificationsByUser['u-pa'] ?? 0) + 1;
      _b.unreadNotificationsByUser['u-pb'] = (_b.unreadNotificationsByUser['u-pb'] ?? 0) + 1;
    }
    return Result.success(created);
  }

  @override
  Future<Result<Set<String>>> getCareReportDateKeys({required String classroomId, Cancellation? cancellation}) async {
    server.bumpCall('announcements.getCareReportDateKeys');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    return Result.success({
      for (final r in _b.classCareReports)
        if (r.classroomId == classroomId) r.dateKey,
    });
  }

  @override
  Future<Result<NotificationPage>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('notifications.getNotifications');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    final unread = _b.unreadNotificationsByUser[actor.userId] ?? 0;
    return Result.success(NotificationPage(items: const [], unreadCount: unread, page: page, hasMore: false));
  }

  @override
  Future<Result<int>> getUnreadCount({Cancellation? cancellation}) async {
    server.bumpCall('chat.getUnreadCount');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    return Result.success(_b.unreadChatByUser[actor.userId] ?? 0);
  }

  @override
  Future<Result<int>> getUnreadNotifications({Cancellation? cancellation}) async {
    server.bumpCall('parentHome.getUnreadNotifications');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final tf = server.guardTenant(actor);
    if (tf != null) return Result.failure(tf);
    return Result.success(_b.unreadNotificationsByUser[actor.userId] ?? 0);
  }

  @override
  Future<Result<TodayAttendance?>> getTodayAttendance({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getTodayAttendance');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    for (final r in _b.attendance) {
      if (r.studentId == studentId && r.dateKey == todayKey) {
        return Result.success(
          TodayAttendance(
            status: r.rawStatus,
            checkInTime: r.checkInTime,
            checkOutTime: r.checkOutTime,
            note: r.note,
            recordedByName: r.recordedByName,
          ),
        );
      }
    }
    return const Result.success(null);
  }

  @override
  Future<Result<TodayPersonalCare?>> getTodayPersonalCare({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getTodayPersonalCare');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    for (final r in _b.personalDailyReports[studentId] ?? const <StudentDailyReport>[]) {
      if (r.dateKey == todayKey) {
        final item = TodayPersonalCare(
          dateKey: todayKey,
          meals: r.content.meals,
          sleep: r.content.sleep,
          activities: r.content.activities,
          health: r.content.health,
          recordedByName: r.recordedByName,
          sentAt: r.sentAt,
        );
        return Result.success(item.hasContent ? item : null);
      }
    }
    return const Result.success(null);
  }

  @override
  Future<Result<TodayClassCare?>> getTodayClassCare({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getTodayClassCare');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    final targetClass = classroomId ?? _b.students[studentId]?.summary.classroomId;
    for (final r in _b.classCareReports) {
      if (r.classroomId == targetClass && r.dateKey == todayKey) {
        final privateNote = actor.linkedStudentIds.contains(studentId) ? (r.noteFor(studentId)?.note ?? '') : '';
        final item = TodayClassCare(
          dateKey: todayKey,
          className: r.className,
          meals: r.content.meals,
          sleep: r.content.sleep,
          activities: r.content.activities,
          health: r.content.health,
          privateNote: privateNote,
          recordedByName: r.recordedByName,
          sentAt: r.sentAt,
        );
        return Result.success(item.hasContent ? item : null);
      }
    }
    return const Result.success(null);
  }

  @override
  Future<Result<TodayPickupStatus?>> getTodayPickup({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getTodayPickup');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    int rankOf(String s) => switch (s) {
      'confirmed' => 3,
      'scheduled' => 2,
      'cancelled' => 1,
      _ => 0,
    };
    PickupRecord? best;
    var bestRank = 0;
    for (final p in _b.pickups) {
      if (p.studentId == studentId && p.pickupDate == todayKey) {
        final r = rankOf(p.status);
        if (r > bestRank) {
          best = p;
          bestRank = r;
        }
      }
    }
    if (best == null) return const Result.success(null);
    return Result.success(
      TodayPickupStatus(
        status: best.status,
        confirmedAt: best.confirmedAt,
        pickerName: best.picker.fullName,
        pickerRelationship: best.picker.relationship,
        confirmedByName: best.confirmedByName,
        expectedPickupTime: best.expectedPickupTime,
      ),
    );
  }

  @override
  Future<Result<TodayMenuSummary?>> getTodayMenu({
    String? classroomId,
    required DateTime today,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getTodayMenu');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    return const Result.success(TodayMenuSummary(lunch: 'Cơm cá hồi sốt cam', isWeekPublished: true));
  }

  @override
  Future<Result<TuitionDueSummary>> getTuitionDue({required String studentId, Cancellation? cancellation}) async {
    server.bumpCall('parentHome.getTuitionDue');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final sf = server.guardStudentRead(actor, studentId);
    if (sf != null) return Result.failure(sf);
    return const Result.success(TuitionDueSummary(totalRemaining: 0, unpaidCount: 0, totalInvoices: 1));
  }

  @override
  Future<Result<List<HomeAnnouncementItem>>> getRecentAnnouncements({
    String? classroomId,
    int limit = 2,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('parentHome.getRecentAnnouncements');
    final res = await getAnnouncements(classroomId: classroomId, cancellation: cancellation);
    return res.map(
      (items) => items
          .take(limit)
          .map(
            (a) => HomeAnnouncementItem(
              id: a.id,
              title: a.title,
              content: a.content,
              className: a.className,
              createdByName: a.createdByName,
              publishedAt: a.publishedAt,
            ),
          )
          .toList(growable: false),
    );
  }

  @override
  Future<Result<int>> getUnreadNotificationCount({Cancellation? cancellation}) =>
      getUnreadNotifications(cancellation: cancellation);

  @override
  Future<Result<ClassOverview>> getClassOverview(String classroomId, {Cancellation? cancellation}) async {
    server.bumpCall('teacherHome.getClassOverview');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final cls = _b.classrooms[classroomId]!;
    final studentIds = {
      for (final d in _b.students.values)
        if (d.summary.classroomId == classroomId) d.summary.id,
    };
    var p = 0, l = 0, a = 0, ap = 0;
    for (final r in _b.attendance) {
      if (studentIds.contains(r.studentId) && r.dateKey == _kDateKey) {
        switch (r.status) {
          case AttendanceStatus.present:
            p++;
          case AttendanceStatus.late:
            l++;
          case AttendanceStatus.absent:
            a++;
          case AttendanceStatus.absentPermission:
            ap++;
          case null:
            break;
        }
      }
    }
    return Result.success(
      ClassOverview(
        className: cls.name,
        totalStudents: studentIds.length,
        present: p,
        late: l,
        absent: a,
        absentPermission: ap,
      ),
    );
  }

  @override
  Future<Result<ClassOverview>> getAttendanceClassOverview(
    String classroomId, {
    required String dateKey,
    bool canReadStudents = true,
    int? fallbackStudentCount,
    String className = '',
    Cancellation? cancellation,
  }) => getClassOverview(classroomId, cancellation: cancellation);

  @override
  Future<Result<TodayCareOverview>> getTodayCareOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('teacherHome.getTodayCareOverview');
    if (cancellation?.isCancelled ?? false) return const Result.failure(CancelledFailure());
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    for (final r in _b.classCareReports) {
      if (r.classroomId == classroomId && r.dateKey == dateKey) {
        final filled = [
          r.content.activities,
          r.content.meals,
          r.content.sleep,
          r.content.health,
        ].where((v) => v.trim().isNotEmpty).length;
        return Result.success(
          TodayCareOverview(
            hasSentClassReport: true,
            filledCommonCount: filled,
            studentNotesCount: r.studentNotes.length,
            recordedByName: r.recordedByName,
            sentAt: r.sentAt,
          ),
        );
      }
    }
    return const Result.success(TodayCareOverview(hasSentClassReport: false));
  }

  @override
  Future<Result<PickupOverview>> getPickupOverview(
    String classroomId, {
    required String dateKey,
    Cancellation? cancellation,
  }) async {
    server.bumpCall('teacherHome.getPickupOverview');
    final rosterRes = await getClassRoster(classroomId: classroomId, pickupDate: dateKey, cancellation: cancellation);
    return rosterRes.map(
      (r) => PickupOverview(
        totalStudents: r.summary.totalStudents,
        presentCount: r.summary.presentCount,
        departedCount: r.summary.departedCount,
        waitingCount: r.summary.waitingCount,
        unmarkedCount: r.roster.where((i) => i.isUnmarked).length,
        absentCount: r.roster.where((i) => i.isAbsent).length,
      ),
    );
  }

  @override
  Future<Result<List<PendingLeaveItem>>> getPendingLeaves(String classroomId, {Cancellation? cancellation}) async {
    server.bumpCall('teacherHome.getPendingLeaves');
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    return Result.success([
      for (final lr in _b.leaveRequests)
        if (lr.classroomId == classroomId && lr.status == 'pending')
          PendingLeaveItem(
            id: lr.id,
            studentName: lr.studentName,
            classroomId: lr.classroomId ?? '',
            startDate: lr.startDate,
            endDate: lr.endDate,
            reason: lr.reason,
          ),
    ]);
  }

  @override
  Future<Result<DietaryAlertsOverview>> getDietaryAlerts(String classroomId, {Cancellation? cancellation}) async {
    server.bumpCall('teacherHome.getDietaryAlerts');
    final cf = server.guardClassAccess(actor, classroomId);
    if (cf != null) return Result.failure(cf);
    final cls = _b.classrooms[classroomId]!;
    return Result.success(DietaryAlertsOverview(classroomName: cls.name, count: 0));
  }

  @override
  Future<Result<List<OperationalAlert>>> getOperationalAlerts({Cancellation? cancellation}) async {
    server.bumpCall('teacherHome.getOperationalAlerts');
    return const Result.success([]);
  }
}

const _Actor _parentAActor = _Actor(
  userId: 'u-pa',
  fullName: 'Trần Văn Minh',
  role: UserRole.parent,
  tenantId: 'tn-a',
  linkedStudentIds: ['child-a'],
);

const _Actor _parentBActor = _Actor(
  userId: 'u-pb',
  fullName: 'Nguyễn Thị Ngọc',
  role: UserRole.parent,
  tenantId: 'tn-a',
  linkedStudentIds: ['child-b'],
);

const _Actor _parentCActor = _Actor(
  userId: 'u-pc',
  fullName: 'Lê Hoàng Nam',
  role: UserRole.parent,
  tenantId: 'tn-a',
  linkedStudentIds: ['child-c'],
);

const _Actor _teacher3CActor = _Actor(
  userId: 'u-t1',
  fullName: 'Cô Phạm Thu Hà',
  role: UserRole.teacher,
  tenantId: 'tn-a',
  assignedClassroomIds: ['cls-3c'],
);

const _Actor _coTeacher3CActor = _Actor(
  userId: 'u-t2',
  fullName: 'Cô Nguyễn Mai Lan',
  role: UserRole.teacher,
  tenantId: 'tn-a',
  assignedClassroomIds: ['cls-3c'],
);

const _Actor _teacher4AActor = _Actor(
  userId: 'u-t3',
  fullName: 'Cô Vũ Thanh Tâm',
  role: UserRole.teacher,
  tenantId: 'tn-a',
  assignedClassroomIds: ['cls-4a'],
);

const _Actor _parentTenantBActor = _Actor(
  userId: 'u-parent-b',
  fullName: 'Phạm Quốc Bảo',
  role: UserRole.parent,
  tenantId: 'tn-b',
  linkedStudentIds: ['child-tnb-1'],
);

const _Actor _teacherTenantBActor = _Actor(
  userId: 'u-teacher-b',
  fullName: 'Cô Đặng Bích Ngọc',
  role: UserRole.teacher,
  tenantId: 'tn-b',
  assignedClassroomIds: ['cls-b1'],
);

Widget _localizedApp({
  required Widget home,
  RoleTheme roleTheme = RoleTheme.parent,
  Widget Function(Widget child)? wrap,
}) {
  final app = MaterialApp(
    theme: AppTheme.build(roleTheme, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
  return wrap == null ? app : wrap(app);
}

void main() {
  tearDown(() async {
    await sl.reset();
  });

  group('PT-05 (T030): Kiểm thử liên kết hai vai trò Phụ huynh <-> Giáo viên (E2E-01 .. E2E-12)', () {
    test(
      'E2E-01: Giáo viên ghi điểm danh đúng bé -> Phụ huynh làm mới thấy đúng trạng thái, dateKey và checkInTime theo máy chủ',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        final teacherPortal = server.portalFor(_teacher3CActor);
        final parentPortal = server.portalFor(_parentAActor);

        final parentHomeBloc = ParentHomeBloc(repository: parentPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        final parentAttBloc = ParentAttendanceBloc(GetStudentAttendance(parentPortal), clock: () => _kSchoolMorningUtc)
          ..add(const ParentAttendanceStarted('child-a'));
        await pumpEventQueue();

        // Trước khi giáo viên điểm danh: không hiện trạng thái có mặt giả.
        expect(parentHomeBloc.state.attendance.status, LoadStatus.empty);
        expect(parentHomeBloc.state.attendance.data, isNull);
        expect(parentAttBloc.state.status, LoadStatus.empty);
        expect(parentAttBloc.state.records, isEmpty);

        // Giáo viên mở danh sách điểm danh lớp MGB3C, ghi nhận child-a có mặt lúc 07:45 ICT và lưu.
        final teacherAttBloc = TeacherAttendanceBloc(
          getClassStudents: GetClassStudents(teacherPortal),
          getClassAttendance: GetClassAttendance(teacherPortal),
          saveClassAttendance: SaveClassAttendance(teacherPortal),
          clock: () => _kSchoolMorningUtc,
        )..add(const TeacherAttendanceScopeChanged(classroomId: 'cls-3c', dateKey: _kDateKey));
        await pumpEventQueue();

        teacherAttBloc
          ..add(const TeacherAttendanceStatusChanged('child-a', AttendanceStatus.present))
          ..add(const TeacherAttendanceNoteChanged('child-a', 'Bé vào lớp tươi tỉnh'))
          ..add(const TeacherAttendanceSubmitted());
        await pumpEventQueue();

        expect(teacherAttBloc.state.submitStatus, SubmitStatus.success);
        expect(teacherAttBloc.state.lastOutcome?.allSucceeded, isTrue);

        // Phụ huynh làm mới Home & Lịch điểm danh tháng -> khớp 1:1 dữ liệu từ máy chủ.
        parentHomeBloc.add(const ParentHomeRefreshed());
        parentAttBloc.add(const ParentAttendanceRefreshed());
        await pumpEventQueue();

        expect(parentHomeBloc.state.attendance.status, LoadStatus.success);
        expect(parentHomeBloc.state.attendance.data?.status, 'present');
        expect(parentHomeBloc.state.attendance.data?.checkInTime, _kSchoolMorningUtc);
        expect(parentHomeBloc.state.attendance.data?.recordedByName, 'Cô Phạm Thu Hà');

        final dayRecord = parentAttBloc.state.byDateKey[_kDateKey];
        expect(dayRecord, isNotNull);
        expect(dayRecord?.dateKey, _kDateKey);
        expect(dayRecord?.rawStatus, 'present');
        expect(dayRecord?.checkInTime, _kSchoolMorningUtc);
        expect(dayRecord?.note, 'Bé vào lớp tươi tỉnh');

        await teacherAttBloc.close();
        await parentHomeBloc.close();
        await parentAttBloc.close();
      },
    );

    test(
      'E2E-02: Giáo viên gửi báo cáo chung lớp -> TeacherHome đánh dấu hoàn tất todayCare & Phụ huynh thấy classCare có nhãn, personalCare giữ rỗng trung thực',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        final teacherPortal = server.portalFor(_teacher3CActor);
        final parentPortal = server.portalFor(_parentAActor);

        final teacherHomeBloc = TeacherHomeBloc(repository: teacherPortal, clock: () => _kSchoolMorningUtc)
          ..add(const TeacherHomeStarted('cls-3c'));
        final parentHomeBloc = ParentHomeBloc(repository: parentPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        final parentCareBloc = ParentCareBloc(
          getClassReports: GetClassCareReports(parentPortal),
          getDailyReports: GetStudentDailyReports(parentPortal),
          now: () => _kSchoolMorningUtc,
        )..add(const ParentCareStudentChanged(studentId: 'child-a', classroomId: 'cls-3c'));
        await pumpEventQueue();

        expect(teacherHomeBloc.state.todayCare.data?.hasSentClassReport, isFalse);
        expect(parentHomeBloc.state.classCare.status, LoadStatus.empty);
        expect(parentHomeBloc.state.personalCare.status, LoadStatus.empty);

        // Giáo viên gửi báo cáo chăm sóc chung của lớp (không tạo nhật ký cá nhân riêng của bé).
        final teacherCareBloc = TeacherCareBloc(
          getReports: GetClassCareReports(teacherPortal),
          saveReport: SaveClassCareReport(teacherPortal, today: () => _kDateKey),
          getStudents: GetClassStudents(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherCareClassChanged('cls-3c', loadDietaryAlerts: false));
        await pumpEventQueue();

        teacherCareBloc
          ..add(const TeacherCareFieldChanged(CareField.activities, 'Hoạt động góc nghệ thuật & xếp gỗ'))
          ..add(const TeacherCareFieldChanged(CareField.meals, 'Lớp ăn hết khẩu phần trưa'))
          ..add(const TeacherCareFieldChanged(CareField.sleep, 'Cả lớp ngủ trưa 115 phút'))
          ..add(const TeacherCareFieldChanged(CareField.health, 'Sinh hoạt bình thường'))
          ..add(const TeacherCareSubmitted());
        await pumpEventQueue();

        expect(teacherCareBloc.state.submitStatus, SubmitStatus.success);

        // TeacherHome làm mới -> todayCare chuyển sang đã gửi báo cáo lớp.
        teacherHomeBloc.add(const TeacherHomeRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        parentCareBloc.add(const ParentCareRefreshed());
        await pumpEventQueue();

        expect(teacherHomeBloc.state.todayCare.status, LoadStatus.success);
        expect(teacherHomeBloc.state.todayCare.data?.hasSentClassReport, isTrue);
        expect(teacherHomeBloc.state.todayCare.data?.filledCommonCount, 4);

        // Phụ huynh thấy báo cáo lớp có nhãn lớp MGB3C, tuyệt đối KHÔNG bịa dữ liệu cá nhân.
        expect(parentHomeBloc.state.classCare.status, LoadStatus.success);
        expect(parentHomeBloc.state.classCare.data?.className, 'MGB3C');
        expect(parentHomeBloc.state.classCare.data?.meals, 'Lớp ăn hết khẩu phần trưa');
        expect(parentHomeBloc.state.classCare.data?.privateNote, isEmpty);
        expect(parentHomeBloc.state.personalCare.status, LoadStatus.empty);
        expect(parentHomeBloc.state.personalCare.data, isNull);

        final careDay = parentCareBloc.state.visibleDays.single;
        expect(careDay.dateKey, _kDateKey);
        expect(careDay.classReport?.className, 'MGB3C');
        expect(careDay.classReport?.content.activities, 'Hoạt động góc nghệ thuật & xếp gỗ');
        expect(careDay.personal, isNull);
        expect(careDay.privateNote, isNull);

        await teacherCareBloc.close();
        await teacherHomeBloc.close();
        await parentHomeBloc.close();
        await parentCareBloc.close();
      },
    );

    test(
      'E2E-03: Giáo viên ghi lưu ý riêng & nhật ký cá nhân cho Child A -> Phụ huynh Child A thấy đủ, Phụ huynh Child B cùng lớp không thấy và bị chặn ForbiddenFailure',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        final teacherPortal = server.portalFor(_teacher3CActor);
        final parentAPortal = server.portalFor(_parentAActor);
        final parentBPortal = server.portalFor(_parentBActor);

        // 1. Giáo viên lưu sổ lớp kèm lưu ý riêng cho child-a.
        final teacherCareBloc = TeacherCareBloc(
          getReports: GetClassCareReports(teacherPortal),
          saveReport: SaveClassCareReport(teacherPortal, today: () => _kDateKey),
          getStudents: GetClassStudents(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherCareClassChanged('cls-3c', loadDietaryAlerts: false));
        await pumpEventQueue();

        teacherCareBloc
          ..add(const TeacherCareFieldChanged(CareField.activities, 'Đọc truyện tranh cùng cô'))
          ..add(const TeacherCareNoteChanged('child-a', 'Bé dị ứng tôm nên ăn cháo thịt bằm riêng'))
          ..add(const TeacherCareSubmitted());
        await pumpEventQueue();
        expect(teacherCareBloc.state.submitStatus, SubmitStatus.success);

        // 2. Giáo viên ghi nhật ký cá nhân riêng cho child-a qua StudentDailyReportBloc.
        final dailyReportBloc = StudentDailyReportBloc(
          getReports: GetStudentDailyReports(teacherPortal),
          saveReport: SaveStudentDailyReport(teacherPortal),
        )..add(const StudentDailyReportStarted(studentId: 'child-a', dateKey: _kDateKey));
        await pumpEventQueue();

        dailyReportBloc.add(
          const StudentDailyReportSubmitted(
            CareContent(
              meals: 'Ăn hết 1 bát cháo thịt bằm riêng',
              sleep: 'Ngủ sâu 120 phút',
              health: 'Không nổi mẩn sau bữa trưa',
            ),
          ),
        );
        await pumpEventQueue();
        expect(dailyReportBloc.state.submitStatus, SubmitStatus.success);

        // 3. Phụ huynh của Child A thấy cả personalCare lẫn privateNote.
        final parentHomeA = ParentHomeBloc(repository: parentAPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        final parentCareA = ParentCareBloc(
          getClassReports: GetClassCareReports(parentAPortal),
          getDailyReports: GetStudentDailyReports(parentAPortal),
          now: () => _kSchoolMorningUtc,
        )..add(const ParentCareStudentChanged(studentId: 'child-a', classroomId: 'cls-3c'));

        // 4. Phụ huynh của Child B (cùng lớp MGB3C) chỉ thấy nội dung chung của lớp, KHÔNG thấy dữ liệu riêng của Child A.
        final parentHomeB = ParentHomeBloc(repository: parentBPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-b', classroomId: 'cls-3c'));
        final parentCareB = ParentCareBloc(
          getClassReports: GetClassCareReports(parentBPortal),
          getDailyReports: GetStudentDailyReports(parentBPortal),
          now: () => _kSchoolMorningUtc,
        )..add(const ParentCareStudentChanged(studentId: 'child-b', classroomId: 'cls-3c'));
        await pumpEventQueue();

        expect(parentHomeA.state.personalCare.status, LoadStatus.success);
        expect(parentHomeA.state.personalCare.data?.meals, 'Ăn hết 1 bát cháo thịt bằm riêng');
        expect(parentHomeA.state.classCare.data?.privateNote, 'Bé dị ứng tôm nên ăn cháo thịt bằm riêng');
        expect(parentCareA.state.visibleDays.single.personal?.content.meals, 'Ăn hết 1 bát cháo thịt bằm riêng');
        expect(parentCareA.state.visibleDays.single.privateNote?.note, 'Bé dị ứng tôm nên ăn cháo thịt bằm riêng');

        expect(parentHomeB.state.personalCare.status, LoadStatus.empty);
        expect(parentHomeB.state.personalCare.data, isNull);
        expect(parentHomeB.state.classCare.data?.activities, 'Đọc truyện tranh cùng cô');
        expect(parentHomeB.state.classCare.data?.privateNote, isEmpty);
        expect(parentCareB.state.visibleDays.single.personal, isNull);
        expect(parentCareB.state.visibleDays.single.privateNote, isNull);

        // Kiểm thử BOLA/IDOR âm tính: Phụ huynh B gọi trực tiếp getStudentDailyReports('child-a') nhận ForbiddenFailure.
        final unauthorizedRes = await parentBPortal.getStudentDailyReports('child-a');
        expect(unauthorizedRes.failureOrNull, isA<ForbiddenFailure>());

        await teacherCareBloc.close();
        await dailyReportBloc.close();
        await parentHomeA.close();
        await parentCareA.close();
        await parentHomeB.close();
        await parentCareB.close();
      },
    );

    testWidgets(
      'E2E-04: Phụ huynh gửi đơn xin nghỉ -> Giáo viên đúng lớp thấy pending (0 nút duyệt, ẩn hủy khi canCancelPendingLeave=false) -> BGH duyệt sang approved kèm đối chiếu điểm danh',
      (tester) async {
        await sl.reset();
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        final parentPortal = server.portalFor(_parentAActor);
        final teacher3CPortal = server.portalFor(_teacher3CActor);
        final teacher4APortal = server.portalFor(_teacher4AActor);

        // 1. Phụ huynh gửi đơn xin nghỉ cho child-a.
        final leaveFormBloc = LeaveRequestFormBloc(SubmitLeaveRequest(parentPortal, clock: () => _kSchoolMorningUtc));

        leaveFormBloc.add(
          LeaveRequestSubmitted(
            LeaveRequestDraft(
              studentId: 'child-a',
              startDate: DateTime(2026, 12, 4),
              endDate: DateTime(2026, 12, 4),
              reason: 'Bé đi khám chuyên khoa hô hấp định kỳ',
            ),
          ),
        );
        await tester.pump();
        expect(leaveFormBloc.state.status, SubmitStatus.success);
        final createdLeaveId = server.bucketOf('tn-a').leaveRequests.single.id;

        // 2. Giáo viên lớp khác (MGN4A) KHÔNG thấy đơn của lớp MGB3C.
        final otherClassTeacherBloc = LeaveRequestListBloc(
          GetLeaveRequests(teacher4APortal),
          repository: teacher4APortal,
          clock: () => _kSchoolMorningUtc,
        )..add(const LeaveRequestListStarted(classroomId: 'cls-4a'));
        await tester.pump();
        expect(otherClassTeacherBloc.state.status, LoadStatus.empty);
        expect(otherClassTeacherBloc.state.visibleItems, isEmpty);

        // 3. Dựng màn Phụ huynh với canCancelPendingLeave == false -> ẩn CTA Hủy đơn chưa hỗ trợ, hiện hướng dẫn liên hệ trường.
        final authBloc = _MockAuthBloc();
        const parentSession = AuthSession(
          user: AuthUser(
            id: 'u-pa',
            username: '0901000001',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Trần Văn Minh',
          ),
          tenant: _kTenantA,
        );
        const parentAuthState = AuthState(status: AuthStatus.authenticated, session: parentSession);
        whenListen(authBloc, const Stream<AuthState>.empty(), initialState: parentAuthState);
        when(() => authBloc.state).thenReturn(parentAuthState);

        final childBloc = ChildSelectorBloc(GetMyChildren(parentPortal))..add(const ChildSelectorStarted());
        await tester.pump();

        late LeaveRequestListBloc parentListBloc;
        if (sl.isRegistered<LeaveRequestListBloc>()) sl.unregister<LeaveRequestListBloc>();
        sl.registerFactory<LeaveRequestListBloc>(() {
          return parentListBloc = LeaveRequestListBloc(
            GetLeaveRequests(parentPortal),
            cancelLeaveRequest: CancelLeaveRequest(parentPortal),
            canCancelPendingLeave: false,
            clock: () => _kSchoolMorningUtc,
          );
        });

        await tester.pumpWidget(
          _localizedApp(
            wrap: (child) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              ],
              child: child,
            ),
            home: const ParentLeaveRequestsPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(parentListBloc.state.canCancelPendingLeave, isFalse);
        expect(parentListBloc.state.visibleItems.single.status, 'pending');
        expect(find.byIcon(Icons.cancel_outlined), findsNothing);
        // Thử bắn event hủy khi cờ tắt -> BLoC chặn tuyệt đối.
        parentListBloc.add(LeaveRequestCancelRequested(createdLeaveId));
        await tester.pump();
        expect(parentListBloc.state.visibleItems.single.status, 'pending');

        // 4. Dựng màn Giáo viên lớp MGB3C -> thấy đơn pending và 0 có nút Duyệt / Từ chối.
        sl.unregister<LeaveRequestListBloc>();
        final classBloc = ClassSelectorBloc(GetMyClassrooms(teacher3CPortal))..add(const ClassSelectorStarted());
        await tester.pump();

        late LeaveRequestListBloc teacherListBloc;
        sl.registerFactory<LeaveRequestListBloc>(() {
          return teacherListBloc = LeaveRequestListBloc(
            GetLeaveRequests(teacher3CPortal),
            repository: teacher3CPortal,
            clock: () => _kSchoolMorningUtc,
          );
        });

        await tester.pumpWidget(
          _localizedApp(
            roleTheme: RoleTheme.teacher,
            wrap: (child) => BlocProvider<ClassSelectorBloc>.value(value: classBloc, child: child),
            home: const TeacherLeaveRequestsPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(teacherListBloc.state.visibleItems.single.status, 'pending');
        expect(find.text('Duyệt'), findsNothing);
        expect(find.text('Từ chối'), findsNothing);
        expect(find.text('Phê duyệt'), findsNothing);

        // 5. Ban giám hiệu duyệt đơn -> chuyển sang approved kèm đồng bộ điểm danh absent_permission.
        server.approveLeaveByPrincipal(tenantId: 'tn-a', leaveId: createdLeaveId, syncAttendance: true);

        final refreshedParentBloc = LeaveRequestListBloc(
          GetLeaveRequests(parentPortal),
          canCancelPendingLeave: false,
          clock: () => _kSchoolMorningUtc,
        )..add(const LeaveRequestListStarted(studentId: 'child-a'));

        teacherListBloc.add(const LeaveRequestListRefreshed());
        await tester.pumpAndSettle();

        expect(refreshedParentBloc.state.visibleItems.single.status, 'approved');
        expect(refreshedParentBloc.state.visibleItems.single.reviewerName, 'Hiệu trưởng Lê Thu Trang');
        expect(teacherListBloc.state.visibleItems.single.status, 'approved');
        expect(teacherListBloc.state.attendanceByStudent['child-a'], 'absent_permission');

        await tester.pumpWidget(const SizedBox.shrink());
        unawaited(leaveFormBloc.close());
        unawaited(otherClassTeacherBloc.close());
        unawaited(childBloc.close());
        unawaited(classBloc.close());
        unawaited(refreshedParentBloc.close());
        await tester.pump();
      },
    );

    test(
      'E2E-05: Phụ huynh đăng ký đón hộ với người đón đã xác minh (CreatePickupBloc) -> Giáo viên làm mới thấy đúng lịch và thông tin người đón',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );
        final parentPortal = server.portalFor(_parentAActor);
        final teacherPortal = server.portalFor(_teacher3CActor);

        final teacherPickupBloc = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(teacherPortal),
          confirmPickup: ConfirmPickup(teacherPortal),
          directHandover: DirectHandover(teacherPortal),
          undoHandover: UndoHandover(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherPickupClassChanged('cls-3c'));
        await pumpEventQueue();
        expect(teacherPickupBloc.state.findStudent('child-a')?.scheduledPickup, isNull);

        final createPickupBloc = CreatePickupBloc(
          getStudentDetail: GetStudentDetail(parentPortal),
          createPickup: CreatePickup(parentPortal, today: () => _kDateKey),
          today: () => _kDateKey,
        )..add(const CreatePickupStarted(studentId: 'child-a', initialDate: _kDateKey));
        await pumpEventQueue();

        expect(createPickupBloc.state.loadStatus, LoadStatus.success);
        expect(createPickupBloc.state.selectedPickerId, 'pk-a1');

        createPickupBloc
          ..add(const CreatePickupTimeChanged('16:30'))
          ..add(const CreatePickupNoteChanged('Ông ngoại đón bé sớm 15 phút'))
          ..add(const CreatePickupSubmitted());
        await pumpEventQueue();

        expect(createPickupBloc.state.submitStatus, SubmitStatus.success);
        expect(createPickupBloc.state.createdRecord?.status, 'scheduled');

        teacherPickupBloc.add(const TeacherPickupRefreshed());
        await pumpEventQueue();

        final childARoster = teacherPickupBloc.state.findStudent('child-a');
        expect(childARoster?.hasActiveSchedule, isTrue);
        expect(childARoster?.scheduledPickup?.picker.pickerId, 'pk-a1');
        expect(childARoster?.scheduledPickup?.picker.fullName, 'Ông Ngoại Trần Văn Bình');
        expect(childARoster?.scheduledPickup?.picker.relationship, 'Ông ngoại');
        expect(childARoster?.scheduledPickup?.picker.vehiclePlate, '29A1-12345');
        expect(childARoster?.scheduledPickup?.expectedPickupTime, '16:30');
        expect(teacherPickupBloc.state.findStudent('child-b')?.scheduledPickup, isNull);

        await createPickupBloc.close();
        await teacherPickupBloc.close();
      },
    );

    test(
      'E2E-06: Giáo viên phát hành & xác minh OTP 6 số rồi bàn giao qua cổng Completer -> KHÔNG bên nào hiện đã về trước khi server xác nhận, CẢ HAI hiện confirmed sau khi xác nhận',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );
        final teacherPortal = server.portalFor(_teacher3CActor);
        final parentPortal = server.portalFor(_parentAActor);

        // 1. Giáo viên tìm học sinh, gửi OTP 6 số và xác minh OTP qua TeacherPickupOtpBloc.
        final otpBloc = TeacherPickupOtpBloc(
          searchStudents: SearchPickupStudents(teacherPortal),
          requestOtp: RequestPickupOtp(teacherPortal),
          verifyOtp: VerifyPickupOtp(teacherPortal),
          now: () => _kSchoolMorningUtc,
          debounceDuration: Duration.zero,
        )..add(const TeacherPickupOtpSearchChanged('Minh Anh'));
        await pumpEventQueue();

        final matchedStudent = otpBloc.state.searchResults.single;
        otpBloc
          ..add(TeacherPickupOtpStudentSelected(matchedStudent))
          ..add(
            const TeacherPickupOtpRequested(
              RequestPickupOtpParams(
                studentId: 'child-a',
                fullName: 'Chú ruột Trần Quốc Tuấn',
                phone: '0918222333',
                relationship: 'Chú ruột',
                identityCardLast4: '6789',
              ),
            ),
          );
        await pumpEventQueue();

        expect(otpBloc.state.requestStatus, SubmitStatus.success);
        expect(otpBloc.state.challenge?.phoneLast4, '2333');

        otpBloc.add(const TeacherPickupOtpVerified('482910'));
        await pumpEventQueue();

        expect(otpBloc.state.verifyStatus, SubmitStatus.success);
        final scheduledRecord = otpBloc.state.verifiedRecord!;
        expect(scheduledRecord.status, 'scheduled');
        expect(scheduledRecord.authorizationMethod, 'otp');

        // 2. Mở màn bàn giao của Giáo viên và màn Đón trẻ / Trang chủ của Phụ huynh.
        final teacherPickupBloc = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(teacherPortal),
          confirmPickup: ConfirmPickup(teacherPortal),
          directHandover: DirectHandover(teacherPortal),
          undoHandover: UndoHandover(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherPickupClassChanged('cls-3c'));
        final parentPickupBloc = ParentPickupBloc(
          getPickups: GetStudentPickups(parentPortal),
          getStudentDetail: GetStudentDetail(parentPortal),
          cancelPickup: CancelPickup(parentPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const ParentPickupStudentChanged(studentId: 'child-a', pickupDate: _kDateKey));
        final parentHomeBloc = ParentHomeBloc(repository: parentPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        await pumpEventQueue();

        // Chặn request bàn giao vật lý bằng Completer để kiểm chứng trạng thái in-flight.
        final handoverGate = Completer<void>();
        final requestArrived = Completer<void>();
        server.beforeConfirmPickup = (_, _) async {
          if (!requestArrived.isCompleted) requestArrived.complete();
          await handoverGate.future;
        };

        teacherPickupBloc.add(
          TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 'child-a',
              studentName: 'Nguyễn Minh Anh',
              identityVerified: true,
              scheduledPickupId: scheduledRecord.id,
              confirmationNote: 'Đã đối chiếu CCCD đuôi 6789 và OTP hợp lệ',
            ),
          ),
        );
        await requestArrived.future;
        await pumpEventQueue();

        // TRƯỚC khi server hoàn tất Completer: KHÔNG bên nào được phép hiện departed / confirmed!
        expect(teacherPickupBloc.state.actionStatus, SubmitStatus.submitting);
        expect(teacherPickupBloc.state.findStudent('child-a')?.departed, isFalse);
        expect(teacherPickupBloc.state.departedCount, 0);

        parentPickupBloc.add(const ParentPickupRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        await pumpEventQueue();

        expect(parentPickupBloc.state.records.single.status, 'scheduled');
        expect(parentPickupBloc.state.records.single.isConfirmed, isFalse);
        expect(parentHomeBloc.state.todayPickup.data?.status, 'scheduled');
        expect(parentHomeBloc.state.todayPickup.data?.isConfirmed, isFalse);

        // Mở cổng Completer cho máy chủ xác nhận bàn giao.
        handoverGate.complete();
        await pumpEventQueue();

        expect(teacherPickupBloc.state.actionStatus, SubmitStatus.success);
        expect(teacherPickupBloc.state.findStudent('child-a')?.departed, isTrue);
        expect(teacherPickupBloc.state.departedCount, 1);

        parentPickupBloc.add(const ParentPickupRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        await pumpEventQueue();

        expect(parentPickupBloc.state.records.single.status, 'confirmed');
        expect(parentPickupBloc.state.records.single.isConfirmed, isTrue);
        expect(parentHomeBloc.state.todayPickup.data?.status, 'confirmed');
        expect(parentHomeBloc.state.todayPickup.data?.isConfirmed, isTrue);
        expect(parentHomeBloc.state.todayPickup.data?.confirmedByName, 'Cô Phạm Thu Hà');

        await otpBloc.close();
        await teacherPickupBloc.close();
        await parentPickupBloc.close();
        await parentHomeBloc.close();
      },
    );

    test(
      'E2E-07: Giáo viên hoàn tác bàn giao kèm lý do bắt buộc -> học sinh quay về chờ đón (departed == false) & Phụ huynh thấy trạng thái đã hủy kèm lý do',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );
        final parentPortal = server.portalFor(_parentAActor);
        final teacherPortal = server.portalFor(_teacher3CActor);

        final createdRes = await parentPortal.createPickup(
          const CreatePickupParams(studentId: 'child-a', pickerId: 'pk-a1', pickupDate: _kDateKey),
        );
        final pickupId = createdRes.valueOrNull!.id;
        await teacherPortal.confirmPickup(ConfirmPickupParams(pickupId: pickupId));

        final teacherPickupBloc = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(teacherPortal),
          confirmPickup: ConfirmPickup(teacherPortal),
          directHandover: DirectHandover(teacherPortal),
          undoHandover: UndoHandover(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherPickupClassChanged('cls-3c'));
        final parentPickupBloc = ParentPickupBloc(
          getPickups: GetStudentPickups(parentPortal),
          getStudentDetail: GetStudentDetail(parentPortal),
          cancelPickup: CancelPickup(parentPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const ParentPickupStudentChanged(studentId: 'child-a', pickupDate: _kDateKey));
        final parentHomeBloc = ParentHomeBloc(repository: parentPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        await pumpEventQueue();

        expect(teacherPickupBloc.state.findStudent('child-a')?.departed, isTrue);
        expect(parentHomeBloc.state.todayPickup.data?.status, 'confirmed');

        // Bỏ trống lý do hoàn tác phải bị từ chối ở tầng nghiệp vụ, không đổi trạng thái departed.
        teacherPickupBloc.add(TeacherPickupUndoRequested(pickupId: pickupId, reason: '   '));
        await pumpEventQueue();
        expect(teacherPickupBloc.state.actionStatus, SubmitStatus.failure);
        expect(teacherPickupBloc.state.actionFailure?.code, 'PICKUP_UNDO_REASON_REQUIRED');
        expect(teacherPickupBloc.state.findStudent('child-a')?.departed, isTrue);

        // Gửi hoàn tác với lý do hợp lệ -> cả Giáo viên và Phụ huynh đồng bộ trạng thái hoàn tác.
        const undoReason = 'Xác nhận nhầm bé trùng tên trong danh sách lớp';
        teacherPickupBloc.add(TeacherPickupUndoRequested(pickupId: pickupId, reason: undoReason));
        await pumpEventQueue();

        expect(teacherPickupBloc.state.actionStatus, SubmitStatus.success);
        expect(teacherPickupBloc.state.findStudent('child-a')?.departed, isFalse);
        expect(teacherPickupBloc.state.waitingCount, 1);
        expect(teacherPickupBloc.state.departedCount, 0);

        parentPickupBloc.add(const ParentPickupRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        await pumpEventQueue();

        expect(parentPickupBloc.state.records.single.status, 'cancelled');
        expect(parentPickupBloc.state.records.single.cancellationReason, undoReason);
        expect(parentHomeBloc.state.todayPickup.data?.status, 'cancelled');
        expect(parentHomeBloc.state.todayPickup.data?.isConfirmed, isFalse);

        await teacherPickupBloc.close();
        await parentPickupBloc.close();
        await parentHomeBloc.close();
      },
    );

    testWidgets(
      'E2E-08: Giáo viên đăng thông báo lớp (AnnouncementFormBloc) -> Phụ huynh đúng lớp tăng unread & mở Sổ bé cùng ngày ?date=, Phụ huynh lớp khác không bị khớp chéo lớp',
      (tester) async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        // Cả lớp MGB3C và MGN4A đều có báo cáo Sổ bé ngày 2026-12-04 để kiểm chứng chặn khớp chéo lớp.
        server.upsertClassCareDirect(
          tenantId: 'tn-a',
          draft: const CareReportDraft(
            classroomId: 'cls-3c',
            dateKey: _kDateKey,
            content: CareContent(activities: 'Làm bánh trôi nước'),
          ),
          author: 'Cô Phạm Thu Hà',
        );
        server.upsertClassCareDirect(
          tenantId: 'tn-a',
          draft: const CareReportDraft(
            classroomId: 'cls-4a',
            dateKey: _kDateKey,
            content: CareContent(activities: 'Vẽ tranh màu nước'),
          ),
          author: 'Cô Vũ Thanh Tâm',
        );

        final teacher3CPortal = server.portalFor(_teacher3CActor);
        final parentAPortal = server.portalFor(_parentAActor);
        final parentCPortal = server.portalFor(_parentCActor);

        final unreadBlocA = UnreadBadgesBloc(notificationsRepository: parentAPortal, chatRepository: parentAPortal)
          ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
        final unreadBlocC = UnreadBadgesBloc(notificationsRepository: parentCPortal, chatRepository: parentCPortal)
          ..add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
        await tester.pump();
        expect(unreadBlocA.state.notificationsUnread, 0);
        expect(unreadBlocC.state.notificationsUnread, 0);

        // Giáo viên lớp MGB3C đăng thông báo mới.
        final annFormBloc = AnnouncementFormBloc(CreateAnnouncement(teacher3CPortal));
        annFormBloc.add(
          const AnnouncementSubmitted(
            classroomId: 'cls-3c',
            title: 'Hoạt động làm bánh trôi chiều thứ Sáu',
            content: 'Các bé lớp MGB3C tự tay nặn bánh trôi và thưởng thức cùng bạn.',
          ),
        );
        await tester.pump();
        expect(annFormBloc.state.status, SubmitStatus.success);

        // Phụ huynh A (lớp MGB3C) làm mới -> unread tăng lên 1, nhận thông báo và mở được deep link ?date=2026-12-04.
        unreadBlocA.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
        unreadBlocC.add(const UnreadBadgesRefreshed(notificationsEnabled: true, chatEnabled: true));
        final parentHomeA = ParentHomeBloc(repository: parentAPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        final parentAnnBlocA = AnnouncementsBloc(GetAnnouncements(parentAPortal), repository: parentAPortal)
          ..add(const AnnouncementsStarted(classroomId: 'cls-3c', childClassroomId: 'cls-3c'));
        await tester.pump();

        expect(unreadBlocA.state.notificationsUnread, 1);
        expect(parentHomeA.state.unreadCount, 1);
        expect(unreadBlocC.state.notificationsUnread, 0);
        expect(parentAnnBlocA.state.items.single.title, 'Hoạt động làm bánh trôi chiều thứ Sáu');
        expect(parentAnnBlocA.state.careReportDateKeys, contains(_kDateKey));

        final authBloc = _MockAuthBloc();
        const sessionA = AuthSession(
          user: AuthUser(
            id: 'u-pa',
            username: '0901000001',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Trần Văn Minh',
          ),
          tenant: _kTenantA,
        );
        const authStateA = AuthState(status: AuthStatus.authenticated, session: sessionA);
        whenListen(authBloc, const Stream<AuthState>.empty(), initialState: authStateA);
        when(() => authBloc.state).thenReturn(authStateA);

        String? navigatedCareUri;
        final routerA = GoRouter(
          initialLocation: '/parent/announcements',
          routes: [
            GoRoute(
              path: '/parent/announcements',
              builder: (_, _) => BlocProvider<AnnouncementsBloc>.value(
                value: parentAnnBlocA,
                child: const AnnouncementsView(isTeacher: false),
              ),
            ),
            GoRoute(
              path: AppPaths.parentCare,
              builder: (_, state) {
                navigatedCareUri = state.uri.toString();
                return Scaffold(body: Text('CARE:${state.uri.queryParameters['date']}'));
              },
            ),
          ],
        );

        await tester.pumpWidget(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: MaterialApp.router(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: routerA,
            ),
          ),
        );
        await tester.pumpAndSettle();

        final openCareBtn = find.byIcon(Icons.menu_book_outlined);
        expect(openCareBtn, findsOneWidget);
        await tester.tap(openCareBtn);
        await tester.pumpAndSettle();
        expect(navigatedCareUri, '${AppPaths.parentCare}?date=$_kDateKey');

        // Phụ huynh C (con học lớp MGN4A): lọc theo lớp bé không nhận thông báo của MGB3C;
        // kể cả khi chuyển sang xem Tất cả thông báo, thẻ thuộc MGB3C KHÔNG hiện nút mở Sổ bé cùng ngày của MGN4A.
        final parentAnnBlocC = AnnouncementsBloc(GetAnnouncements(parentCPortal), repository: parentCPortal)
          ..add(const AnnouncementsStarted(classroomId: 'cls-4a', childClassroomId: 'cls-4a'));
        await tester.pump();
        expect(parentAnnBlocC.state.items, isEmpty);

        parentAnnBlocC.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: false));
        await tester.pump();
        expect(parentAnnBlocC.state.items.single.classroomId, 'cls-3c');
        expect(parentAnnBlocC.state.careReportDateKeys, contains(_kDateKey));

        await tester.pumpWidget(
          _localizedApp(
            wrap: (child) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<AnnouncementsBloc>.value(value: parentAnnBlocC),
              ],
              child: child,
            ),
            home: const AnnouncementsView(isTeacher: false),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Hoạt động làm bánh trôi chiều thứ Sáu'), findsOneWidget);
        expect(find.byIcon(Icons.menu_book_outlined), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        routerA.dispose();
        unawaited(unreadBlocA.close());
        unawaited(unreadBlocC.close());
        unawaited(annFormBloc.close());
        unawaited(parentHomeA.close());
        unawaited(parentAnnBlocA.close());
        unawaited(parentAnnBlocC.close());
        await tester.pump();
      },
    );

    test(
      'E2E-09: Hai giáo viên (TeacherPickupBloc A & B) cùng xác nhận bàn giao 1 học sinh -> A thành công 200, B nhận 409 ConflictFailure không ghi đè âm thầm và tự đối soát về trạng thái của A',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );
        final parentPortal = server.portalFor(_parentAActor);
        final teacherAPortal = server.portalFor(_teacher3CActor);
        final teacherBPortal = server.portalFor(_coTeacher3CActor);

        final created = await parentPortal.createPickup(
          const CreatePickupParams(studentId: 'child-a', pickerId: 'pk-a1', pickupDate: _kDateKey),
        );
        final pickupId = created.valueOrNull!.id;

        final teacherBlocA = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(teacherAPortal),
          confirmPickup: ConfirmPickup(teacherAPortal),
          directHandover: DirectHandover(teacherAPortal),
          undoHandover: UndoHandover(teacherAPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherPickupClassChanged('cls-3c'));

        final teacherBlocB = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(teacherBPortal),
          confirmPickup: ConfirmPickup(teacherBPortal),
          directHandover: DirectHandover(teacherBPortal),
          undoHandover: UndoHandover(teacherBPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherPickupClassChanged('cls-3c'));
        await pumpEventQueue();

        expect(teacherBlocA.state.waitingCount, 1);
        expect(teacherBlocB.state.waitingCount, 1);

        final gateA = Completer<void>();
        final gateB = Completer<void>();
        server.beforeConfirmPickup = (actor, _) => actor.userId == 'u-t1' ? gateA.future : gateB.future;

        // Cả hai giáo viên cùng bấm bàn giao khi màn hình cục bộ của cả hai vẫn đang ở trạng thái chờ đón.
        teacherBlocA.add(
          TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 'child-a',
              studentName: 'Nguyễn Minh Anh',
              identityVerified: true,
              scheduledPickupId: pickupId,
              confirmationNote: 'Cô Hà bàn giao trực tiếp cho Ông ngoại',
            ),
          ),
        );
        teacherBlocB.add(
          TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 'child-a',
              studentName: 'Nguyễn Minh Anh',
              identityVerified: true,
              scheduledPickupId: pickupId,
              confirmationNote: 'Cô Lan bấm trùng sau Cô Hà',
            ),
          ),
        );
        await pumpEventQueue();

        // Cho request của Cô Hà hoàn tất trước (200 OK), sau đó request của Cô Lan chạm máy chủ (409 Conflict).
        gateA.complete();
        await pumpEventQueue();
        gateB.complete();
        await pumpEventQueue();

        expect(teacherBlocA.state.actionStatus, SubmitStatus.success);
        expect(teacherBlocA.state.departedCount, 1);

        // Giáo viên B nhận rõ 409 ConflictFailure, bật cờ conflictReloaded, KHÔNG ghi đè ghi chú của A và tự tải lại roster chuẩn.
        expect(teacherBlocB.state.actionStatus, SubmitStatus.failure);
        expect(teacherBlocB.state.actionFailure, isA<ConflictFailure>());
        expect(teacherBlocB.state.conflictReloaded, isTrue);
        expect(teacherBlocB.state.departedCount, 1);
        expect(teacherBlocB.state.waitingCount, 0);
        expect(teacherBlocB.state.findStudent('child-a')?.departed, isTrue);
        expect(teacherBlocB.state.findStudent('child-a')?.departedConfirmedBy, 'Cô Phạm Thu Hà');

        final serverRecord = server.bucketOf('tn-a').pickups.single;
        expect(serverRecord.confirmedByName, 'Cô Phạm Thu Hà');
        expect(serverRecord.confirmationNote, 'Cô Hà bàn giao trực tiếp cho Ông ngoại');

        await teacherBlocA.close();
        await teacherBlocB.close();
      },
    );

    testWidgets(
      'E2E-10: Cách ly tuyệt đối Trường A (HOANANG-A) vs Trường B (HOANANG-B) qua SessionScope switch & 403 TENANT_MISMATCH / 404 -> 0 giữ lại dữ liệu chéo trường',
      (tester) async {
        await sl.reset();
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.bucketOf('tn-a').unreadNotificationsByUser['u-pa'] = 4;
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );

        // 1. Kiểm chứng API âm tính giữa hai tenant: 403 TENANT_MISMATCH và 404 ẩn dữ liệu ngoài tenant.
        final mismatchedHeaderPortal = server.portalFor(
          const _Actor(
            userId: 'u-parent-b',
            fullName: 'Phạm Quốc Bảo',
            role: UserRole.parent,
            tenantId: 'tn-b',
            linkedStudentIds: ['child-tnb-1'],
            requestTenantHeaderId: 'tn-a',
          ),
        );
        final mismatchRes = await mismatchedHeaderPortal.getMyChildren();
        expect(mismatchRes.failureOrNull, isA<ForbiddenFailure>());
        expect(mismatchRes.failureOrNull?.code, 'TENANT_MISMATCH');
        expect(mismatchRes.failureOrNull?.isSessionInvalidated, isTrue);

        final tenantBParentPortal = server.portalFor(_parentTenantBActor);
        final crossTenantStudentRes = await tenantBParentPortal.getStudentDetail('child-a');
        expect(crossTenantStudentRes.failureOrNull, isA<NotFoundFailure>());

        final tenantBTeacherPortal = server.portalFor(_teacherTenantBActor);
        final crossTenantClassRes = await tenantBTeacherPortal.getClassOverview('cls-3c');
        expect(crossTenantClassRes.failureOrNull, isA<ForbiddenFailure>());
        expect(crossTenantClassRes.failureOrNull?.code, 'TENANT_MISMATCH');

        // 2. Kiểm chứng SessionScope hủy và tạo mới hoàn toàn BLoC khi chuyển HOANANG-A -> HOANANG-B (kể cả khi response cũ đến muộn).
        var activeActor = _parentAActor;
        final dynamicPortal = _DelegatingPortal(() => server.portalFor(activeActor));

        sl
          ..registerFactory<ChildSelectorBloc>(() => ChildSelectorBloc(GetMyChildren(dynamicPortal)))
          ..registerFactory<ClassSelectorBloc>(() => ClassSelectorBloc(GetMyClassrooms(dynamicPortal)))
          ..registerFactory<UnreadBadgesBloc>(
            () => UnreadBadgesBloc(notificationsRepository: dynamicPortal, chatRepository: dynamicPortal),
          )
          ..registerFactory<ParentHomeBloc>(
            () => ParentHomeBloc(repository: dynamicPortal, clock: () => _kSchoolMorningUtc),
          );

        final authBloc = _MockAuthBloc();
        final authStream = StreamController<AuthState>.broadcast();
        addTearDown(authStream.close);

        const sessionTenantAParent = AuthSession(
          user: AuthUser(
            id: 'u-pa',
            username: '0901000001',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Trần Văn Minh',
          ),
          tenant: _kTenantA,
        );
        const sessionTenantBParent = AuthSession(
          user: AuthUser(
            id: 'u-parent-b',
            username: '0902000001',
            role: UserRole.parent,
            rawRole: 'parent',
            fullName: 'Phạm Quốc Bảo',
          ),
          tenant: _kTenantB,
        );
        const sessionTenantBTeacher = AuthSession(
          user: AuthUser(
            id: 'u-teacher-b',
            username: 'gv.hoanang.b',
            role: UserRole.teacher,
            rawRole: 'teacher',
            fullName: 'Cô Đặng Bích Ngọc',
          ),
          tenant: _kTenantB,
        );

        const initialAuth = AuthState(status: AuthStatus.authenticated, session: sessionTenantAParent);
        whenListen(authBloc, authStream.stream, initialState: initialAuth);
        when(() => authBloc.state).thenReturn(initialAuth);

        await tester.pumpWidget(
          BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: _localizedApp(
              home: SessionScope(
                child: Builder(
                  builder: (ctx) {
                    final tenantCode = ctx.select<AuthBloc, String>((b) => b.state.session?.tenant.code ?? 'NONE');
                    final child = ctx.watch<ChildSelectorBloc>().state.selected;
                    final room = ctx.watch<ClassSelectorBloc>().state.selected;
                    final unread = watchNotificationUnreadCount(ctx);
                    return Scaffold(
                      body: Text('$tenantCode|${child?.fullName ?? 'NO_CHILD'}|${room?.name ?? 'NO_CLASS'}|$unread'),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('HOANANG-A|Nguyễn Minh Anh|NO_CLASS|4'), findsOneWidget);

        // Khởi tạo 1 request tải lại danh sách con của Tenant A bị treo trên đường truyền trước khi đổi sang Tenant B.
        final staleTenantACompleter = Completer<Result<List<StudentSummary>>>();
        Cancellation? staleTenantACancel;
        server.overrideGetMyChildren = (actor, cancellation) {
          if (actor.tenantId == 'tn-a') {
            staleTenantACancel = cancellation;
            return staleTenantACompleter.future;
          }
          server.overrideGetMyChildren = null;
          return server.portalFor(actor).getMyChildren(cancellation: cancellation);
        };

        final oldChildBloc = tester.element(find.byType(Scaffold)).read<ChildSelectorBloc>()
          ..add(const ChildSelectorRefreshed());
        await tester.pump();

        // Chuyển thẳng phiên sang Phụ huynh thuộc Trường B (HOANANG-B).
        activeActor = _parentTenantBActor;
        const nextParentBAuth = AuthState(status: AuthStatus.authenticated, session: sessionTenantBParent);
        when(() => authBloc.state).thenReturn(nextParentBAuth);
        authStream.add(nextParentBAuth);
        await tester.pumpAndSettle();

        expect(staleTenantACancel?.isCancelled, isTrue);
        expect(oldChildBloc.isClosed, isTrue);

        // Cho response muộn của Trường A hoàn tất -> tuyệt đối không rò rỉ sang phiên Trường B.
        staleTenantACompleter.complete(
          const Result.success([StudentSummary(id: 'child-a', fullName: 'Nguyễn Minh Anh', className: 'MGB3C')]),
        );
        await tester.pumpAndSettle();

        expect(find.text('HOANANG-B|Phạm Khánh Ngân|NO_CLASS|1'), findsOneWidget);
        expect(find.textContaining('Nguyễn Minh Anh'), findsNothing);

        // Chuyển tiếp sang Giáo viên Trường B -> xóa sạch danh sách con của Phụ huynh Trường B, chỉ nạp Lớp Chồi B1.
        activeActor = _teacherTenantBActor;
        const nextTeacherBAuth = AuthState(status: AuthStatus.authenticated, session: sessionTenantBTeacher);
        when(() => authBloc.state).thenReturn(nextTeacherBAuth);
        authStream.add(nextTeacherBAuth);
        await tester.pumpAndSettle();

        expect(find.text('HOANANG-B|NO_CHILD|Lớp Chồi B1|0'), findsOneWidget);
      },
    );

    testWidgets(
      'E2E-11: Tắt module daily_care & pickups giữa phiên (AuthBloc cập nhật Tenant) -> ParentHomeBloc/TeacherHomeBloc ngừng gọi endpoint bị tắt và khóa giao diện sạch',
      (tester) async {
        await sl.reset();
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        server.upsertAttendanceDirect(
          tenantId: 'tn-a',
          studentId: 'child-a',
          dateKey: _kDateKey,
          status: AttendanceStatus.present,
          recordedByName: 'Cô Phạm Thu Hà',
        );
        server.upsertClassCareDirect(
          tenantId: 'tn-a',
          draft: const CareReportDraft(
            classroomId: 'cls-3c',
            dateKey: _kDateKey,
            content: CareContent(meals: 'Lớp ăn hết suất'),
          ),
          author: 'Cô Phạm Thu Hà',
        );

        final parentPortal = server.portalFor(_parentAActor);
        final teacherPortal = server.portalFor(_teacher3CActor);

        final authBloc = _MockAuthBloc();
        final authStream = StreamController<AuthState>.broadcast();

        AuthState buildParentAuth(List<String> modules) => AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: const AuthUser(
              id: 'u-pa',
              username: '0901000001',
              role: UserRole.parent,
              rawRole: 'parent',
              fullName: 'Trần Văn Minh',
            ),
            tenant: Tenant(
              id: 'tn-a',
              code: 'HOANANG-A',
              name: 'Mầm non Hoa Nắng Cơ Sở A',
              status: 'active',
              moduleGateConfigured: true,
              enabledModules: modules,
            ),
          ),
        );

        final fullAuth = buildParentAuth(_kTenantA.enabledModules);
        whenListen(authBloc, authStream.stream, initialState: fullAuth);
        when(() => authBloc.state).thenReturn(fullAuth);

        bool isModuleEnabled(String m) => authBloc.state.session?.tenant.isModuleEnabled(m) ?? false;

        final parentHomeBloc = ParentHomeBloc(
          repository: parentPortal,
          clock: () => _kSchoolMorningUtc,
          isModuleEnabled: isModuleEnabled,
        )..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));

        final teacherHomeBloc = TeacherHomeBloc(
          repository: teacherPortal,
          clock: () => _kSchoolMorningUtc,
          isModuleEnabled: isModuleEnabled,
        )..add(const TeacherHomeStarted('cls-3c'));
        await tester.pump();

        expect(parentHomeBloc.state.classCare.status, LoadStatus.success);
        expect(teacherHomeBloc.state.todayCare.status, LoadStatus.success);
        expect(teacherHomeBloc.state.pickup.status, LoadStatus.success);

        final pPersonalCallsBefore = server.callCount('parentHome.getTodayPersonalCare');
        final pClassCareCallsBefore = server.callCount('parentHome.getTodayClassCare');
        final pPickupCallsBefore = server.callCount('parentHome.getTodayPickup');
        final tCareCallsBefore = server.callCount('teacherHome.getTodayCareOverview');
        final tPickupCallsBefore = server.callCount('teacherHome.getPickupOverview');

        // Giữa phiên: SuperAdmin tắt cả daily_care lẫn pickups -> AuthBloc phát Tenant mới.
        final restrictedAuth = buildParentAuth(const [
          TenantModules.students,
          TenantModules.classrooms,
          TenantModules.attendance,
          TenantModules.nutrition,
          TenantModules.finance,
          TenantModules.reports,
          TenantModules.notifications,
          TenantModules.chat,
        ]);
        when(() => authBloc.state).thenReturn(restrictedAuth);
        authStream.add(restrictedAuth);

        // Làm mới & retry trực tiếp các slice vừa bị tắt trên cả hai BLoC.
        parentHomeBloc
          ..add(const ParentHomeRefreshed())
          ..add(const ParentHomeSectionRetried(ParentHomeSection.care))
          ..add(const ParentHomeSectionRetried(ParentHomeSection.pickup));
        teacherHomeBloc
          ..add(const TeacherHomeRefreshed())
          ..add(const TeacherHomeSectionRetried(TeacherHomeSection.todayCare))
          ..add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup));
        await tester.pump();

        // TUYỆT ĐỐI KHÔNG phát thêm bất kỳ request nào tới endpoint của daily_care hay pickups.
        expect(server.callCount('parentHome.getTodayPersonalCare'), pPersonalCallsBefore);
        expect(server.callCount('parentHome.getTodayClassCare'), pClassCareCallsBefore);
        expect(server.callCount('parentHome.getTodayPickup'), pPickupCallsBefore);
        expect(server.callCount('teacherHome.getTodayCareOverview'), tCareCallsBefore);
        expect(server.callCount('teacherHome.getPickupOverview'), tPickupCallsBefore);

        // Các slice bị tắt được đánh dấu MODULE_DISABLED_BY_SUPERADMIN sạch sẽ, không báo lỗi giả cho các slice đang bật.
        expect(parentHomeBloc.state.personalCare.status, LoadStatus.failure);
        expect(parentHomeBloc.state.personalCare.data, isNull);
        expect(parentHomeBloc.state.classCare.status, LoadStatus.failure);
        expect(parentHomeBloc.state.classCare.data, isNull);
        expect(parentHomeBloc.state.todayPickup.status, LoadStatus.failure);
        expect(parentHomeBloc.state.todayPickup.data, isNull);
        expect((parentHomeBloc.state.classCare.failure! as ForbiddenFailure).isModuleDisabled, isTrue);
        expect((parentHomeBloc.state.todayPickup.failure! as ForbiddenFailure).isModuleDisabled, isTrue);
        expect(parentHomeBloc.state.attendance.status, LoadStatus.success);
        expect(parentHomeBloc.state.refreshFailure, isNull);

        expect(teacherHomeBloc.state.todayCare.status, LoadStatus.failure);
        expect(teacherHomeBloc.state.todayCare.data, isNull);
        expect(teacherHomeBloc.state.pickup.status, LoadStatus.failure);
        expect(teacherHomeBloc.state.pickup.data, isNull);
        expect((teacherHomeBloc.state.todayCare.failure! as ForbiddenFailure).isModuleDisabled, isTrue);
        expect((teacherHomeBloc.state.pickup.failure! as ForbiddenFailure).isModuleDisabled, isTrue);
        expect(teacherHomeBloc.state.classOverview.status, LoadStatus.success);
        expect(teacherHomeBloc.state.refreshFailure, isNull);

        // Kiểm chứng giao diện ParentHomePage, TeacherHomeView và cổng route TenantModuleGate phản ứng ngay lập tức.
        final childBloc = ChildSelectorBloc(GetMyChildren(parentPortal))..add(const ChildSelectorStarted());
        final classBloc = ClassSelectorBloc(GetMyClassrooms(teacherPortal))..add(const ClassSelectorStarted());
        await tester.pump();

        if (sl.isRegistered<ParentHomeBloc>()) sl.unregister<ParentHomeBloc>();
        sl.registerFactory<ParentHomeBloc>(
          () => ParentHomeBloc(
            repository: parentPortal,
            clock: () => _kSchoolMorningUtc,
            isModuleEnabled: isModuleEnabled,
          ),
        );
        await tester.pumpWidget(
          _localizedApp(
            wrap: (child) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              ],
              child: child,
            ),
            home: const ParentHomePage(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('parent_hero_pill_pickup')), findsNothing);
        expect(find.byKey(const ValueKey('parent_personal_care_grid')), findsNothing);

        await tester.pumpWidget(
          _localizedApp(
            roleTheme: RoleTheme.teacher,
            wrap: (child) => MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherHomeBloc>.value(value: teacherHomeBloc),
              ],
              child: child,
            ),
            home: const TeacherHomeView(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Gửi sổ chăm sóc lớp'), findsNothing);
        expect(find.text('Đón trả'), findsNothing);

        await tester.pumpWidget(
          _localizedApp(
            wrap: (child) => BlocProvider<AuthBloc>.value(value: authBloc, child: child),
            home: const TenantModuleGate(module: TenantModules.pickups, child: Text('RESTRICTED_PICKUP_ROUTE')),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('RESTRICTED_PICKUP_ROUTE'), findsNothing);
        expect(find.byIcon(Icons.lock_outline), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        unawaited(parentHomeBloc.close());
        unawaited(teacherHomeBloc.close());
        unawaited(childBloc.close());
        unawaited(classBloc.close());
        unawaited(authStream.close());
        await tester.pump();
      },
    );

    test(
      'E2E-12: Mất mạng / quá hạn ghi (TimeoutFailure & NetworkFailure trên TeacherAttendanceSubmitted & TeacherCareSubmitted) -> 0 thành công giả, bảo toàn bản nháp và đối soát đúng trạng thái máy chủ',
      () async {
        final server = _InMemorySchoolServer(clock: () => _kSchoolMorningUtc);
        final teacherPortal = server.portalFor(_teacher3CActor);
        final parentPortal = server.portalFor(_parentAActor);

        // --- Phần A: TeacherAttendanceBloc gặp NetworkFailure rồi TimeoutFailure (unknown-write) ---
        final teacherAttBloc = TeacherAttendanceBloc(
          getClassStudents: GetClassStudents(teacherPortal),
          getClassAttendance: GetClassAttendance(teacherPortal),
          saveClassAttendance: SaveClassAttendance(teacherPortal),
          clock: () => _kSchoolMorningUtc,
        )..add(const TeacherAttendanceScopeChanged(classroomId: 'cls-3c', dateKey: _kDateKey));
        final parentHomeBloc = ParentHomeBloc(repository: parentPortal, clock: () => _kSchoolMorningUtc)
          ..add(const ParentHomeStarted(studentId: 'child-a', classroomId: 'cls-3c'));
        final parentAttBloc = ParentAttendanceBloc(GetStudentAttendance(parentPortal), clock: () => _kSchoolMorningUtc)
          ..add(const ParentAttendanceStarted('child-a'));
        await pumpEventQueue();

        // A1: Rớt mạng trước khi gói tin chạm máy chủ -> không ghi, không báo thành công giả, giữ nguyên nháp.
        server.overrideCreateBulkAttendance = (_, _, _, _) =>
            const Result.failure(NetworkFailure(message: 'Mất kết nối mạng khi lưu điểm danh'));

        teacherAttBloc
          ..add(const TeacherAttendanceStatusChanged('child-a', AttendanceStatus.present))
          ..add(const TeacherAttendanceNoteChanged('child-a', 'Bé đến đúng giờ'))
          ..add(const TeacherAttendanceStatusChanged('child-b', AttendanceStatus.late))
          ..add(const TeacherAttendanceNoteChanged('child-b', 'Kẹt xe 10 phút'))
          ..add(const TeacherAttendanceSubmitted());
        await pumpEventQueue();

        expect(teacherAttBloc.state.submitStatus, SubmitStatus.failure);
        expect(teacherAttBloc.state.lastOutcome?.hasUnknown, isTrue);
        expect(teacherAttBloc.state.rowResults['child-a']?.status, RowSaveStatus.unknown);
        expect(teacherAttBloc.state.isDirty, isTrue);
        expect(teacherAttBloc.state.rows.firstWhere((r) => r.studentId == 'child-a').draftNote, 'Bé đến đúng giờ');

        // Phụ huynh làm mới: TUYỆT ĐỐI không thấy trạng thái có mặt giả.
        parentHomeBloc.add(const ParentHomeRefreshed());
        parentAttBloc.add(const ParentAttendanceRefreshed());
        await pumpEventQueue();
        expect(parentHomeBloc.state.attendance.status, LoadStatus.empty);
        expect(parentHomeBloc.state.attendance.data, isNull);
        expect(parentAttBloc.state.records, isEmpty);

        // A2: Lần gửi kế tiếp bị TimeoutFailure(isMutation: true) ngay sau khi máy chủ kịp lưu child-a (chưa lưu child-b)
        // nhưng lúc tự reload ngay sau lỗi mạng vẫn chập chờn chưa thấy, sau đó bấm làm mới đối soát thì đồng bộ chuẩn!
        var hideCommittedOnImmediateReload = true;
        server.overrideCreateBulkAttendance = (_, _, dateKey, _) {
          server.upsertAttendanceDirect(
            tenantId: 'tn-a',
            studentId: 'child-a',
            dateKey: dateKey,
            status: AttendanceStatus.present,
            note: 'Bé đến đúng giờ',
            recordedByName: 'Cô Phạm Thu Hà',
          );
          return const Result.failure(TimeoutFailure(isMutation: true, message: 'Quá thời gian chờ phản hồi'));
        };

        final realRecords = server.bucketOf('tn-a').attendance;
        final stashedRecords = <AttendanceRecord>[];
        teacherAttBloc.add(const TeacherAttendanceSubmitted());
        // Tạm ẩn bản ghi trong nhịp reload tức thì để mô phỏng mạng chập chờn chưa phản ánh ngay.
        await Future<void>.microtask(() {
          if (hideCommittedOnImmediateReload && realRecords.isNotEmpty) {
            stashedRecords.addAll(realRecords);
            realRecords.clear();
          }
        });
        await pumpEventQueue();

        expect(teacherAttBloc.state.submitStatus, SubmitStatus.failure);
        expect(teacherAttBloc.state.lastOutcome?.hasUnknown, isTrue);
        expect(teacherAttBloc.state.rows.firstWhere((r) => r.studentId == 'child-a').isDirty, isTrue);
        expect(teacherAttBloc.state.rows.firstWhere((r) => r.studentId == 'child-b').isDirty, isTrue);

        // Khôi phục bản ghi đã commit trên máy chủ và thực hiện đối soát (TeacherAttendanceRefreshed).
        hideCommittedOnImmediateReload = false;
        realRecords.addAll(stashedRecords);
        server.overrideCreateBulkAttendance = null;

        teacherAttBloc.add(const TeacherAttendanceRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        await pumpEventQueue();

        // child-a đã có trên máy chủ nên tự khép về bản ghi thật (isDirty == false); child-b chưa có nên vẫn bảo toàn nháp!
        final reconciledA = teacherAttBloc.state.rows.firstWhere((r) => r.studentId == 'child-a');
        final preservedB = teacherAttBloc.state.rows.firstWhere((r) => r.studentId == 'child-b');
        expect(reconciledA.isDirty, isFalse);
        expect(reconciledA.record?.status, AttendanceStatus.present);
        expect(preservedB.isDirty, isTrue);
        expect(preservedB.draftStatus, AttendanceStatus.late);
        expect(preservedB.draftNote, 'Kẹt xe 10 phút');
        expect(parentHomeBloc.state.attendance.data?.status, 'present');

        // --- Phần B: TeacherCareBloc gặp NetworkFailure rồi TimeoutFailure (unknown-write) & đối soát ---
        final teacherCareBloc = TeacherCareBloc(
          getReports: GetClassCareReports(teacherPortal),
          saveReport: SaveClassCareReport(teacherPortal, today: () => _kDateKey),
          getStudents: GetClassStudents(teacherPortal),
          today: () => _kDateKey,
          now: () => _kSchoolMorningUtc,
        )..add(const TeacherCareClassChanged('cls-3c', loadDietaryAlerts: false));
        final parentCareBloc = ParentCareBloc(
          getClassReports: GetClassCareReports(parentPortal),
          getDailyReports: GetStudentDailyReports(parentPortal),
          now: () => _kSchoolMorningUtc,
        )..add(const ParentCareStudentChanged(studentId: 'child-a', classroomId: 'cls-3c'));
        await pumpEventQueue();

        // B1: Mất mạng khi gửi sổ lớp -> không báo thành công giả, giữ nguyên bản nháp của giáo viên.
        server.overrideSaveClassCareReport = (_, _) => const Result.failure(NetworkFailure());
        teacherCareBloc
          ..add(const TeacherCareFieldChanged(CareField.activities, 'Tập thể dục nhịp điệu buổi sáng'))
          ..add(const TeacherCareFieldChanged(CareField.meals, 'Ăn hết khẩu phần súp gà'))
          ..add(const TeacherCareSubmitted());
        await pumpEventQueue();

        expect(teacherCareBloc.state.submitStatus, SubmitStatus.failure);
        expect(teacherCareBloc.state.submitFailure, isA<NetworkFailure>());
        expect(teacherCareBloc.state.isDirty, isTrue);
        expect(teacherCareBloc.state.draft?.content.activities, 'Tập thể dục nhịp điệu buổi sáng');

        parentHomeBloc.add(const ParentHomeRefreshed());
        parentCareBloc.add(const ParentCareRefreshed());
        await pumpEventQueue();
        expect(parentHomeBloc.state.classCare.status, LoadStatus.empty);
        expect(parentHomeBloc.state.classCare.data, isNull);
        expect(parentCareBloc.state.visibleDays, isEmpty);

        // Tải lại đối soát khi máy chủ thực sự CHƯA lưu -> vẫn bảo toàn bản nháp chưa lưu của giáo viên.
        teacherCareBloc.add(const TeacherCareRefreshed());
        await pumpEventQueue();
        expect(teacherCareBloc.state.isDirty, isTrue);
        expect(teacherCareBloc.state.draft?.content.meals, 'Ăn hết khẩu phần súp gà');

        // B2: Gửi lại gặp TimeoutFailure(isMutation: true) sau khi máy chủ ĐÃ ghi nhận báo cáo -> đối soát đồng bộ sạch!
        server.overrideSaveClassCareReport = (actor, draft) {
          server.upsertClassCareDirect(tenantId: actor.tenantId, draft: draft, author: actor.fullName);
          return const Result.failure(TimeoutFailure(isMutation: true));
        };
        teacherCareBloc.add(const TeacherCareSubmitted());
        await pumpEventQueue();

        // Ngay khi vừa timeout: chưa được tự báo thành công khi chưa đối soát.
        expect(teacherCareBloc.state.submitStatus, SubmitStatus.failure);
        expect(teacherCareBloc.state.submitFailure, isA<TimeoutFailure>());

        // Giáo viên bấm làm mới đối soát -> phát hiện máy chủ đã lưu báo cáo ngày hôm nay -> xóa lỗi unknown-write & isDirty == false.
        server.overrideSaveClassCareReport = null;
        teacherCareBloc.add(const TeacherCareRefreshed());
        parentHomeBloc.add(const ParentHomeRefreshed());
        parentCareBloc.add(const ParentCareRefreshed());
        await pumpEventQueue();

        expect(teacherCareBloc.state.submitStatus, SubmitStatus.idle);
        expect(teacherCareBloc.state.submitFailure, isNull);
        expect(teacherCareBloc.state.isDirty, isFalse);
        expect(teacherCareBloc.state.existingReport?.content.activities, 'Tập thể dục nhịp điệu buổi sáng');

        expect(parentHomeBloc.state.classCare.status, LoadStatus.success);
        expect(parentHomeBloc.state.classCare.data?.activities, 'Tập thể dục nhịp điệu buổi sáng');
        expect(parentCareBloc.state.visibleDays.single.classReport?.content.meals, 'Ăn hết khẩu phần súp gà');

        await teacherAttBloc.close();
        await teacherCareBloc.close();
        await parentHomeBloc.close();
        await parentAttBloc.close();
        await parentCareBloc.close();
      },
    );
  });
}

/// Portal ủy quyền động theo phiên đăng nhập hiện hành để kiểm thử `SessionScope` chuyển tài khoản/trường (`E2E-10`).
class _DelegatingPortal extends Fake
    implements StudentRepository, ClassroomRepository, NotificationsRepository, ChatRepository, ParentHomeRepository {
  _DelegatingPortal(this._resolve);

  final _ServerPortal Function() _resolve;

  @override
  Future<Result<List<StudentSummary>>> getMyChildren({Cancellation? cancellation}) =>
      _resolve().getMyChildren(cancellation: cancellation);

  @override
  Future<Result<List<Classroom>>> getMyClassrooms({Cancellation? cancellation}) =>
      _resolve().getMyClassrooms(cancellation: cancellation);

  @override
  Future<Result<NotificationPage>> getNotifications({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
    Cancellation? cancellation,
  }) => _resolve().getNotifications(page: page, limit: limit, unreadOnly: unreadOnly, cancellation: cancellation);

  @override
  Future<Result<int>> getUnreadCount({Cancellation? cancellation}) =>
      _resolve().getUnreadCount(cancellation: cancellation);

  @override
  Future<Result<int>> getUnreadNotifications({Cancellation? cancellation}) =>
      _resolve().getUnreadNotifications(cancellation: cancellation);

  @override
  Future<Result<TodayAttendance?>> getTodayAttendance({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _resolve().getTodayAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation);

  @override
  Future<Result<TodayPersonalCare?>> getTodayPersonalCare({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _resolve().getTodayPersonalCare(studentId: studentId, todayKey: todayKey, cancellation: cancellation);

  @override
  Future<Result<TodayClassCare?>> getTodayClassCare({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _resolve().getTodayClassCare(
    studentId: studentId,
    classroomId: classroomId,
    todayKey: todayKey,
    cancellation: cancellation,
  );

  @override
  Future<Result<TodayPickupStatus?>> getTodayPickup({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _resolve().getTodayPickup(studentId: studentId, todayKey: todayKey, cancellation: cancellation);

  @override
  Future<Result<TodayMenuSummary?>> getTodayMenu({
    String? classroomId,
    required DateTime today,
    Cancellation? cancellation,
  }) => _resolve().getTodayMenu(classroomId: classroomId, today: today, cancellation: cancellation);

  @override
  Future<Result<TuitionDueSummary>> getTuitionDue({required String studentId, Cancellation? cancellation}) =>
      _resolve().getTuitionDue(studentId: studentId, cancellation: cancellation);

  @override
  Future<Result<List<HomeAnnouncementItem>>> getRecentAnnouncements({
    String? classroomId,
    int limit = 2,
    Cancellation? cancellation,
  }) => _resolve().getRecentAnnouncements(classroomId: classroomId, limit: limit, cancellation: cancellation);
}
