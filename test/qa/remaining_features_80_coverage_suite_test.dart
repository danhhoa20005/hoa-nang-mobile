import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/widgets/app_states.dart';
import 'package:school_mobile/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/parent_care_timeline.dart';
import 'package:school_mobile/features/daily_care/presentation/widgets/sleep_time_helper.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_attendance_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_internal_audit_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_staffing_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_inventory_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_ops_resource_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/entities/kitchen_safety_entities.dart';
import 'package:school_mobile/features/kitchen_ops/domain/repositories/kitchen_ops_repository.dart';
import 'package:school_mobile/features/kitchen_ops/presentation/bloc/chef_safety_inventory_bloc.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_page.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/domain/repositories/staff_payroll_repository.dart';
import 'package:school_mobile/features/staff_payroll/domain/usecases/staff_payroll_usecases.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/staff_leave_form_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/payroll_page.dart';
import 'package:school_mobile/features/staff_tasks/data/repositories/staff_tasks_repository_impl.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_timekeeping/data/repositories/staff_timekeeping_repository_impl.dart';
import 'package:school_mobile/features/staff_timekeeping/domain/entities/staff_timekeeping_entities.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/bloc/my_timesheets_bloc.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/pages/timesheets_page.dart';
import 'package:school_mobile/features/staff_timekeeping/presentation/widgets/schedule_shift_detail_sheet.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockParentCareBloc extends MockBloc<ParentCareEvent, ParentCareState> implements ParentCareBloc {}

class _MockPersonalProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState>
    implements PersonalProfileBloc {}

class _MockMyPayrollBloc extends MockBloc<MyPayrollEvent, MyPayrollState> implements MyPayrollBloc {}

class _MockMyTimesheetsBloc extends MockBloc<MyTimesheetsEvent, MyTimesheetsState> implements MyTimesheetsBloc {}

class _MockStaffPayrollRepo extends Mock implements StaffPayrollRepository {}

class _MockKitchenOpsRepo extends Mock implements KitchenOpsRepository {}

Widget _wrap(Widget child, {Locale locale = const Locale('vi')}) => MaterialApp(
  locale: locale,
  theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreateStaffLeaveInput(
        employeeId: 'e1',
        leaveType: StaffLeaveType.annual,
        startDate: '2026-12-10',
        endDate: '2026-12-11',
        reason: 'Nghỉ phép năm hợp lệ',
      ),
    );
  });

  group('T058.1 — students & chat repositories + domain value objects (>=80% LCOV)', () {
    test(
      'StudentRepositoryImpl enforces post-mutation studentId check, blank input validation & header forwarding',
      () async {
        final api = _MockApiClient();
        when(() => api.baseOrigin).thenReturn(Uri.parse('https://api.kindexa.vn'));
        final repo = StudentRepositoryImpl(api);

        expect((await repo.getClassStudents(classroomId: '  ')).failureOrNull, isNotNull);
        expect((await repo.getStudentDetail('')).failureOrNull, isNotNull);
        expect((await repo.getStudentTransferHistory(' ')).failureOrNull, isNotNull);
        expect((await repo.deleteGrowthRecord('s1', ' ')).failureOrNull, isNotNull);
        expect((await repo.deleteVaccination('s1', ' ')).failureOrNull, isNotNull);
        expect(
          (await repo.updateStudentByTeacher(' ', const UpdateStudentTeacherInput(notes: 'x'))).failureOrNull,
          isNotNull,
        );

        // Post-mutation ID mismatch fail-closed
        when(() => api.put('/students/s1', body: any(named: 'body'))).thenAnswer(
          (_) async => {
            'data': {'_id': 's-WRONG', 'fullName': 'Bé Khác'},
          },
        );
        final mismatch = await repo.updateStudentByTeacher('s1', const UpdateStudentTeacherInput(notes: 'Ghi chú'));
        expect(mismatch.failureOrNull, isA<MalformedResponseFailure>());

        // Idempotency-Key header forwarded on createStudent
        Map<String, String>? sentHeaders;
        when(
          () => api.post(
            '/students',
            body: any(named: 'body'),
            headers: any(named: 'headers'),
          ),
        ).thenAnswer((inv) async {
          sentHeaders = inv.namedArguments[#headers] as Map<String, String>?;
          return {
            'data': {'_id': 's-created', 'fullName': 'Bé An', 'classroomId': 'c1', 'className': 'Mầm 1'},
          };
        });
        const input = CreateStudentInput(
          classroomId: 'c1',
          fullName: 'Bé An',
          birthDateIso: '2022-05-10',
          gender: 'female',
          studentCode: '201',
          healthInsuranceCode: 'DN123',
          bloodType: 'O',
          address: 'Q1',
          nationality: 'VN',
          ethnicity: 'Kinh',
          birthPlace: 'HCM',
          notes: 'Ngoan',
          parents: [
            StudentParentContact(
              fullName: 'Mẹ An',
              phone: '0901234567',
              email: 'me@kindexa.vn',
              relationship: 'mother',
              isPrimary: true,
            ),
          ],
        );
        final keyed = input.withIdempotencyKey('stu-create-idem-key-0001');
        expect(keyed.props, isNotEmpty);
        final created = await repo.createStudent(keyed);
        expect(created.isSuccess, isTrue);
        expect(sentHeaders?['Idempotency-Key'], 'stu-create-idem-key-0001');

        // GrowthRecord, VaccinationRecord, AuthorizedPicker value equality
        const picker = AuthorizedPicker(
          id: 'p1',
          fullName: 'Bố An',
          phone: '0901234568',
          relationship: 'Bố',
          hasIdentityCard: true,
          photoUrl: 'https://api.kindexa.vn/p1.jpg',
          vehicleType: 'Ô tô',
          vehiclePlate: '51A-123.45',
        );
        final growth = GrowthRecord(
          id: 'g1',
          date: DateTime(2026, 12),
          month: '2026-12',
          heightCm: 98,
          weightKg: 15.2,
          bmi: 15.8,
          nutritionStatus: 'normal',
          note: 'Tốt',
        );
        final vax = VaccinationRecord(
          id: 'v1',
          name: 'Sởi',
          doseNumber: 2,
          date: DateTime(2026, 10),
          facility: 'VNVC',
          note: 'Đủ mũi',
        );
        const upsertG = UpsertGrowthRecordInput(month: '2026-12', weightKg: 15.2, heightCm: 98, note: 'OK');
        const createV = CreateVaccinationInput(
          vaccineName: 'Cúm',
          doseNumber: 1,
          vaccinatedDateIso: '2026-11-01',
          facility: 'TYT',
          note: 'OK',
        );
        expect(picker.props, isNotEmpty);
        expect(growth.props, isNotEmpty);
        expect(vax.props, isNotEmpty);
        expect(upsertG.toJson()['month'], '2026-12');
        expect(createV.toJson()['vaccineName'], 'Cúm');
      },
    );

    test(
      'ChatRepositoryImpl executes safety moderation (reportMessage, getBlockedUserIds, setUserBlocked) & chat events',
      () async {
        final api = _MockApiClient();
        final repo = ChatRepositoryImpl(api);

        when(() => api.post('/chat/reports', body: any(named: 'body'))).thenAnswer((_) async => {'success': true});
        when(() => api.get('/chat/blocks', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => {
            'data': [
              {'blockedUserId': '65f0c9b7e4b0a1c2d3e4f501'},
            ],
          },
        );
        when(() => api.post('/chat/blocks', body: any(named: 'body'))).thenAnswer((_) async => {'success': true});
        when(() => api.delete('/chat/blocks/65f0c9b7e4b0a1c2d3e4f501')).thenAnswer((_) async => {'success': true});
        when(() => api.patch('/chat/conversations/c1/archive', body: any(named: 'body')))
            .thenAnswer((_) async => {'archived': true});
        when(() => api.patch('/chat/conversations/c1/read', body: any(named: 'body')))
            .thenAnswer((_) async => {'unreadCount': 0});
        when(() => api.post('/chat/conversations', body: any(named: 'body')))
            .thenAnswer((_) async => {'data': <String, Object?>{}});

        expect(
          (await repo.reportMessage(
            conversationId: 'c1',
            messageId: 'm1',
            reason: 'harassment',
            note: 'Ghi chú',
          )).valueOrNull,
          isTrue,
        );
        expect((await repo.getBlockedUserIds()).valueOrNull, {'65f0c9b7e4b0a1c2d3e4f501'});
        expect(
          (await repo.setUserBlocked(
            blockedUserId: '65f0c9b7e4b0a1c2d3e4f501',
            conversationId: 'c1',
            blocked: true,
          )).valueOrNull,
          isTrue,
        );
        expect(
          (await repo.setUserBlocked(blockedUserId: '65f0c9b7e4b0a1c2d3e4f501', blocked: false)).valueOrNull,
          isFalse,
        );
        expect((await repo.setArchived('c1', archived: true)).valueOrNull, isTrue);
        expect((await repo.markRead('c1', upTo: 'm1')).valueOrNull, 0);
        expect(
          (await repo.openConversation(userId: 'u1', studentId: 's1')).failureOrNull,
          isA<MalformedResponseFailure>(),
        );

        // Exercise ChatThreadEvent props
        expect(const ChatThreadStarted(conversationId: 'c1', myUserId: 'u1').props, ['c1', 'u1']);
        expect(const ChatMessageSubmitted('hello').props, ['hello']);
        expect(const ChatMessageRetried('local-1').props, ['local-1']);
        expect(const ChatFailedMessageDiscarded('local-1').props, ['local-1']);
        expect(const ChatMessageEdited('m1', 'edited').props, ['m1', 'edited']);
        expect(const ChatMessageDeleted('m1').props, ['m1']);
        expect(const ChatMessageReported('m1', reason: 'spam', note: 'n').props, ['m1', 'spam', 'n']);
        expect(const ChatThreadExternalInvalidated(conversationId: 'c1').props, ['c1']);
        expect(const ChatThreadVisibilityChanged(visible: false).props, [false]);
        expect(const ChatConversationArchived(archived: true).props, [true]);
        expect(const ChatUserBlockToggled(blockedUserId: 'u2', blocked: true, reason: 'spam').props, [
          'u2',
          true,
          'spam',
        ]);
      },
    );
  });

  group('T058.2 — staff_tasks, pickups, personal_profile & staff_payroll (>=80% LCOV)', () {
    test('StaffTasksRepositoryImpl & PrincipalTask status/priority/history/department labels', () async {
      final api = _MockApiClient();
      final repo = StaffTasksRepositoryImpl(api);

      for (final s in [...PrincipalTaskStatus.filterableValues, PrincipalTaskStatus.unknown]) {
        expect(PrincipalTaskStatus.fromApi(s.apiValue), s);
        expect(s.label, isNotEmpty);
      }
      for (final p in PrincipalTaskPriority.values) {
        expect(PrincipalTaskPriority.fromApi(p.name), p);
        expect(p.label, isNotEmpty);
      }
      for (final act in [
        'created',
        'assigned',
        'accepted',
        'progress_updated',
        'completed',
        'reviewed',
        'reopened',
        'custom',
      ]) {
        expect(PrincipalTaskHistoryItem(action: act, actorName: 'HT').actionLabel, isNotEmpty);
      }
      for (final dept in ['hr', 'accountant', 'chef', 'guard', 'teacher', 'other']) {
        expect(PrincipalTask.departmentLabel(dept, 'vi'), isNotEmpty);
        expect(PrincipalTask.departmentLabel(dept, 'en'), isNotEmpty);
      }
      for (final src in [
        'refund',
        'operating_expense',
        'leave',
        'payroll',
        'recruitment',
        'profile_change',
        'incident',
        'general',
        'x',
      ]) {
        expect(PrincipalTask.sourceTypeLabel(src, 'vi'), isNotEmpty);
      }

      final taskJson = {
        '_id': 't1',
        'title': 'Kiểm tra sổ quỹ',
        'description': 'Đối soát cuối tháng',
        'department': 'accountant',
        'status': 'in_progress',
        'priority': 'high',
      };
      when(
        () => api.get(
          '/reports/principal-tasks',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [taskJson],
        },
      );
      when(
        () => api.get(
          '/reports/principal-tasks/staff',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'u1', 'fullName': 'Kế toán A', 'role': 'accountant'},
          ],
        },
      );
      when(() => api.post('/reports/principal-tasks', body: any(named: 'body')))
          .thenAnswer((_) async => {'data': taskJson});
      when(() => api.patch('/reports/principal-tasks/t1/status', body: any(named: 'body'))).thenAnswer(
        (_) async => {
          'data': {...taskJson, 'status': 'completed'},
        },
      );

      expect(
        (await repo.listTasks(
          department: 'accountant',
          status: PrincipalTaskStatus.inProgress,
          priority: 'high',
        )).valueOrNull,
        hasLength(1),
      );
      expect((await repo.listDepartmentStaff(department: 'accountant')).valueOrNull, hasLength(1));
      expect(
        (await repo.createTask(
          title: 'Kiểm tra sổ quỹ',
          department: 'accountant',
          description: 'Chi tiết',
          assignedTo: 'u1',
          dueDate: DateTime(2026, 12, 15),
          priority: PrincipalTaskPriority.high,
        )).isSuccess,
        isTrue,
      );
      expect(
        (await repo.updateTaskStatus(
          taskId: 't1',
          status: PrincipalTaskStatus.completed,
          note: 'Đã xong',
          resultNote: 'Khớp 100%',
        )).isSuccess,
        isTrue,
      );
    });

    test('Pickups OTP entities, PickupRecord predicates & TeacherPickupEvent value semantics', () {
      const masked = PickupMaskedPicker(
        id: 'mp1',
        fullName: 'Ông Nội',
        relationship: 'Ông',
        phoneLast4: '8899',
        identityCardLast4: '1234',
        vehicleType: 'Xe máy',
        vehiclePlate: '59X1-999.99',
      );
      const searchItem = PickupStudentSearchItem(
        id: 's1',
        fullName: 'Bé Gia Hân',
        studentCode: '201',
        classroomId: 'c1',
        className: 'Mầm 1',
        emergencyContactName: 'Mẹ',
        emergencyContactRelation: 'Mẹ',
        emergencyPhoneLast4: '1122',
        authorizedPickers: [masked],
      );
      const page = PickupStudentSearchPage(items: [searchItem], page: 1, total: 1, totalPages: 1);
      const otpReq = RequestPickupOtpParams(
        studentId: 's1',
        fullName: 'Bác Hai',
        phone: '0908887776',
        relationship: 'Bác',
        identityCardLast4: '5678',
        vehicleType: 'Ô tô',
        vehiclePlate: '51G-111.22',
      );
      final challenge = PickupOtpChallenge(
        challengeId: 'ch1',
        expiresAt: DateTime.utc(2026, 12, 9, 10),
        phoneLast4: '1122',
        message: 'Đã gửi OTP',
      );
      expect(page.props, isNotEmpty);
      expect(otpReq.props, isNotEmpty);
      expect(challenge.props, isNotEmpty);

      const picker = PickerInfo(pickerId: 'p1', fullName: 'Mẹ', vehiclePlate: '51A-001');
      expect(picker.hasVehicle, isTrue);
      const rec = PickupRecord(
        id: 'r1',
        studentId: 's1',
        pickupDate: '2026-12-09',
        picker: picker,
        status: 'confirmed',
      );
      expect(rec.isConfirmed, isTrue);
      expect(rec.isScheduled, isFalse);
      expect(rec.isCancelled, isFalse);

      expect(const TeacherPickupClassChanged('c1').props, ['c1']);
      expect(const TeacherPickupDateChanged('2026-12-09').props, ['2026-12-09']);
      expect(const TeacherPickupFilterChanged(PickupRosterFilter.departed).props, [PickupRosterFilter.departed]);
      expect(const TeacherPickupSearchChanged('Hân').props, ['Hân']);
      expect(const TeacherPickupUndoRequested(pickupId: 'r1', reason: 'Nhầm học sinh').props, ['r1', 'Nhầm học sinh']);
    });

    test('PersonalProfile entities & StaffLeaveFormBloc validation/error/submit lifecycle', () async {
      const fam = PersonalFamilyInfo(
        maritalStatus: 'married',
        spouseName: 'Nguyễn Văn B',
        spousePhone: '0901112223',
        childrenCount: 2,
        emergencyContactName: 'Nguyễn Văn B',
        emergencyContactRelation: 'Chồng',
        emergencyContactPhone: '0901112223',
        familyNote: 'Ghi chú',
      );
      const bank = PersonalBankAccount(bankName: 'VCB', accountNumber: '0071000', accountHolder: 'NGUYEN THI A');
      final emp = PersonalEmployeeInfo(
        id: 'e1',
        employeeCode: '103',
        campus: 'CS1',
        departmentName: 'Chuyên môn',
        position: 'teacher',
        status: 'active',
        startDate: DateTime(2024, 9, 1),
        contractType: 'indefinite',
        contractNumber: 'HD-01',
        degree: 'university',
        major: 'Sư phạm Mầm non',
        institution: 'ĐHSP',
        graduationYear: 2022,
        baseSalary: 9500000,
        bankAccount: bank,
      );
      final profile = PersonalProfile(
        userId: 'u1',
        username: 'teacher',
        role: 'teacher',
        fullName: 'Cô Giáo A',
        gender: 'female',
        birthDate: DateTime(1998, 4, 15),
        phone: '0903334445',
        email: 'a@kindexa.vn',
        address: 'TP.HCM',
        hometown: 'Đà Nẵng',
        idCard: '079198000111',
        idCardIssueDate: DateTime(2021, 5, 1),
        idCardIssuePlace: 'Cục CSQLHC',
        taxCode: '800111222',
        socialInsuranceNumber: '7912345678',
        familyInfo: fam,
        employee: emp,
        assignedClassrooms: const [ProfileLinkItem(id: 'c1', title: 'Mầm 1', subtitle: '2026-2027')],
      );
      const updateInput = UpdatePersonalProfileInput(
        fullName: 'Cô Giáo A',
        phone: '0903334445',
        email: 'a@kindexa.vn',
        gender: 'female',
        birthDateKey: '1998-04-15',
        address: 'TP.HCM',
        hometown: 'Đà Nẵng',
        familyInfo: fam,
        bankAccount: bank,
      );
      expect(fam.hasAny, isTrue);
      expect(bank.hasAny, isTrue);
      expect(profile.props, isNotEmpty);
      expect(updateInput.props, isNotEmpty);

      // StaffLeaveFormBloc validation + missing employee + valid submission
      final payrollRepo = _MockStaffPayrollRepo();
      when(() => payrollRepo.getMyLeaveRequests(cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          MyStaffLeaveData(
            employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Giáo A', employeeCode: '103'),
            requests: [],
          ),
        ),
      );
      when(() => payrollRepo.createLeaveRequest(any())).thenAnswer(
        (_) async => Result.success(
          StaffLeaveRequest(
            id: 'lv1',
            leaveType: StaffLeaveType.annual,
            startDate: DateTime(2026, 12, 12),
            endDate: DateTime(2026, 12, 13),
            totalDays: 2,
            reason: 'Nghỉ phép gia đình hợp lệ',
            status: 'pending',
          ),
        ),
      );

      final leaveBloc = StaffLeaveFormBloc(
        getMyLeaveRequests: GetMyStaffLeaveRequests(payrollRepo),
        createLeaveRequest: CreateStaffLeaveRequest(payrollRepo),
      )..add(const StaffLeaveFormStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(leaveBloc.state.employeeStatus, LoadStatus.success);

      // End date before start date -> INVALID_DATE_RANGE
      leaveBloc.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.annual,
          startDate: DateTime(2026, 12, 15),
          endDate: DateTime(2026, 12, 12),
          reason: 'Nghỉ phép hợp lệ',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(leaveBloc.state.submitStatus, SubmitStatus.failure);

      // Reason too short -> INVALID_REASON_LENGTH
      leaveBloc
        ..add(const StaffLeaveFormUnknownCleared())
        ..add(
          StaffLeaveFormSubmitted(
            leaveType: StaffLeaveType.sick,
            startDate: DateTime(2026, 12, 12),
            endDate: DateTime(2026, 12, 13),
            reason: 'Ốm',
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(leaveBloc.state.submitStatus, SubmitStatus.failure);

      // Valid submit -> SubmitStatus.success
      leaveBloc.add(
        StaffLeaveFormSubmitted(
          leaveType: StaffLeaveType.annual,
          startDate: DateTime(2026, 12, 12),
          endDate: DateTime(2026, 12, 13),
          reason: 'Nghỉ phép gia đình hợp lệ',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(leaveBloc.state.submitStatus, SubmitStatus.success);
      await leaveBloc.close();
    });

    testWidgets(
      'PersonalProfileView, PersonalProfileEditPage & PayrollView render loaded, privacy toggle & period step',
      (tester) async {
        final profileBloc = _MockPersonalProfileBloc();
        const profile = PersonalProfile(
          userId: 'u1',
          username: 'teacher',
          role: 'teacher',
          fullName: 'Cô Giáo Minh',
          phone: '0903334445',
          email: 'minh@kindexa.vn',
          idCard: '079198000999',
          employee: PersonalEmployeeInfo(
            id: 'e1',
            employeeCode: '103',
            departmentName: 'Tổ Mầm',
            position: 'teacher',
            baseSalary: 9500000,
            bankAccount: PersonalBankAccount(bankName: 'VCB', accountNumber: '007199998888', accountHolder: 'CO MINH'),
          ),
        );
        when(() => profileBloc.state).thenReturn(
          PersonalProfileState(status: LoadStatus.success, profile: profile, lastUpdated: DateTime(2026, 12, 9, 8)),
        );

        await tester.pumpWidget(
          _wrap(BlocProvider<PersonalProfileBloc>.value(value: profileBloc, child: const PersonalProfileView())),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Cô Giáo Minh'), findsWidgets);

        // Render PersonalProfileEditPage directly
        await tester.pumpWidget(
          _wrap(
            BlocProvider<PersonalProfileBloc>.value(
              value: profileBloc,
              child: const PersonalProfileEditPage(initial: profile),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsWidgets);

        // Render PayrollView with slip & step month selector
        final payrollBloc = _MockMyPayrollBloc();
        const slip = PayrollSlip(
          id: 'pay1',
          month: 12,
          year: 2026,
          baseSalary: 9000000,
          netSalary: 10200000,
          actualWorkDays: 26,
          standardWorkDays: 26,
          allowances: PayrollAllowances(position: 1000000, lunch: 700000),
          deductions: PayrollDeductions(insurance: 500000),
          grossSalary: 10700000,
          status: 'paid',
        );
        when(() => payrollBloc.state).thenReturn(
          MyPayrollState(
            status: LoadStatus.success,
            month: 12,
            year: 2026,
            employee: const StaffEmployeeInfo(id: 'e1', fullName: 'Cô Giáo Minh', employeeCode: '103'),
            payroll: slip,
            lastUpdated: DateTime(2026, 12, 9, 8),
          ),
        );
        await tester.pumpWidget(
          _wrap(BlocProvider<MyPayrollBloc>.value(value: payrollBloc, child: const PayrollView())),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.chevron_left));
        await tester.pump();
        verify(() => payrollBloc.add(const MyPayrollRequested(month: 11, year: 2026))).called(1);
      },
    );
  });

  group('T058.3 — daily_care & staff_timekeeping widgets, repositories & entities (>=80% LCOV)', () {
    testWidgets(
      'ParentCareTimeline, CareDateFilterStrip & SleepTimeRangeSheet cover empty, error, populated & validation flows',
      (tester) async {
        expect(
          formatSleepDuration(const TimeOfDay(hour: 12, minute: 0), const TimeOfDay(hour: 14, minute: 15), 'vi'),
          isNotNull,
        );
        expect(
          formatSleepDuration(const TimeOfDay(hour: 14, minute: 0), const TimeOfDay(hour: 12, minute: 0), 'vi'),
          isNull,
        );

        final careBloc = _MockParentCareBloc();
        const childNoClass = StudentSummary(id: 's1', fullName: 'Bé Gia Hân');
        DateTime fixedClock() => DateTime(2026, 12, 9, 10);

        // 1. Populated timeline with source error cards + no-classroom notice
        final populatedState = ParentCareState(
          studentId: 's1',
          status: LoadStatus.success,
          filterDateKey: null,
          filterInitialized: true,
          classFailure: const NetworkFailure(),
          personalFailure: const ServerFailure(),
          lastUpdated: DateTime(2026, 12, 9, 9, 30),
          personalReports: const [
            StudentDailyReport(
              id: 'dr1',
              dateKey: '2026-12-09',
              recordedByName: 'Cô Lan',
              content: CareContent(
                activities: 'Xếp hình gỗ sáng tạo',
                meals: 'Ăn hết suất cháo cá hồi',
                sleep: '12:00 – 14:00 (2 giờ 0 phút)',
                health: 'Bình thường, vui vẻ',
              ),
            ),
          ],
          classReports: const [
            ClassCareReport(
              id: 'cr1',
              classroomId: 'c1',
              className: 'Mầm 1',
              dateKey: '2026-12-09',
              recordedByName: 'Cô Lan',
              studentNotes: [StudentCareNote(studentId: 's1', note: 'Bé uống nhiều nước')],
              content: CareContent(activities: 'Tập thể dục sáng'),
            ),
          ],
        );
        when(() => careBloc.state).thenReturn(populatedState);

        String? selectedFilter = '2026-12-05';
        var pickTapped = false;
        await tester.pumpWidget(
          _wrap(
            BlocProvider<ParentCareBloc>.value(
              value: careBloc,
              child: Scaffold(
                body: Column(
                  children: [
                    CareDateFilterStrip(
                      selectedDateKey: selectedFilter,
                      onSelected: (next) => selectedFilter = next,
                      onPickDate: () => pickTapped = true,
                      clock: fixedClock,
                    ),
                    Expanded(
                      child: ParentCareTimeline(child: childNoClass, state: populatedState, clock: fixedClock),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Xếp hình gỗ sáng tạo'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('care_filter_today')));
        expect(selectedFilter, '2026-12-09');
        await tester.tap(find.byKey(const ValueKey('care_filter_pick_date')));
        expect(pickTapped, isTrue);

        // 2. Today empty state
        const emptyTodayState = ParentCareState(
          studentId: 's1',
          status: LoadStatus.success,
          filterDateKey: '2026-12-09',
          filterInitialized: true,
        );
        await tester.pumpWidget(
          _wrap(
            BlocProvider<ParentCareBloc>.value(
              value: careBloc,
              child: Scaffold(
                body: ParentCareTimeline(
                  child: const StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1'),
                  state: emptyTodayState,
                  clock: fixedClock,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 3. SleepTimeRangeSheet validation when applying without picking start/end
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showSleepTimeRangeSheet(ctx),
                  child: const Text('OPEN_SLEEP_SHEET'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OPEN_SLEEP_SHEET'));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.check_rounded));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
      },
    );

    test('StaffTimekeepingRepositoryImpl & AttendanceAdjustmentItem / MyStaffingData domain rules', () async {
      final api = _MockApiClient();
      final repo = StaffTimekeepingRepositoryImpl(api);

      final corr = TimekeepingCorrection(
        id: 'c1',
        workDate: DateTime(2026, 12, 9),
        adjustmentType: 'MISSING_CHECK_IN',
        requestedTime: '07:30',
        reason: 'Quên quét vân tay',
        status: 'draft',
      );
      final adj = AttendanceAdjustmentItem.fromCorrection(corr);
      expect(adj.isDraft, isTrue);
      expect(adj.canEdit, isTrue);
      expect(adj.canSubmit, isTrue);
      expect(adj.canCancel, isTrue);
      expect(adj.isTerminal, isFalse);
      expect(const MyTimekeepingData().isEmpty, isTrue);
      expect(const MyStaffingData(date: '2026-12-09').isEmpty, isTrue);

      final adjJson = {
        '_id': 'adj1',
        'workDate': '2026-12-09',
        'adjustmentType': 'MISSING_CHECK_IN',
        'requestedTime': '07:30',
        'reason': 'Quên quét khuôn mặt',
        'status': 'PENDING',
        'version': 2,
      };
      when(() => api.get('/timekeeping/me', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'data': {'records': <Object?>[], 'corrections': <Object?>[]},
        },
      );
      when(
        () => api.post(
          '/timekeeping/corrections',
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': adjJson});
      when(
        () => api.get(
          '/timekeeping/adjustments',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [adjJson],
        },
      );
      when(
        () => api.post(
          '/timekeeping/adjustments',
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': adjJson});
      when(
        () => api.patch(
          '/timekeeping/adjustments/adj1',
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': adjJson});
      when(
        () => api.post(
          '/timekeeping/adjustments/adj1/submit',
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => {'data': adjJson});
      when(
        () => api.post(
          '/timekeeping/adjustments/adj1/cancel',
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {...adjJson, 'status': 'CANCELLED'},
        },
      );
      when(
        () => api.get(
          '/hr/my-staffing',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {'date': '2026-12-09', 'classrooms': <Object?>[], 'shifts': <Object?>[]},
        },
      );
      when(
        () => api.get(
          '/hr/internal/my-timesheets',
          query: any(named: 'query'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'ts1', 'period': '2026-12', 'totalWorkdays': 22, 'status': 'published', '__v': 1},
          ],
          'pagination': {'page': 1, 'limit': 20, 'total': 1, 'totalPages': 1},
        },
      );

      expect((await repo.getMyTimekeeping()).isSuccess, isTrue);
      expect(
        (await repo.submitCorrection(
          const CorrectionRequestInput(
            workDate: '2026-12-09',
            adjustmentType: 'MISSING_CHECK_IN',
            requestedTime: '07:30',
            reason: 'Quên quét vân tay',
          ),
        )).isSuccess,
        isTrue,
      );
      expect((await repo.getAdjustments()).valueOrNull, hasLength(1));
      expect(
        (await repo.createAdjustmentDraft(
          workDate: '2026-12-09',
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:30',
          reason: 'Bổ sung',
        )).isSuccess,
        isTrue,
      );
      expect((await repo.updateAdjustment('adj1', version: 2, reason: 'Cập nhật')).isSuccess, isTrue);
      expect((await repo.submitAdjustment('adj1', version: 2)).isSuccess, isTrue);
      expect((await repo.cancelAdjustment('adj1', version: 2, cancelReason: 'Hủy')).isSuccess, isTrue);
      expect((await repo.getMyStaffing(date: '2026-12-09')).isSuccess, isTrue);
      expect((await repo.getMyTimesheets()).valueOrNull?.items, hasLength(1));
    });

    testWidgets(
      'TimesheetsView (unknown-write & confirmed/disputed cards) and ScheduleShiftDetailSheet render cleanly',
      (tester) async {
        final tsBloc = _MockMyTimesheetsBloc();
        when(() => tsBloc.state).thenReturn(
          MyTimesheetsState(
            status: LoadStatus.success,
            hasMore: true,
            lastUpdated: DateTime(2026, 12, 9, 8),
            respondStatus: SubmitStatus.failure,
            respondFailure: const TimeoutFailure(isMutation: true),
            items: const [
              MonthlyTimesheet(
                id: 'ts1',
                period: '2026-12',
                totalWorkdays: 22.5,
                status: 'confirmed',
                version: 1,
                employeeNote: 'Đã đối chiếu đủ công',
                days: [TimesheetDay(workDate: '2026-12-01', workday: 1)],
              ),
              MonthlyTimesheet(id: 'ts2', period: '2026-11', totalWorkdays: 20, status: 'disputed', version: 2),
            ],
          ),
        );

        await tester.pumpWidget(
          _wrap(BlocProvider<MyTimesheetsBloc>.value(value: tsBloc, child: const TimesheetsView())),
        );
        await tester.pumpAndSettle();
        expect(find.byType(AppUnknownWriteState), findsOneWidget);
        expect(find.textContaining('22.5'), findsWidgets);

        // Open ScheduleShiftDetailSheet with classroom + shift + replacement + duty
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (ctx) => Scaffold(
                body: ElevatedButton(
                  onPressed: () => showScheduleShiftDetailSheet(
                    ctx,
                    date: DateTime(2026, 12, 9),
                    classroom: const StaffingClassroom(
                      id: 'c1',
                      name: 'Lớp Mầm 1',
                      schoolYear: '2026-2027',
                      isCovering: true,
                      presentTeachers: 2,
                      requiredTeachers: 2,
                      assignedNames: ['Cô Lan', 'Cô Mai'],
                    ),
                    shift: const StaffingShift(
                      id: 'sh1',
                      name: 'Ca Sáng',
                      startTime: '07:00',
                      endTime: '16:30',
                      validFrom: '2026-09-01',
                      validUntil: '2027-05-31',
                    ),
                    replacement: const StaffingReplacement(
                      id: 'rep1',
                      date: '2026-12-09',
                      kind: 'classroom',
                      targetName: 'Lớp Mầm 1',
                      absentEmployeeName: 'Cô Hương',
                      note: 'Dạy thay buổi sáng',
                    ),
                    duty: const StaffingDuty(
                      id: 'd1',
                      name: 'Trực đón trẻ cổng chính',
                      startTime: '07:00',
                      endTime: '08:00',
                      employeeName: 'Cô Lan',
                      replacementName: 'Cô Mai',
                    ),
                  ),
                  child: const Text('OPEN_SHIFT_SHEET'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('OPEN_SHIFT_SHEET'));
        await tester.pumpAndSettle();
        expect(find.text('Lớp Mầm 1'), findsWidgets);
        expect(find.text('Ca Sáng'), findsOneWidget);
      },
    );
  });

  group('T058.4 — kitchen_ops & hr_ops BLoC write guards & domain entities (>=80% LCOV)', () {
    test(
      'ChefSafetyInventoryBloc enforces kitchen_helper chefOnly guard and executes stock/resource write events',
      () async {
        final repo = _MockKitchenOpsRepo();
        const emptyDay = KitchenSafetyDayReport(dateKey: '2026-12-09');
        const emptyAlerts = KitchenInventoryAlerts();

        when(
          () => repo.getSafetyDay(
            dateKey: any(named: 'dateKey'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(emptyDay));
        when(() => repo.getFoodSamples(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenFoodSample>[]));
        when(() => repo.getInventoryAlerts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(emptyAlerts));
        when(() => repo.getInventory(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenInventoryLot>[]));
        when(() => repo.getInventoryTransactions(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenInventoryTransaction>[]));
        when(() => repo.getIngredients(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenIngredient>[]));
        when(() => repo.getKitchenRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenRequest>[]));
        when(() => repo.getProcurementItems(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ModuleUnavailableFailure()));
        when(() => repo.getProcurementRequests(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ModuleUnavailableFailure()));
        when(() => repo.getSuppliers(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenSupplier>[]));
        when(() => repo.getEquipments(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(<KitchenEquipment>[]));

        when(
          () => repo.createIngredient(
            name: any(named: 'name'),
            category: any(named: 'category'),
            unit: any(named: 'unit'),
            minStockAlert: any(named: 'minStockAlert'),
            description: any(named: 'description'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenIngredient(id: 'ing1', name: 'Thịt bò', code: 'ING-01', category: 'meat', unit: 'kg'),
          ),
        );
        when(
          () => repo.disposeInventoryLot(
            lotId: any(named: 'lotId'),
            reason: any(named: 'reason'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenInventoryLot(
              id: 'lot1',
              ingredientId: 'ing1',
              ingredientName: 'Thịt bò',
              batchNumber: 'B-01',
              quantity: 0,
              unit: 'kg',
              status: 'disposed',
            ),
          ),
        );
        when(
          () => repo.createSupplier(
            name: any(named: 'name'),
            code: any(named: 'code'),
            phone: any(named: 'phone'),
            contactPerson: any(named: 'contactPerson'),
            address: any(named: 'address'),
            categories: any(named: 'categories'),
            note: any(named: 'note'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenSupplier(id: 'sup1', name: 'Thực phẩm Xanh', code: 'NCC-01', phone: '0901234567'),
          ),
        );
        when(
          () => repo.createEquipment(
            name: any(named: 'name'),
            code: any(named: 'code'),
            category: any(named: 'category'),
            condition: any(named: 'condition'),
            location: any(named: 'location'),
            notes: any(named: 'notes'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenEquipment(id: 'eq1', name: 'Tủ sấy bát', code: 'TB-01', category: 'sanitization'),
          ),
        );
        when(
          () => repo.logEquipmentMaintenance(
            equipmentId: any(named: 'equipmentId'),
            description: any(named: 'description'),
            cost: any(named: 'cost'),
            technician: any(named: 'technician'),
            notes: any(named: 'notes'),
            newCondition: any(named: 'newCondition'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            KitchenEquipment(id: 'eq1', name: 'Tủ sấy bát', code: 'TB-01', category: 'sanitization'),
          ),
        );

        // 1. Kitchen helper blocked on chefOnly safety step
        final helperBloc = ChefSafetyInventoryBloc(repo, isKitchenHelper: true, clock: () => DateTime(2026, 12, 9))
          ..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-09'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(helperBloc.state.procurementAvailable, isFalse);

        helperBloc.add(
          const ChefSafetyStepSubmitted(mealType: KitchenMealSlot.lunch, step: 1, checks: {'fresh': true}),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(helperBloc.state.submitFailure, isA<ForbiddenFailure>());
        await helperBloc.close();

        // 2. Head chef executes stock & resource write events
        final chefBloc = ChefSafetyInventoryBloc(repo, clock: () => DateTime(2026, 12, 9))
          ..add(const ChefSafetyInventoryLoaded(dateKey: '2026-12-09'));
        await Future<void>.delayed(const Duration(milliseconds: 25));

        chefBloc.add(const ChefIngredientCreated(name: 'Thịt bò', category: 'meat', unit: 'kg'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        chefBloc.add(const ChefInventoryDisposed(lotId: 'lot1', reason: 'Hết hạn'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        chefBloc.add(const ChefSupplierCreated(name: 'Thực phẩm Xanh', code: 'NCC-01', phone: '0901234567'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        chefBloc.add(const ChefEquipmentCreated(name: 'Tủ sấy bát', code: 'TB-01', category: 'sanitization'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        chefBloc.add(const ChefEquipmentMaintenanceLogged(equipmentId: 'eq1', description: 'Bảo dưỡng định kỳ'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        chefBloc.add(const ChefSafetyInventoryFeedbackCleared());
        await Future<void>.delayed(const Duration(milliseconds: 10));
        await chefBloc.close();

        // Kitchen resource labels
        for (final st in ['active', 'inactive', 'suspended', 'blacklisted', 'other']) {
          expect(KitchenSupplier(id: '1', name: 'A', code: 'C', phone: '090', status: st).statusLabel, isNotEmpty);
        }
        for (final cat in [...KitchenEquipment.categories, 'unknown']) {
          expect(KitchenEquipment.categoryLabel(cat), isNotEmpty);
        }
        for (final cond in [...KitchenEquipment.conditions, 'unknown', 'custom']) {
          expect(KitchenEquipment.conditionLabel(cond), isNotEmpty);
        }
        for (final rt in [
          'ingredient_purchase',
          'equipment_repair',
          'equipment_new',
          'special_diet',
          'cleaning_supplies',
          'other',
        ]) {
          expect(KitchenRequest.typeLabel(rt), isNotEmpty);
        }
      },
    );

    test(
      'HR operational domain entities compute attendance, shortage, biometric, payroll & audit invariants accurately',
      () {
        final row1 = DailyTimekeepingRow(
          employeeId: 'e1',
          employeeName: 'Cô Lan',
          employeeCode: '101',
          role: 'teacher',
          missing: false,
          checkInTime: DateTime(2026, 12, 9, 7, 15),
          checkOutTime: DateTime(2026, 12, 9, 16, 45),
          lateMinutes: 15,
        );
        const row2 = DailyTimekeepingRow(
          employeeId: 'e2',
          employeeName: 'Cô Mai',
          employeeCode: '102',
          role: 'teacher',
          missing: true,
        );
        final report = DailyTimekeepingReport(date: '2026-12-09', rows: [row1, row2]);
        expect(row1.isComplete, isTrue);
        expect(row1.isLate, isTrue);
        expect(row2.hasNoPunch, isTrue);
        expect(report.checkedInCount, 1);
        expect(report.missingCount, 1);
        expect(report.lateCount, 1);
        expect(report.props, isNotEmpty);

        final pending = PendingCorrectionItem(
          id: 'pc1',
          employeeName: 'Cô Mai',
          workDate: DateTime(2026, 12, 9),
          adjustmentType: 'MISSING_CHECK_IN',
          requestedTime: '07:30',
          reason: 'Máy bận',
          status: 'PENDING',
        );
        const scan = LiveScanEvent(id: 'ev1', title: 'Quét thành công', message: 'Cô Lan vào ca');
        expect(pending.props, isNotEmpty);
        expect(scan.props, isNotEmpty);

        const staffing = ClassroomStaffingItem(
          id: 'c1',
          name: 'Mầm 1',
          schoolYear: '2026-2027',
          requiredTeachers: 2,
          teachingWeekdays: [1, 2, 3, 4, 5],
          schoolDay: true,
          presentTeachers: 1,
          missingTeachers: 1,
          quotaStatus: 'shortage',
          assigned: [AssignedTeacherRef(employeeId: 'e1', name: 'Cô Lan')],
        );
        expect(staffing.hasShortage, isTrue);
        expect(staffing.props, isNotEmpty);
        expect(const ClassroomOption(id: 'c1', name: 'Mầm 1', schoolYear: '2026-2027').props, isNotEmpty);
        expect(const TeacherCandidate(userId: 'u1', username: 'gv1', fullName: 'Cô Lan').props, isNotEmpty);
        expect(
          const StaffShiftItem(
            id: 'sh1',
            employeeId: 'e3',
            employeeName: 'Bác Bảo',
            role: 'guard',
            name: 'Ca Sáng',
            startTime: '06:00',
            endTime: '14:00',
            weekdays: [1, 2, 3, 4, 5, 6],
            validFrom: '2026-09-01',
            validUntil: '2027-05-31',
          ).props,
          isNotEmpty,
        );

        const dept = HrDepartment(id: 'd1', code: 'TEACHING', name: 'Tổ Chuyên môn');
        const hrEmp = HrEmployee(
          id: 'e1',
          employeeCode: '101',
          fullName: 'Cô Lan',
          position: 'teacher',
          payrollRole: 'teacher',
          status: 'resigned',
          linkedUserId: 'u1',
        );
        const draft = EmployeeDraftInput(fullName: 'Cô Lan', position: 'teacher', baseSalary: 9000000);
        expect(dept.props, isNotEmpty);
        expect(hrEmp.isResigned, isTrue);
        expect(hrEmp.hasLinkedAccount, isTrue);
        expect(hrEmp.props, isNotEmpty);
        expect(draft.props, isNotEmpty);

        const ann = HrInternalAnnouncement(
          id: 'a1',
          category: 'general',
          priority: 'high',
          title: 'Họp hội đồng',
          message: '16h30 chiều thứ Sáu',
        );
        const ts = HrMonthlyTimesheet(
          id: 'ts1',
          employeeId: 'e1',
          employeeName: 'Cô Lan',
          employeeCode: '101',
          period: '2026-12',
          totalWorkdays: 24,
          status: 'confirmed',
        );
        const staffRef = HrActiveStaffRef(
          employeeId: 'e1',
          employeeCode: '101',
          fullName: 'Cô Lan',
          position: 'teacher',
        );
        const overview = HrInternalOverview(announcements: [ann], timesheets: [ts], activeEmployees: [staffRef]);
        const annInput = InternalAnnouncementInput(
          category: 'general',
          priority: 'normal',
          title: 'Thông báo',
          message: 'Nội dung',
        );
        expect(overview.props, isNotEmpty);
        expect(annInput.props, isNotEmpty);
      },
    );
  });
}
