import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/utils/idempotency.dart';
import 'package:school_mobile/features/accounting_ops/data/mappers/tuition_ops_mapper.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_overview_bloc.dart';
import 'package:school_mobile/features/accounting_ops/presentation/bloc/accountant_pending_queue_bloc.dart';
import 'package:school_mobile/features/classrooms/data/repositories/classroom_repository_impl.dart';
import 'package:school_mobile/features/guard_ops/data/mappers/guard_gate_mapper.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_gate_entities.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_params.dart';
import 'package:school_mobile/features/guard_ops/domain/repositories/guard_ops_repository.dart';
import 'package:school_mobile/features/guard_ops/presentation/bloc/guard_gate_pickup_bloc.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_daily_mapper.dart';
import 'package:school_mobile/features/kitchen_ops/data/mappers/kitchen_menu_mapper.dart';
import 'package:school_mobile/features/leave_requests/data/repositories/leave_request_repository_impl.dart';
import 'package:school_mobile/features/nutrition/data/mappers/nutrition_mapper.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_otp_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_otp_bloc.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_approval_mapper.dart';
import 'package:school_mobile/features/principal_ops/data/mappers/principal_drilldown_mapper.dart';
import 'package:school_mobile/features/profile_requests/data/repositories/profile_request_repository_impl.dart';
import 'package:school_mobile/features/staff_payroll/data/mappers/staff_payroll_mapper.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockGuardRepo extends Mock implements GuardOpsRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

void main() {
  group('G2 Child Allergy, Pickup Roster & Scope Fail-Closed Safety (BIZ-01, BIZ-04, BIZ-05)', () {
    test('BIZ-04-T01: StudentMapper.detail từ chối mảng allergies trộn phần tử hợp lệ + phần tử hỏng hoặc [null]', () {
      expect(
        () => StudentMapper.detail({
          '_id': 'stu-1',
          'fullName': 'Bé Minh An',
          'allergies': [
            {'allergen': 'Sữa bò', 'severity': 'mild'},
            12345, // Phần tử dị ứng phản vệ thứ hai bị hỏng kiểu — cấm lặng lẽ bỏ qua!
          ],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => StudentMapper.detail({
          '_id': 'stu-1',
          'fullName': 'Bé Minh An',
          'allergies': [null],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test(
      'BIZ-04-T02: KitchenDailyMapper.dietaryAlerts đọc đủ dị ứng chuỗi cũ, chống count=0 giả và chặn dữ liệu hỏng',
      () {
        final parsed = KitchenDailyMapper.dietaryAlerts('cls-1', {
          'classroomName': 'Lớp Mầm 1',
          'count': 0,
          'blockedAllergens': ['Đậu phộng'],
          'data': [
            {
              'studentId': 'stu-1',
              'studentName': 'Bé Gia Hân',
              'allergies': ['Đậu phộng', 'Hải sản'],
            },
          ],
        });
        expect(parsed.count, 1);
        expect(parsed.alerts.single.allergies.map((a) => a.allergen).toList(), ['Đậu phộng', 'Hải sản']);

        expect(
          () => KitchenDailyMapper.dietaryAlerts('cls-1', {
            'classroomName': 'Lớp Mầm 1',
            'count': 1,
            'data': ['corrupted-student-row'],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );

        expect(
          () => KitchenDailyMapper.dietaryAlerts('cls-1', {
            'classroomName': 'Lớp Mầm 1',
            'count': 1,
            'data': [
              {
                'studentId': 'stu-1',
                'studentName': 'Bé Gia Hân',
                'allergies': ['Đậu phộng', null],
              },
            ],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );
      },
    );

    test(
      'BIZ-04-T03: NutritionMapper & TeacherHomeMapper chống count=0 giả và fail-closed trên phần tử dị ứng hỏng',
      () {
        final nutritionAlerts = NutritionMapper.dietaryAlerts({
          'classroomName': 'Lớp Chồi 2',
          'count': 0,
          'blockedAllergens': ['Tôm cua'],
          'data': [
            {
              'studentId': 'stu-2',
              'studentName': 'Bé Bảo Nam',
              'allergies': ['Tôm cua'],
            },
          ],
        });
        expect(nutritionAlerts.count, 1);

        expect(
          () => NutritionMapper.dietaryAlerts({
            'classroomName': 'Lớp Chồi 2',
            'count': 1,
            'data': [
              {
                'studentId': 'stu-2',
                'studentName': 'Bé Bảo Nam',
                'allergies': ['Tôm cua', 999],
              },
            ],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );

        expect(
          () => TeacherHomeMapper.dietaryAlerts({
            'classroomName': 'Lớp Chồi 2',
            'count': 1,
            'data': [
              {
                'studentId': 'stu-2',
                'studentName': 'Bé Bảo Nam',
                'allergies': ['Tôm cua', null],
              },
            ],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );
      },
    );

    test(
      'BIZ-01-T01: PickupMapper & GuardGateMapper fail-closed khi roster/pickerOptions/authorizedPickers/OTP hỏng',
      () {
        expect(
          () => PickupMapper.classRoster({
            'pickupDate': '2026-12-08',
            'roster': ['corrupted-roster-entry'],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );

        expect(
          () => GuardGateMapper.studentSummary({
            '_id': 'stu-1',
            'fullName': 'Bé An',
            'authorizedPickers': [null],
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );

        expect(
          () => GuardGateMapper.otpChallenge({
            'data': {'phoneLast4': '1234'},
          }),
          throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
        );
      },
    );

    test(
      'BIZ-05-T01: ProfileRequestRepositoryImpl chặn studentId trắng và chặn rò yêu cầu của học sinh khác',
      () async {
        final client = _MockApiClient();
        final repo = ProfileRequestRepositoryImpl(client);

        final blankList = await repo.getRequests(studentId: '   ');
        expect(blankList.failureOrNull, isA<ValidationFailure>());
        final blankCreate = await repo.createRequest(studentId: ' ', changes: const {'address': '123'});
        expect(blankCreate.failureOrNull, isA<ValidationFailure>());
        verifyZeroInteractions(client);

        when(
          () => client.get(
            '/student-profile-change-requests',
            query: {'studentId': 'stu-child-A'},
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => {
            'success': true,
            'data': [
              {
                '_id': 'req-1',
                'studentId': 'stu-stranger-B',
                'studentName': 'Bé Lạ',
                'changes': {'address': 'Số 1'},
                'status': 'pending',
              },
            ],
          },
        );

        final crossChild = await repo.getRequests(studentId: 'stu-child-A');
        expect(crossChild.failureOrNull, isA<ForbiddenFailure>());
      },
    );

    test('BIZ-05-T02: LeaveRequestRepositoryImpl chặn id đơn hoặc classroomId trắng mà không gọi mạng', () async {
      final client = _MockApiClient();
      final repo = LeaveRequestRepositoryImpl(client);

      final cancelBlank = await repo.cancelLeaveRequest('   ');
      expect(cancelBlank.failureOrNull, isA<ValidationFailure>());

      final attBlank = await repo.getClassAttendanceStatuses(classroomId: '  ', dateKey: '2026-12-08');
      expect(attBlank.failureOrNull, isA<ValidationFailure>());
      verifyZeroInteractions(client);
    });

    test('BIZ-01-T02: PickupMapper.confirmBody gửi identityVerified, Guard/Teacher khóa OTP hết hạn/single-use & 409 reload', () async {
      final confirmJson = PickupMapper.confirmBody(
        const ConfirmPickupParams(
          pickupId: 'pk-1',
          photoCompared: true,
          vehicleCompared: false,
          confirmationNote: 'OK',
        ),
      );
      expect(confirmJson['identityVerified'], isTrue);

      // GuardGatePickupBloc: 409 Conflict phải tự tải lại roster & khóa ghi mới khi unknownOutcome == true
      registerFallbackValue(
        const ConfirmGuardPickupParams(
          pickupId: 'pk-1',
          identityVerified: true,
          photoCompared: false,
          vehicleCompared: false,
        ),
      );
      registerFallbackValue(
        const GuardRequestOtpParams(studentId: 'stu-1', fullName: 'Chú Hùng', relationship: 'Chú', phone: '0901234567'),
      );
      final guardRepo = _MockGuardRepo();
      when(() => guardRepo.getPickupClassrooms(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success([GuardClassroom(id: 'cls-1', name: 'Mầm 1')]));
      when(
        () => guardRepo.getGateEvents(
          dateKey: any(named: 'dateKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardGateEvent>[]));
      when(
        () => guardRepo.searchGuardStudents(
          search: any(named: 'search'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardStudentSummary>[]));
      when(
        () => guardRepo.getPickupRoster(
          classroomId: 'cls-1',
          pickupDate: '2026-12-08',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(
          GuardPickupRoster(classroomId: 'cls-1', classroomName: 'Mầm 1', pickupDate: '2026-12-08'),
        ),
      );
      when(
        () => guardRepo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<GuardPickupRecord>[]));
      var confirmCalls = 0;
      when(() => guardRepo.confirmPickup(any())).thenAnswer((_) async {
        confirmCalls++;
        if (confirmCalls == 1) return const Result.failure(ConflictFailure(message: 'Đã bàn giao'));
        return const Result.failure(TimeoutFailure(isMutation: true));
      });

      final now = DateTime.utc(2026, 12, 8, 9, 0);
      final guardBloc = GuardGatePickupBloc(guardRepo, clock: () => now);
      addTearDown(guardBloc.close);

      // Mutations require a successfully loaded current school day.
      guardBloc.add(const GuardGateStarted());
      await guardBloc.stream.firstWhere((state) => state.status == LoadStatus.success);
      verify(
        () => guardRepo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);

      // 1) 409 Conflict tự động tải lại danh sách đón
      guardBloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pk-1',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      verify(
        () => guardRepo.getScheduledPickups(
          pickupDate: any(named: 'pickupDate'),
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);

      // 2) Timeout bật unknownOutcome -> chặn cứng lệnh ghi tiếp theo cho tới khi đối soát
      guardBloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pk-2',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(guardBloc.state.unknownOutcome, isTrue);

      guardBloc.add(
        const GuardGatePickupConfirmed(
          pickupId: 'pk-3',
          identityVerified: true,
          requiresPhoto: false,
          requiresVehicle: false,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(confirmCalls, 2, reason: 'Khi unknownOutcome=true không được gọi confirmPickup lần 3');

      // 3) Guard OTP hết hạn ở client bị chặn không gọi verifyPickupOtp
      final guardBloc2 = GuardGatePickupBloc(guardRepo, clock: () => now);
      addTearDown(guardBloc2.close);
      guardBloc2.add(const GuardGateStarted());
      await guardBloc2.stream.firstWhere((state) => state.status == LoadStatus.success);
      when(() => guardRepo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          GuardPickupOtpChallenge(
            challengeId: 'ch-expired',
            expiresAt: now.subtract(const Duration(seconds: 1)),
            phoneLast4: '4567',
          ),
        ),
      );
      guardBloc2.add(
        const GuardGateOtpRequested(
          GuardRequestOtpParams(studentId: 'stu-1', fullName: 'Chú Hùng', relationship: 'Chú', phone: '0901234567'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(guardBloc2.state.otpChallenge?.challengeId, 'ch-expired');
      verify(() => guardRepo.requestPickupOtp(any())).called(1);
      guardBloc2.add(const GuardGateOtpVerified(challengeId: 'ch-expired', otp: '123456'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      verifyNever(
        () => guardRepo.verifyPickupOtp(
          challengeId: any(named: 'challengeId'),
          otp: any(named: 'otp'),
        ),
      );

      // 4) TeacherPickupOtpBloc: OTP single-use (không gọi verify lần 2 sau khi đã SubmitStatus.success)
      final pickupRepo = _MockPickupRepo();
      registerFallbackValue(
        const RequestPickupOtpParams(studentId: 'stu-1', fullName: 'Bác Lan', relationship: 'Bác', phone: '0909998888'),
      );
      when(() => pickupRepo.requestPickupOtp(any())).thenAnswer(
        (_) async => Result.success(
          PickupOtpChallenge(challengeId: 'ch-ok', expiresAt: now.add(const Duration(minutes: 5)), phoneLast4: '8888'),
        ),
      );
      var teacherVerifyCalls = 0;
      when(
        () => pickupRepo.verifyPickupOtp(
          challengeId: any(named: 'challengeId'),
          otp: any(named: 'otp'),
        ),
      ).thenAnswer((_) async {
        teacherVerifyCalls++;
        return const Result.success(
          PickupRecord(
            id: 'pk-otp',
            studentId: 'stu-1',
            studentName: 'Bé An',
            className: 'Mầm 1',
            pickupDate: '2026-12-08',
            expectedPickupTime: '',
            picker: PickerInfo(fullName: 'Bác Lan'),
            status: 'scheduled',
            note: '',
            confirmationNote: '',
            confirmedByName: '',
            cancellationReason: '',
          ),
        );
      });

      final teacherOtpBloc = TeacherPickupOtpBloc(
        searchStudents: SearchPickupStudents(pickupRepo),
        requestOtp: RequestPickupOtp(pickupRepo),
        verifyOtp: VerifyPickupOtp(pickupRepo),
        now: () => now,
      );
      addTearDown(teacherOtpBloc.close);
      teacherOtpBloc.add(
        const TeacherPickupOtpRequested(
          RequestPickupOtpParams(studentId: 'stu-1', fullName: 'Bác Lan', relationship: 'Bác', phone: '0909998888'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      teacherOtpBloc.add(const TeacherPickupOtpVerified('654321'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(teacherOtpBloc.state.verifyStatus, SubmitStatus.success);
      teacherOtpBloc.add(const TeacherPickupOtpVerified('654321'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(teacherVerifyCalls, 1, reason: 'OTP đã xác minh thành công phải single-use');
    });

    test('BIZ-03-T01: isPeriodClosed fail-closed khi periodInfo==null và các mapper tài chính/lương chặn số lẻ/âm', () {
      expect(AccountantOverviewState().isPeriodClosed, isTrue);
      expect(AccountantPendingQueueState().isPeriodClosed, isTrue);

      expect(
        () => StaffPayrollMapper.payrollSlip({
          '_id': 'pay-1',
          'month': 12,
          'year': 2026,
          'baseSalary': 8000000,
          'netSalary': 8000000,
          'allowances': 15000.75,
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => StaffPayrollMapper.payrollSlip({
          '_id': 'pay-1',
          'month': 12,
          'year': 2026,
          'baseSalary': 8000000,
          'netSalary': 8000000,
          'deductions': 1e25,
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => TuitionOpsMapper.invoiceFromJson({'_id': 'inv-1', 'totalAmount': 50000.5}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => TuitionOpsMapper.invoiceFromJson({'_id': 'inv-1', 'totalAmount': 50000, 'paidAmount': -100}),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => TuitionOpsMapper.invoicePageFromJson({
          'data': ['corrupted-invoice-row'],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => PersonalProfileMapper.fromData({
          'user': {'_id': 'u-1', 'username': 'gv1', 'role': 'teacher'},
          'employee': {
            '_id': 'emp-1',
            'salarySummary': {'baseSalary': -100},
          },
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test('BIZ-04-T04: ClassroomRepositoryImpl, KitchenMenuMapper & Principal mappers chặn phần tử dị ứng hỏng', () {
      expect(
        () => ClassroomRepositoryImpl.mapDietaryAlertMap({
          'data': [
            {
              'studentId': 'stu-1',
              'allergies': ['Sữa bò', null],
            },
          ],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => KitchenMenuMapper.checkAllergiesResponse({
          'warnings': ['corrupted-warning'],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => PrincipalDrilldownMapper.menuDetailFromJson({
          '_id': 'menu-1',
          'allergyWarnings': [null],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );

      expect(
        () => PrincipalApprovalMapper.weeklyMenuFromJson({
          '_id': 'menu-1',
          'allergyWarnings': [123],
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    test('NET-03-T01: PreferencesMigrator quét sạch cả khóa nhạy cảm legacy dùng gạch dưới/gạch ngang', () async {
      SharedPreferences.setMockInitialValues({
        'settings.locale': 'en',
        'access_token': 'legacy-jwt',
        'pickup_otp': '123456',
        'student_profile': '{"name":"An"}',
        'bhyt_code': 'TE1797938123456',
      });
      final prefs = await SharedPreferences.getInstance();
      await PreferencesMigrator.migrate(prefs);

      expect(prefs.getString('settings.locale'), 'en');
      expect(prefs.containsKey('access_token'), isFalse);
      expect(prefs.containsKey('pickup_otp'), isFalse);
      expect(prefs.containsKey('student_profile'), isFalse);
      expect(prefs.containsKey('bhyt_code'), isFalse);
    });

    test('BIZ-03-T02: IdempotencyKeySlot giữ nguyên khóa khi retry cùng payload và xoay khóa mới khi sửa payload', () {
      var seq = 0;
      final slot = IdempotencyKeySlot(generator: () => 'uuid-v4-${++seq}');
      final first = slot.resolveForPayload('inv-1|500000|bank_transfer|TXN1|');
      final retrySame = slot.resolveForPayload('inv-1|500000|bank_transfer|TXN1|');
      final editedAmount = slot.resolveForPayload('inv-1|600000|bank_transfer|TXN1|');
      final retryEdited = slot.resolveForPayload('inv-1|600000|bank_transfer|TXN1|');

      expect(first, 'uuid-v4-1');
      expect(retrySame, 'uuid-v4-1');
      expect(editedAmount, 'uuid-v4-2');
      expect(retryEdited, 'uuid-v4-2');

      final pinned = IdempotencyKeySlot(pinnedKey: 'pinned-key', generator: () => 'unused');
      expect(pinned.resolveForPayload('p1'), 'pinned-key');
      expect(pinned.resolveForPayload('p2'), 'pinned-key');
    });
  });
}
