import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:school_mobile/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Online implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

/// Kiểm thử hồi quy đầy đủ các kịch bản Phase 2 trên backend cục bộ cô lập
/// (`--dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1`, dữ liệu giả):
/// - PAR-01..05: đổi 2 con, đơn nghỉ đồng bộ mobile-web, đón trả, học phí partial/overdue, đăng xuất.
/// - TCH-01..06: 2 lớp, điểm danh hàng loạt, lưu ý riêng tách quyền, bàn giao 409 & hoàn tác, nhận suất ăn.
/// - SEC-01..04: cách ly phụ huynh cùng tenant & khác tenant, giáo viên lớp ngoài phạm vi, thu hồi token.
const _liveUrl = String.fromEnvironment('LIVE_API_URL');
const _pass = String.fromEnvironment('TEST_PASS', defaultValue: '123456');

void main() {
  if (_liveUrl.isEmpty) {
    test('Bỏ qua Phase 2 live API & security suite khi không truyền LIVE_API_URL', () => expect(true, isTrue));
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

  Future<void> loginAs(String username, {String schoolCode = 'HOANANG-A'}) async {
    final res = await sl<AuthRepository>().login(
      LoginCredentials(username: username, password: _pass, schoolCode: schoolCode),
    );
    expect(res.isSuccess, isTrue, reason: 'Login failed for $username@$schoolCode: ${res.failureOrNull}');
  }

  Future<void> logoutNow() async {
    await sl<AuthRepository>().logout();
    expect(await tokens.readToken(), isNull);
  }

  late String giaHanId;
  late String minhKhoiId;
  late String mam1Id;
  late String choi1Id;
  late String giaHanPickerId;

  test('PAR-01, PAR-04 & P1-01: 2 con, dị ứng severe, học phí partial/overdue và biên lai thật', () async {
    await loginAs('parent');
    final kidsRes = await sl<StudentRepository>().getMyChildren();
    expect(kidsRes.isSuccess, isTrue);
    final kids = kidsRes.valueOrNull!;
    expect(kids.length, greaterThanOrEqualTo(2));

    final giaHan = kids.firstWhere((k) => k.fullName.contains('Gia Hân'));
    final minhKhoi = kids.firstWhere((k) => k.fullName.contains('Minh Khôi'));
    giaHanId = giaHan.id;
    minhKhoiId = minhKhoi.id;
    mam1Id = giaHan.classroomId!;
    choi1Id = minhKhoi.classroomId!;

    // P1-01: Hồ sơ giữ nguyên mức độ dị ứng severe và _id người đón ủy quyền.
    final detailRes = await sl<StudentRepository>().getStudentDetail(giaHanId);
    expect(detailRes.isSuccess, isTrue);
    final detail = detailRes.valueOrNull!;
    expect(detail.allergyItems.any((a) => a.allergen.contains('Đậu phộng') && a.severity == 'severe'), isTrue);
    expect(detail.authorizedPickers, isNotEmpty);
    giaHanPickerId = detail.authorizedPickers.first.id;
    expect(giaHanPickerId, isNotEmpty);

    // PAR-04: Học phí hiển thị đúng partial + quá hạn (không biến thành 0 giả) và biên lai.
    final nowVn = SchoolTime.now();
    final ghInvoices = (await sl<TuitionRepository>().getStudentInvoices(giaHanId)).valueOrNull!;
    expect(ghInvoices.any((i) => i.status == 'partial' && i.remainingAmount == 2300000 && i.isOverdue(nowVn)), isTrue);
    final paidInv = ghInvoices.firstWhere((i) => i.status == 'paid');
    final payments = (await sl<TuitionRepository>().getInvoicePayments(paidInv.id)).valueOrNull!;
    if (payments.isNotEmpty) {
      final receipt = await sl<TuitionRepository>().getPaymentReceipt(payments.first.id);
      expect(receipt.isSuccess, isTrue);
    }

    final mkInvoices = (await sl<TuitionRepository>().getStudentInvoices(minhKhoiId)).valueOrNull!;
    expect(mkInvoices.any((i) => i.status == 'unpaid' && i.remainingAmount == 4500000 && i.isOverdue(nowVn)), isTrue);
    await logoutNow();
  });

  DateTime nextWeekday(DateTime from, int offsetDays) {
    var d = DateTime(from.year, from.month, from.day + offsetDays);
    while (d.weekday == DateTime.saturday || d.weekday == DateTime.sunday) {
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  test(
    'PAR-02 & TCH-06: Parent gửi đơn nghỉ → Teacher xem (bị chặn duyệt 403) → Admin duyệt → Parent thấy approved',
    () async {
      await loginAs('parent');
      final now = SchoolTime.now();
      final start = nextWeekday(now, 7);
      final end = nextWeekday(start, 1);
      final reason = 'Kiểm thử Phase 2 PAR-02 (${now.millisecondsSinceEpoch})';

      final createdRes = await sl<LeaveRequestRepository>().submitLeaveRequest(
        LeaveRequestDraft(studentId: giaHanId, startDate: start, endDate: end, reason: reason),
      );
      expect(createdRes.isSuccess, isTrue, reason: '${createdRes.failureOrNull}');
      final leaveId = createdRes.valueOrNull!.id;
      expect(createdRes.valueOrNull!.status, 'pending');
      await logoutNow();

      // Teacher thấy đơn nghỉ của lớp mình, nhưng BỊ CHẶN duyệt (403).
      await loginAs('teacher');
      final tLeaves = (await sl<LeaveRequestRepository>().getLeaveRequests()).valueOrNull!;
      expect(tLeaves.any((r) => r.id == leaveId && r.status == 'pending'), isTrue);

      try {
        await sl<ApiClient>().patch(
          '/attendance/leave-requests/$leaveId/review',
          body: {'status': 'approved', 'reviewNote': 'Teacher attempt'},
        );
        fail('Giáo viên không được phép duyệt đơn xin nghỉ học sinh');
      } on AppException catch (e) {
        expect(e.failure, isA<ForbiddenFailure>());
      }
      await logoutNow();

      // Admin/Principal duyệt như trên web portal.
      await loginAs('admin');
      await sl<ApiClient>().patch(
        '/attendance/leave-requests/$leaveId/review',
        body: {'decision': 'approved', 'reviewNote': 'Admin duyệt kiểm định Phase 2'},
      );
      await logoutNow();

      // Parent tải lại danh sách đơn và thấy trạng thái mới approved từ server.
      await loginAs('parent');
      final pLeaves = (await sl<LeaveRequestRepository>().getLeaveRequests()).valueOrNull!;
      expect(pLeaves.any((r) => r.id == leaveId && r.status == 'approved'), isTrue);
      await logoutNow();
    },
  );

  test('PAR-03: Parent đăng ký lịch đón ngày mai → hủy hợp lệ → tải lại từ server xác nhận cancelled', () async {
    await loginAs('parent');
    final tomorrow = SchoolTime.dateKey(SchoolTime.now().add(const Duration(days: 1)));
    final created = await sl<PickupRepository>().createPickup(
      CreatePickupParams(
        studentId: giaHanId,
        pickerId: giaHanPickerId,
        pickupDate: tomorrow,
        expectedPickupTime: '16:45',
        note: 'Kiểm thử PAR-03',
      ),
    );
    expect(created.isSuccess, isTrue, reason: '${created.failureOrNull}');
    final pickupId = created.valueOrNull!.id;
    expect(created.valueOrNull!.isScheduled, isTrue);

    final cancelRes = await sl<PickupRepository>().cancelPickup(
      pickupId: pickupId,
      reason: 'Thay đổi kế hoạch kiểm thử',
    );
    expect(cancelRes.isSuccess, isTrue, reason: '${cancelRes.failureOrNull}');

    final reloaded = (await sl<PickupRepository>().getPickups(studentId: giaHanId, pickupDate: tomorrow)).valueOrNull!;
    expect(reloaded.any((r) => r.id == pickupId && r.isCancelled), isTrue);
    await logoutNow();
  });

  test('TCH-01..05 & P1-06: 2 lớp, điểm danh, sổ chăm sóc riêng, bàn giao 409 & hoàn tác, nhận suất ăn', () async {
    await loginAs('teacher');
    final today = SchoolTime.todayKey();

    // TCH-01: Giáo viên có 2 lớp phân công (Mầm 1 + Lá 1).
    final classes = (await sl<ClassroomRepository>().getMyClassrooms()).valueOrNull!;
    expect(classes.length, greaterThanOrEqualTo(2));
    expect(classes.any((c) => c.id == mam1Id), isTrue);

    // TCH-02: Điểm danh hôm nay cho lớp Mầm 1 và tải lại xác minh bền vững.
    final existingAtt = (await sl<AttendanceRepository>().getClassAttendance(mam1Id, dateKey: today)).valueOrNull!;
    final ghAtt = existingAtt.where((r) => r.studentId == giaHanId).firstOrNull;
    if (ghAtt == null) {
      final bulkRes = await sl<AttendanceRepository>().createBulk(
        classroomId: mam1Id,
        dateKey: today,
        changes: [AttendanceChange(studentId: giaHanId, status: AttendanceStatus.present, note: 'Có mặt đúng giờ')],
      );
      expect(bulkRes.isSuccess, isTrue, reason: '${bulkRes.failureOrNull}');
    } else {
      final putRes = await sl<AttendanceRepository>().update(
        ghAtt.id,
        status: AttendanceStatus.present,
        note: 'Cập nhật điểm danh Phase 2',
      );
      expect(putRes.isSuccess, isTrue, reason: '${putRes.failureOrNull}');
    }
    final afterAtt = (await sl<AttendanceRepository>().getClassAttendance(mam1Id, dateKey: today)).valueOrNull!;
    expect(afterAtt.any((r) => r.studentId == giaHanId && r.status == AttendanceStatus.present), isTrue);

    // TCH-03: Lưu sổ chăm sóc lớp với nhận xét chung + lưu ý riêng chỉ cho Gia Hân.
    const secretPrivateNote = 'PRIVATE-NOTE-GIA-HAN-PHASE2';
    final careSave = await sl<DailyCareRepository>().saveClassCareReport(
      CareReportDraft(
        classroomId: mam1Id,
        dateKey: today,
        content: const CareContent(activities: 'Học vẽ sáng tạo', meals: 'Ăn hết suất', sleep: 'Ngủ ngon 12h-14h'),
        notes: {giaHanId: secretPrivateNote},
      ),
    );
    expect(careSave.isSuccess, isTrue, reason: '${careSave.failureOrNull}');

    // TCH-04 & TCH-05: Bàn giao trực tiếp, chống bàn giao trùng (409), từ chối hoàn tác thiếu lý do, hoàn tác hợp lệ.
    final rosterBefore = (await sl<PickupRepository>().getClassRoster(
      classroomId: mam1Id,
      pickupDate: today,
    )).valueOrNull!;
    final ghRow = rosterBefore.roster.firstWhere((r) => r.studentId == giaHanId);
    if (ghRow.canUndo) {
      await sl<PickupRepository>().undoHandover(
        pickupId: ghRow.confirmedPickupId!,
        reason: 'Dọn trạng thái trước test',
      );
    }

    final firstHandover = await sl<PickupRepository>().directHandover(
      DirectHandoverParams(studentId: giaHanId, pickupDate: today, pickerId: giaHanPickerId, note: 'Bàn giao lần 1'),
    );
    expect(firstHandover.isSuccess, isTrue, reason: '${firstHandover.failureOrNull}');

    // Lần bàn giao đồng thời thứ 2 cho cùng trẻ trong cùng ngày phải bị server từ chối (409 Conflict).
    final duplicateHandover = await sl<PickupRepository>().directHandover(
      DirectHandoverParams(studentId: giaHanId, pickupDate: today, pickerId: giaHanPickerId, note: 'Bàn giao trùng'),
    );
    expect(duplicateHandover.failureOrNull, isA<ConflictFailure>());

    final rosterAfter = (await sl<PickupRepository>().getClassRoster(
      classroomId: mam1Id,
      pickupDate: today,
    )).valueOrNull!;
    final departedRow = rosterAfter.roster.firstWhere((r) => r.studentId == giaHanId);
    expect(departedRow.departed, isTrue);
    expect(departedRow.confirmedPickupId, isNotNull);

    // Hoàn tác có lý do hợp lệ thành công và roster quay lại trạng thái chờ đón.
    final validUndo = await sl<PickupRepository>().undoHandover(
      pickupId: departedRow.confirmedPickupId!,
      reason: 'Kiểm thử hoàn tác bàn giao Phase 2',
    );
    expect(validUndo.isSuccess, isTrue, reason: '${validUndo.failureOrNull}');
    final rosterUndone = (await sl<PickupRepository>().getClassRoster(
      classroomId: mam1Id,
      pickupDate: today,
    )).valueOrNull!;
    expect(rosterUndone.roster.firstWhere((r) => r.studentId == giaHanId).departed, isFalse);

    // Hoàn tác lần thứ 2 trên bản ghi đã hủy (trạng thái không hợp lệ) phải bị server từ chối (409 Conflict).
    final invalidUndo = await sl<PickupRepository>().undoHandover(
      pickupId: departedRow.confirmedPickupId!,
      reason: 'Thử hoàn tác bản ghi đã hủy',
    );
    expect(invalidUndo.failureOrNull, isA<ConflictFailure>());

    // P1-06: Giáo viên kiểm tra và xác nhận nhận suất ăn hôm nay của lớp Mầm 1.
    final servings = (await sl<NutritionRepository>().getMealServings(dateKey: today)).valueOrNull!;
    final mam1Serving = servings.firstWhere((s) => s.classroomId == mam1Id);
    expect(mam1Serving.deliveredCount, 3);
    final confirmMeal = await sl<NutritionRepository>().confirmMealReceived(
      classroomId: mam1Id,
      dateKey: today,
      count: 3,
      note: 'Đã nhận đủ 3 suất (Phase 2)',
    );
    expect(confirmMeal.isSuccess, isTrue, reason: '${confirmMeal.failureOrNull}');
    expect(confirmMeal.valueOrNull!.isReceived, isTrue);
    expect(confirmMeal.valueOrNull!.receivedCount, 3);
    await logoutNow();

    // TCH-03 (xác minh phía Phụ huynh 1): Đọc được lưu ý riêng của Gia Hân.
    await loginAs('parent');
    final p1Care = (await sl<DailyCareRepository>().getClassCareReports(mam1Id)).valueOrNull!;
    final todayReportP1 = p1Care.firstWhere((r) => r.dateKey == today);
    expect(todayReportP1.noteFor(giaHanId)?.note, secretPrivateNote);
    await logoutNow();

    // TCH-03 & SEC-01 (xác minh phía Phụ huynh 2 CÙNG TRƯỜNG & CÙNG LỚP): KHÔNG lộ lưu ý riêng của Gia Hân!
    await loginAs('parent2');
    final p2Kids = (await sl<StudentRepository>().getMyChildren()).valueOrNull!;
    expect(p2Kids.every((k) => k.id != giaHanId), isTrue);
    final p2Care = (await sl<DailyCareRepository>().getClassCareReports(mam1Id)).valueOrNull!;
    final todayReportP2 = p2Care.firstWhere((r) => r.dateKey == today);
    expect(
      todayReportP2.studentNotes.any((n) => n.note.contains(secretPrivateNote) || n.studentId == giaHanId),
      isFalse,
    );
    await logoutNow();
  });

  test(
    'SEC-01..04 & PAR-05: Cách ly phụ huynh cùng/khác trường, giáo viên ngoài lớp, sửa ID payload & thu hồi token',
    () async {
      final today = SchoolTime.todayKey();

      // SEC-01 & SEC-04: Parent 2 (cùng trường HOANANG-A) thử đọc/ghi dữ liệu con của Parent 1 (Gia Hân).
      await loginAs('parent2');
      expect((await sl<StudentRepository>().getStudentDetail(giaHanId)).failureOrNull, isA<ForbiddenFailure>());
      expect(
        (await sl<AttendanceRepository>().getStudentAttendance(
          giaHanId,
          startDateKey: today,
          endDateKey: today,
        )).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      expect((await sl<DailyCareRepository>().getStudentDailyReports(giaHanId)).failureOrNull, isA<ForbiddenFailure>());
      expect((await sl<TuitionRepository>().getStudentInvoices(giaHanId)).failureOrNull, isA<ForbiddenFailure>());
      expect(
        (await sl<PickupRepository>().createPickup(
          CreatePickupParams(studentId: giaHanId, pickerId: giaHanPickerId, pickupDate: today),
        )).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      final forbiddenStart = nextWeekday(SchoolTime.now(), 14);
      final forbiddenEnd = nextWeekday(forbiddenStart, 1);
      expect(
        (await sl<LeaveRequestRepository>().submitLeaveRequest(
          LeaveRequestDraft(
            studentId: giaHanId,
            startDate: forbiddenStart,
            endDate: forbiddenEnd,
            reason: 'Thử gửi đơn cho trẻ không thuộc quyền',
          ),
        )).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      await logoutNow();

      // SEC-01 (Cross-Tenant): Parent B (HOANANG-B) thử truy cập học sinh của HOANANG-A.
      await loginAs('parent_b', schoolCode: 'HOANANG-B');
      final bDetail = (await sl<StudentRepository>().getStudentDetail(giaHanId)).failureOrNull;
      expect(bDetail, anyOf(isA<ForbiddenFailure>(), isA<NotFoundFailure>()));
      final bInvoices = (await sl<TuitionRepository>().getStudentInvoices(giaHanId)).failureOrNull;
      expect(bInvoices, anyOf(isA<ForbiddenFailure>(), isA<NotFoundFailure>()));
      await logoutNow();

      // SEC-02 & TCH-06: Teacher (Mầm 1 + Lá 1) không thể truy cập lớp Chồi 1 (của teacher2) hoặc endpoint admin/HR.
      await loginAs('teacher');
      expect(
        (await sl<AttendanceRepository>().getClassAttendance(choi1Id, dateKey: today)).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      expect(
        (await sl<PickupRepository>().getClassRoster(classroomId: choi1Id, pickupDate: today)).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      expect((await sl<StudentRepository>().getStudentDetail(minhKhoiId)).failureOrNull, isA<ForbiddenFailure>());
      try {
        await sl<ApiClient>().get('/hr/payroll');
        fail('Giáo viên không được xem bảng lương toàn trường');
      } on AppException catch (e) {
        expect(e.failure, isA<ForbiddenFailure>());
      }
      await logoutNow();

      // SEC-02: Teacher 2 (chỉ Chồi 1) không thể truy cập lớp Mầm 1 hoặc học sinh Gia Hân.
      await loginAs('teacher2');
      expect(
        (await sl<AttendanceRepository>().getClassAttendance(mam1Id, dateKey: today)).failureOrNull,
        isA<ForbiddenFailure>(),
      );
      expect((await sl<StudentRepository>().getStudentDetail(giaHanId)).failureOrNull, isA<ForbiddenFailure>());
      await logoutNow();

      // SEC-03 & PAR-05: Token bị thu hồi sau logout phải bị 401; đăng nhập tài khoản khác không giữ dữ liệu phiên cũ.
      await loginAs('parent');
      final revokedToken = await tokens.readToken();
      expect(revokedToken, isNotNull);
      await logoutNow();

      await tokens.writeToken(revokedToken!);
      final meAfterRevoke = await sl<AuthRepository>().restoreSession();
      expect(meAfterRevoke.isSuccess, isFalse);
      expect(meAfterRevoke.failureOrNull, isA<UnauthorizedFailure>());
      expect(await tokens.readToken(), isNull);
    },
  );

  test(
    'KHOA-01..03: Hồ sơ cá nhân GET/PUT /auth/me/profile, Pickup OTP 6 số end-to-end & Global Logout all=true',
    () async {
      // KHOA-01: Giáo viên đọc & tự cập nhật GET/PUT /auth/me/profile (giữ quyền chỉ đọc trường pháp lý HR).
      await loginAs('teacher');
      final profileBefore = (await sl<PersonalProfileRepository>().getMyProfile()).valueOrNull!;
      expect(profileBefore.username, 'teacher');
      expect(profileBefore.canSelfEditLegalHrFields, isFalse);

      final updatedRes = await sl<PersonalProfileRepository>().updateMyProfile(
        UpdatePersonalProfileInput(
          fullName: profileBefore.fullName.isEmpty ? 'Cô Nguyễn Thị Mai' : profileBefore.fullName,
          phone: '0908887766',
          email: 'gv.mai@hoanang.edu.vn',
          ethnicity: 'Kinh',
          address: 'Số 12 Đường Hoa Nắng',
          bankAccount: profileBefore.employee != null
              ? const PersonalBankAccount(
                  bankName: 'VCB',
                  accountNumber: '007100999888',
                  accountHolder: 'NGUYEN THI MAI',
                )
              : null,
        ),
      );
      expect(updatedRes.isSuccess, isTrue, reason: '${updatedRes.failureOrNull}');
      expect(updatedRes.valueOrNull!.phone, '0908887766');

      // KHOA-02: Giáo viên tìm học sinh qua GET /pickups/students-search?search= & tạo OTP đón hộ.
      final searchRes = await sl<PickupRepository>().searchStudents(search: 'Gia Hân');
      expect(searchRes.isSuccess, isTrue, reason: '${searchRes.failureOrNull}');
      final searchItems = searchRes.valueOrNull!.items;
      expect(searchItems.any((s) => s.id == giaHanId), isTrue);
      expect(searchItems.every((s) => s.id != minhKhoiId), isTrue);

      final otpChallengeRes = await sl<PickupRepository>().requestPickupOtp(
        RequestPickupOtpParams(
          studentId: giaHanId,
          fullName: 'Chú Hùng Đón Hộ',
          phone: '0909112233',
          relationship: 'Người thân',
          identityCardLast4: '4567',
          vehicleType: 'Xe máy',
          vehiclePlate: '59A-999.99',
        ),
      );
      expect(otpChallengeRes.isSuccess, isTrue, reason: '${otpChallengeRes.failureOrNull}');
      final challenge = otpChallengeRes.valueOrNull!;
      expect(challenge.challengeId, isNotEmpty);
      expect(challenge.phoneLast4, '2233');
      await logoutNow();

      // Phụ huynh nhận mã OTP 6 số trong thông báo hệ thống (GET /notifications).
      await loginAs('parent');
      final notifPage = (await sl<NotificationsRepository>().getNotifications(page: 1, limit: 20)).valueOrNull!;
      final otpRegex = RegExp(r'\b(\d{6})\b');
      String? extractedOtp;
      for (final n in notifPage.items) {
        final match = otpRegex.firstMatch(n.message) ?? otpRegex.firstMatch(n.title);
        if (match != null) {
          extractedOtp = match.group(1);
          break;
        }
      }
      expect(extractedOtp, isNotNull, reason: 'Không tìm thấy mã OTP 6 số trong thông báo phụ huynh');
      await logoutNow();

      // Giáo viên nhập mã OTP 6 số -> POST /pickups/pickup-otp/:id/verify -> tạo PickupRecord scheduled (otp)
      // -> xác nhận bàn giao -> hoàn tác để trả trạng thái sạch.
      await loginAs('teacher');
      final verifiedRes = await sl<PickupRepository>().verifyPickupOtp(
        challengeId: challenge.challengeId,
        otp: extractedOtp!,
      );
      expect(verifiedRes.isSuccess, isTrue, reason: '${verifiedRes.failureOrNull}');
      final otpRecord = verifiedRes.valueOrNull!;
      expect(otpRecord.isScheduled, isTrue);
      expect(otpRecord.authorizationMethod, 'otp');

      final confirmRes = await sl<PickupRepository>().confirmPickup(
        ConfirmPickupParams(pickupId: otpRecord.id, vehicleCompared: true, confirmationNote: 'Xác minh OTP Khoa'),
      );
      expect(confirmRes.isSuccess, isTrue, reason: '${confirmRes.failureOrNull}');

      final undoRes = await sl<PickupRepository>().undoHandover(
        pickupId: otpRecord.id,
        reason: 'Hoàn tác sau kiểm thử OTP Khoa',
      );
      expect(undoRes.isSuccess, isTrue, reason: '${undoRes.failureOrNull}');

      // KHOA-03: Đăng xuất tất cả thiết bị (all=true) tăng authVersion và vô hiệu hóa token cũ ngay lập tức.
      final oldToken = await tokens.readToken();
      expect(oldToken, isNotNull);
      await sl<AuthRepository>().logout(allDevices: true);
      expect(await tokens.readToken(), isNull);
      await tokens.writeToken(oldToken!);
      final afterGlobalLogout = await sl<AuthRepository>().restoreSession();
      expect(afterGlobalLogout.isSuccess, isFalse);
      expect(afterGlobalLogout.failureOrNull, isA<UnauthorizedFailure>());
      expect(await tokens.readToken(), isNull);
    },
  );
}
