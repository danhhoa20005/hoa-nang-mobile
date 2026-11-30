import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/staff_payroll/domain/repositories/staff_payroll_repository.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/repositories/staff_timekeeping_repository.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

/// Kiểm thử hợp đồng API trực tiếp qua toàn bộ repository Dart thật.
///
/// Chỉ chạy khi truyền `--dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1`
/// trên máy chủ cục bộ dữ liệu giả (TUYỆT ĐỐI không chạy lên production/LAN).
const _liveUrl = String.fromEnvironment('LIVE_API_URL');

void main() {
  if (_liveUrl.isEmpty) {
    test('Bỏ qua live API contract test khi không truyền LIVE_API_URL', () => expect(true, isTrue));
    return;
  }

  late InMemoryTokenStorage tokens;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(const {});
    await sl.reset();
    tokens = InMemoryTokenStorage();
    await configureDependencies(
      AppConfig.parse(env: 'dev', baseUrl: _liveUrl),
      tokenStorage: tokens,
      networkInfo: _Online(),
    );
  });

  tearDownAll(sl.reset);

  test('Luồng đầy đủ Phụ huynh (HOANANG-A) giải mã đúng toàn bộ repository', () async {
    final auth = sl<AuthRepository>();
    const pass = String.fromEnvironment('TEST_PASS', defaultValue: '123456');
    final loginRes = await auth.login(
      const LoginCredentials(username: 'parent', password: pass, schoolCode: 'HOANANG-A'),
    );
    expect(loginRes.isSuccess, isTrue, reason: '${loginRes.failureOrNull}');
    expect(loginRes.valueOrNull!.user.role, UserRole.parent);

    // Khôi phục phiên qua /auth/me.
    final me = await auth.restoreSession();
    expect(me.valueOrNull?.user.username, 'parent');

    // Con liên kết (2 bé trong dữ liệu seed giả).
    final kids = await sl<StudentRepository>().getMyChildren();
    expect(kids.isSuccess, isTrue);
    expect(kids.valueOrNull!.length, greaterThanOrEqualTo(2));
    final child = kids.valueOrNull!.first;

    final detail = await sl<StudentRepository>().getStudentDetail(child.id);
    expect(detail.isSuccess, isTrue);
    expect(detail.valueOrNull!.authorizedPickers, isNotEmpty);

    // Parent Home dashboard 6 nguồn.
    final home = sl<ParentHomeRepository>();
    final today = SchoolTime.todayKey();
    expect((await home.getUnreadNotifications()).isSuccess, isTrue);
    expect((await home.getTodayAttendance(studentId: child.id, todayKey: today)).isSuccess, isTrue);
    expect(
      (await home.getTodayCareReport(studentId: child.id, classroomId: child.classroomId, todayKey: today)).isSuccess,
      isTrue,
    );
    expect((await home.getTodayMenu(classroomId: child.classroomId, today: SchoolTime.now())).isSuccess, isTrue);
    expect((await home.getTuitionDue(studentId: child.id)).isSuccess, isTrue);
    expect((await home.getRecentAnnouncements(classroomId: child.classroomId)).isSuccess, isTrue);

    // Các phân hệ phụ huynh.
    expect(
      (await sl<AttendanceRepository>().getStudentAttendance(
        child.id,
        startDateKey: '2026-11-01',
        endDateKey: today,
      )).isSuccess,
      isTrue,
    );
    expect((await sl<LeaveRequestRepository>().getLeaveRequests()).isSuccess, isTrue);
    expect((await sl<DailyCareRepository>().getClassCareReports(child.classroomId!)).isSuccess, isTrue);
    expect((await sl<DailyCareRepository>().getStudentDailyReports(child.id)).isSuccess, isTrue);
    expect((await sl<PickupRepository>().getPickups(studentId: child.id)).isSuccess, isTrue);
    expect((await sl<NutritionRepository>().getMenus()).isSuccess, isTrue);
    expect((await sl<FeedbackRepository>().getFeedback()).isSuccess, isTrue);
    expect((await sl<ProfileRequestRepository>().getRequests()).isSuccess, isTrue);
    expect((await sl<AnnouncementsRepository>().getAnnouncements()).isSuccess, isTrue);
    expect((await sl<NotificationsRepository>().getNotifications()).isSuccess, isTrue);

    // Học phí + thanh toán + biên lai (chỉ đọc).
    final invoices = await sl<TuitionRepository>().getStudentInvoices(child.id);
    expect(invoices.isSuccess, isTrue);
    expect(invoices.valueOrNull, isNotEmpty);
    final invId = invoices.valueOrNull!.first.id;
    final payments = await sl<TuitionRepository>().getInvoicePayments(invId);
    expect(payments.isSuccess, isTrue);
    expect((await sl<TuitionRepository>().getInvoiceAdjustments(invId)).isSuccess, isTrue);
    if (payments.valueOrNull!.isNotEmpty) {
      expect((await sl<TuitionRepository>().getPaymentReceipt(payments.valueOrNull!.first.id)).isSuccess, isTrue);
    }

    // Chat.
    final convs = await sl<ChatRepository>().getConversations();
    expect(convs.isSuccess, isTrue);
    expect((await sl<ChatRepository>().getContacts()).isSuccess, isTrue);
    if (convs.valueOrNull!.items.isNotEmpty) {
      final cid = convs.valueOrNull!.items.first.id;
      expect((await sl<ChatRepository>().getConversation(cid)).isSuccess, isTrue);
      expect((await sl<ChatRepository>().getMessages(cid)).isSuccess, isTrue);
    }

    // Bảo mật: phụ huynh gọi GET /classrooms phải bị 403.
    expect((await sl<ClassroomRepository>().getMyClassrooms()).failureOrNull, isA<ForbiddenFailure>());

    // Đăng xuất thu hồi phiên trên server.
    await auth.logout();
    expect(await tokens.readToken(), isNull);
  });

  test('Luồng đầy đủ Giáo viên (HOANANG-A) & cách ly chéo tenant (HOANANG-B)', () async {
    final auth = sl<AuthRepository>();
    const pass = String.fromEnvironment('TEST_PASS', defaultValue: '123456');
    final loginRes = await auth.login(
      const LoginCredentials(username: 'teacher', password: pass, schoolCode: 'HOANANG-A'),
    );
    expect(loginRes.isSuccess, isTrue, reason: '${loginRes.failureOrNull}');
    expect(loginRes.valueOrNull!.user.role, UserRole.teacher);

    final classes = await sl<ClassroomRepository>().getMyClassrooms();
    expect(classes.isSuccess, isTrue);
    expect(classes.valueOrNull, isNotEmpty);
    final c = classes.valueOrNull!.first;
    final today = SchoolTime.todayKey();

    final roster = await sl<StudentRepository>().getClassStudents(classroomId: c.id);
    expect(roster.isSuccess, isTrue);
    expect(roster.valueOrNull!.items, isNotEmpty);
    final studentIdA = roster.valueOrNull!.items.first.id;

    // Teacher Home 6 nguồn + phân hệ giáo viên.
    final th = sl<TeacherHomeRepository>();
    expect((await th.getClassOverview(c.id)).isSuccess, isTrue);
    expect((await th.getPickupOverview(c.id, dateKey: today)).isSuccess, isTrue);
    expect((await th.getPendingLeaves(c.id)).isSuccess, isTrue);
    expect((await th.getDietaryAlerts(c.id)).isSuccess, isTrue);
    expect((await th.getOperationalAlerts()).isSuccess, isTrue);
    expect((await th.getUnreadNotificationCount()).isSuccess, isTrue);

    expect((await sl<AttendanceRepository>().getClassAttendance(c.id, dateKey: today)).isSuccess, isTrue);
    expect((await sl<PickupRepository>().getClassRoster(classroomId: c.id, pickupDate: today)).isSuccess, isTrue);
    expect((await sl<NutritionRepository>().getClassroomDietaryAlerts(c.id)).isSuccess, isTrue);
    expect((await sl<StaffTimekeepingRepository>().getMyTimekeeping()).isSuccess, isTrue);
    expect((await sl<StaffTimekeepingRepository>().getMyStaffing()).isSuccess, isTrue);
    expect((await sl<StaffTimekeepingRepository>().getMyTimesheets()).isSuccess, isTrue);
    expect((await sl<StaffTimekeepingRepository>().getMyInternalNotices()).isSuccess, isTrue);
    expect((await sl<StaffPayrollRepository>().getMyPayroll(month: 11, year: 2026)).isSuccess, isTrue);
    expect((await sl<StaffPayrollRepository>().getMyLeaveRequests()).isSuccess, isTrue);

    await auth.logout();

    // SECURITY: Tenant B không thể đọc học sinh/điểm danh của Tenant A.
    final bLogin = await auth.login(
      const LoginCredentials(username: 'teacher_b', password: pass, schoolCode: 'HOANANG-B'),
    );
    expect(bLogin.isSuccess, isTrue);
    expect((await sl<StudentRepository>().getStudentDetail(studentIdA)).failureOrNull, isA<NotFoundFailure>());
    expect(
      (await sl<AttendanceRepository>().getClassAttendance(c.id, dateKey: today)).failureOrNull,
      isA<NotFoundFailure>(),
    );
    await auth.logout();
  });
}
