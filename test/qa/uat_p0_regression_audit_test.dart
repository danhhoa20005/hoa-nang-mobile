import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/logging/redacted_logger.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/daily_care/data/repositories/daily_care_repository_impl.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/features/parent_home/data/mappers/parent_home_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/data/mappers/teacher_home_mapper.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/domain/repositories/teacher_home_repository.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/tuition/data/repositories/tuition_repository_impl.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:school_mobile/features/tuition/domain/usecases/tuition_usecases.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_detail_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockTeacherHomeRepo extends Mock implements TeacherHomeRepository {}

class _MockTuitionRepo extends Mock implements TuitionRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

void main() {
  group('ISS-UAT-001 (PH-04 / P-01 / PT-04): Chặn dữ liệu sai scope hoặc thiếu ID bắt buộc', () {
    test(
      'ParentHomeMapper từ chối báo cáo lớp thiếu classroomId, báo cáo lớp lẫn sang riêng và pickup thiếu studentId',
      () {
        // 1. Báo cáo lớp bắt buộc có classroomId khớp lớp của bé khi truyền classroomId.
        final missingClassId = ParentHomeMapper.todayClassCare(
          [
            {'_id': 'cr-missing-cid', 'dateKey': '2026-12-07', 'meals': 'Ăn hết suất'},
          ],
          studentId: 'stu-1',
          classroomId: 'cls-1',
          todayKey: '2026-12-07',
        );
        expect(missingClassId, isNull);

        // 2. Báo cáo lớp (có classroomId / studentNotes mà không gắn studentId của bé) không được lọt vào personalCare.
        final classDisguisedAsPersonal = ParentHomeMapper.todayPersonalCare(
          [
            {
              '_id': 'cr-class-payload',
              'classroomId': 'cls-1',
              'dateKey': '2026-12-07',
              'meals': 'Cơm lớp chung',
              'studentNotes': <Map<String, Object?>>[],
            },
          ],
          studentId: 'stu-1',
          todayKey: '2026-12-07',
        );
        expect(classDisguisedAsPersonal, isNull);

        // 3. Điểm danh lọc đúng studentId khi có mặt và chọn bản ghi cập nhật mới nhất trong ngày.
        final att = ParentHomeMapper.todayAttendance(
          [
            {'_id': 'att-other', 'studentId': 'stu-other', 'attendanceDateKey': '2026-12-07', 'status': 'absent'},
            {
              '_id': 'att-old',
              'studentId': 'stu-1',
              'attendanceDateKey': '2026-12-07',
              'status': 'late',
              'updatedAt': '2026-12-07T01:00:00.000Z',
            },
            {
              '_id': 'att-latest',
              'studentId': 'stu-1',
              'attendanceDateKey': '2026-12-07',
              'status': 'present',
              'updatedAt': '2026-12-07T02:00:00.000Z',
            },
          ],
          '2026-12-07',
          studentId: 'stu-1',
        );
        expect(att, isNotNull);
        expect(att!.status, 'present');

        // 4. Đón trả bắt buộc có studentId khớp bé đang chọn (từ chối bản ghi thiếu studentId).
        final missingStudentPickup = ParentHomeMapper.todayPickup(
          [
            {'_id': 'pk-no-stu', 'pickupDate': '2026-12-07', 'status': 'confirmed', 'pickerName': 'Người lạ'},
          ],
          studentId: 'stu-1',
          todayKey: '2026-12-07',
        );
        expect(missingStudentPickup, isNull);
      },
    );

    test('DailyCareRepositoryImpl lọc bỏ báo cáo sai classroomId/studentId hoặc ngày rỗng', () async {
      final client = _MockApiClient();
      final repo = DailyCareRepositoryImpl(client);

      when(
        () => client.get(
          ApiEndpoints.careReports,
          query: {'classroomId': 'cls-1'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'c-wrong', 'classroomId': 'cls-2', 'dateKey': '2026-12-07', 'meals': 'Lớp khác'},
            {'_id': 'c-missing-id', 'dateKey': '2026-12-07', 'meals': 'Thiếu lớp'},
            {'_id': 'c-no-date', 'classroomId': 'cls-1', 'meals': 'Thiếu ngày'},
            {'_id': 'c-ok', 'classroomId': 'cls-1', 'dateKey': '2026-12-07', 'meals': 'Đúng lớp'},
          ],
        },
      );

      when(() => client.get(ApiEndpoints.studentDailyReports('stu-1'), cancellation: any(named: 'cancellation')))
          .thenAnswer(
            (_) async => {
              'data': [
                {'_id': 'p-wrong', 'studentId': 'stu-2', 'dateKey': '2026-12-07', 'meals': 'Bé khác'},
                {'_id': 'p-no-date', 'meals': 'Thiếu ngày'},
                {'_id': 'p-subdoc-ok', 'reportDate': '2026-12-07T03:00:00.000Z', 'meals': 'Đúng bé'},
              ],
            },
          );

      final classRes = (await repo.getClassCareReports('cls-1')).valueOrNull!;
      expect(classRes.map((e) => e.id), ['c-ok']);

      final personalRes = (await repo.getStudentDailyReports('stu-1')).valueOrNull!;
      expect(personalRes.map((e) => e.id), ['p-subdoc-ok']);
    });
  });

  group('ISS-UAT-002 (GV-03 / GV-04 / T-01 / T-02): Không gán sĩ số chính xác từ số mâu thuẫn/fallback & tự dự phòng khi /reports lỗi', () {
    test('TeacherHomeMapper đánh dấu hasExactHeadcount=false khi thiếu totalStudents, recorded > total hoặc chỉ có fallback', () {
      // 1. /reports/class/:id thiếu totalStudents nhưng đã có 15 bản ghi điểm danh -> không được coi là exact 0/Done!
      final missingTotal = TeacherHomeMapper.classOverview({'className': 'Lớp Mầm 1', 'present': 15});
      expect(missingTotal.hasExactHeadcount, isFalse);
      expect(missingTotal.recordedCount, 15);

      // 2. /reports/class/:id trả dữ liệu mâu thuẫn recorded (24) > totalStudents (22) -> hasExactHeadcount=false.
      final contradictoryReport = TeacherHomeMapper.classOverview({
        'className': 'Lớp Mầm 1',
        'totalStudents': 22,
        'present': 20,
        'late': 2,
        'absent': 2,
      });
      expect(contradictoryReport.hasExactHeadcount, isFalse);

      // 3. /attendance + /students trả recorded (5) > exactStudentTotal (4) -> hasExactHeadcount=false.
      final contradictoryExact = TeacherHomeMapper.attendanceClassOverview([
        for (var i = 1; i <= 5; i++) {'studentId': 's$i', 'status': 'present'},
      ], exactStudentTotal: 4);
      expect(contradictoryExact.hasExactHeadcount, isFalse);

      // 4. Khi /students lỗi hoặc bị tắt (exactStudentTotal == null), fallbackStudentCount không được tự xưng exact!
      final fallbackOnly = TeacherHomeMapper.attendanceClassOverview(
        [
          for (var i = 1; i <= 20; i++) {'studentId': 's$i', 'status': 'present'},
        ],
        exactStudentTotal: null,
        fallbackStudentCount: 20,
      );
      expect(fallbackOnly.hasExactHeadcount, isFalse);
    });

    test(
      'TeacherHomeBloc tự dự phòng sang getAttendanceClassOverview khi reports=ON bị lỗi nhưng attendance=ON',
      () async {
        final repo = _MockTeacherHomeRepo();
        const fallbackOverview = ClassOverview(
          className: 'Mầm 1',
          totalStudents: 24,
          present: 20,
          late: 1,
          absent: 1,
          absentPermission: 0,
        );
        when(() => repo.getUnreadNotificationCount(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(0));
        when(() => repo.getClassOverview('c1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Reports 500')));
        when(
          () => repo.getAttendanceClassOverview(
            'c1',
            dateKey: '2026-12-07',
            canReadStudents: true,
            fallbackStudentCount: 24,
            className: 'Mầm 1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(fallbackOverview));
        when(
          () => repo.getTodayCareOverview(
            'c1',
            dateKey: '2026-12-07',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(TodayCareOverview(hasSentClassReport: false)));
        when(
          () => repo.getPickupOverview(
            'c1',
            dateKey: '2026-12-07',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success(
            PickupOverview(totalStudents: 24, presentCount: 21, departedCount: 0, waitingCount: 21, unmarkedCount: 2),
          ),
        );
        when(() => repo.getPendingLeaves('c1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));
        when(() => repo.getDietaryAlerts('c1', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success(DietaryAlertsOverview(classroomName: 'Mầm 1', count: 0)));
        when(() => repo.getOperationalAlerts(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Reports 500')));

        final bloc = TeacherHomeBloc(
          repository: repo,
          clock: () => DateTime(2026, 12, 7, 8),
          isModuleEnabled: (_) => true,
        );
        bloc.add(const TeacherHomeStarted('c1', fallbackStudentCount: 24, className: 'Mầm 1'));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(bloc.state.classOverview.status, LoadStatus.success);
        expect(bloc.state.classOverview.data, fallbackOverview);
        verify(
          () => repo.getAttendanceClassOverview(
            'c1',
            dateKey: '2026-12-07',
            canReadStudents: true,
            fallbackStudentCount: 24,
            className: 'Mầm 1',
            cancellation: any(named: 'cancellation'),
          ),
        ).called(1);
        await bloc.close();
      },
    );
  });

  group(
    'ISS-UAT-003 (PHX-04 / SEC-08): Chặn hiển thị OTP trái bé trên NotificationsView & che OTP văn bản trong log',
    () {
      test('RedactedLogger che mã OTP 6 chữ số trong câu thông báo tiếng Việt/Anh', () {
        final redacted = RedactedLogger.redact('Mã xác nhận đón bé của phụ huynh là: 482910 (hiệu lực 5 phút)');
        expect(redacted.contains('482910'), isFalse);
      });

      testWidgets('NotificationsView ẩn và chặn mở thông báo OTP có studentId không thuộc danh sách con của PH', (
        tester,
      ) async {
        final authBloc = _MockAuthBloc();
        final childBloc = _MockChildSelectorBloc();
        final notifBloc = _MockNotificationsBloc();

        const parentSession = AuthSession(
          user: AuthUser(id: 'u-p1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Mẹ Bé A01'),
          tenant: Tenant(id: 't1', code: 'HN', name: 'Kindexa', status: 'active'),
        );
        when(() => authBloc.state)
            .thenReturn(const AuthState(status: AuthStatus.authenticated, session: parentSession));
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(
            status: LoadStatus.success,
            children: [
              StudentSummary(id: 'stu-a01', fullName: 'Bé A01', classroomId: 'cls-1', className: 'Mầm 1'),
              StudentSummary(id: 'stu-a02', fullName: 'Bé A02', classroomId: 'cls-2', className: 'Chồi 1'),
            ],
            selectedId: 'stu-a02',
          ),
        );

        final strangerOtp = AppNotification(
          id: 'n-stranger-otp',
          title: 'Mã OTP đón bé A03',
          message: 'Mã xác nhận đón bé A03: 998877',
          type: 'warning',
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 7, 2),
          metadata: const {'studentId': 'stu-a03-stranger', 'otpChallengeId': 'ch-999'},
        );
        final ownOtp = AppNotification(
          id: 'n-own-otp',
          title: 'Mã OTP đón bé A01',
          message: 'Mã xác nhận đón bé A01: 112233',
          type: 'info',
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 7, 2, 5),
          metadata: const {'studentId': 'stu-a01', 'otpChallengeId': 'ch-111'},
        );

        when(() => notifBloc.state).thenReturn(
          NotificationsState(
            status: LoadStatus.success,
            items: [strangerOtp, ownOtp],
            unreadCount: 2,
            openSeq: 1,
            openedNotification: strangerOtp,
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              BlocProvider<NotificationsBloc>.value(value: notifBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const NotificationsView(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Thông báo OTP của bé lạ A03 tuyệt đối không được hiển thị trên danh sách PH-A!
        expect(find.textContaining('998877'), findsNothing);
        expect(find.text('Mã OTP đón bé A03'), findsNothing);
        expect(find.text('Mã OTP đón bé A01'), findsOneWidget);
      });
    },
  );

  group(
    'ISS-UAT-004 (PHX-10 / SEC-06): Cô lập học phí theo studentId và không tăng lastUpdated khi tải lỗi một phần',
    () {
      test('TuitionRepositoryImpl.getStudentInvoices từ chối fail-closed hóa đơn khác studentId hoặc thiếu studentId (AUD-03)', () async {
        final client = _MockApiClient();
        final repo = TuitionRepositoryImpl(client);

        // 1. Có bản ghi khác studentId -> ForbiddenFailure (không lọc âm thầm theo AUD-03).
        when(() => client.get(ApiEndpoints.tuitionByStudent('stu-a01'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {
                    '_id': 'inv-stranger',
                    'studentId': 'stu-a02',
                    'period': '2026-12',
                    'totalAmount': 5000000,
                    'paidAmount': 0,
                    'status': 'unpaid',
                  },
                  {
                    '_id': 'inv-own',
                    'studentId': 'stu-a01',
                    'period': '2026-12',
                    'totalAmount': 4200000,
                    'paidAmount': 1200000,
                    'status': 'partial',
                  },
                ],
              },
            );
        expect((await repo.getStudentInvoices('stu-a01')).failureOrNull, isA<ForbiddenFailure>());

        // 2. Có bản ghi thiếu studentId bắt buộc -> MalformedResponseFailure (fail-closed theo AUD-03).
        when(() => client.get(ApiEndpoints.tuitionByStudent('stu-a01'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {
                    '_id': 'inv-missing-sid',
                    'period': '2026-12',
                    'totalAmount': 3000000,
                    'paidAmount': 0,
                    'status': 'unpaid',
                  },
                ],
              },
            );
        expect((await repo.getStudentInvoices('stu-a01')).failureOrNull, isA<MalformedResponseFailure>());

        // 3. Toàn bộ bản ghi hợp lệ đúng studentId -> trả về bình thường.
        when(() => client.get(ApiEndpoints.tuitionByStudent('stu-a01'), cancellation: any(named: 'cancellation')))
            .thenAnswer(
              (_) async => {
                'data': [
                  {
                    '_id': 'inv-own',
                    'studentId': 'stu-a01',
                    'period': '2026-12',
                    'totalAmount': 4200000,
                    'paidAmount': 1200000,
                    'status': 'partial',
                  },
                ],
              },
            );
        final res = (await repo.getStudentInvoices('stu-a01')).valueOrNull!;
        expect(res.map((e) => e.id), ['inv-own']);
      });

      test(
        'TuitionDetailBloc không tăng lastUpdated khi payments lỗi và từ chối initialInvoice khác studentId',
        () async {
          final repo = _MockTuitionRepo();
          final bloc = TuitionDetailBloc(
            getStudentInvoices: GetStudentInvoices(repo),
            getInvoicePayments: GetInvoicePayments(repo),
            getInvoiceAdjustments: GetInvoiceAdjustments(repo),
            clock: () => DateTime.utc(2026, 12, 7, 9),
          );

          const ownInvoice = TuitionInvoice(
            id: 'inv-1',
            studentId: 'stu-a01',
            studentName: 'Bé A01',
            className: 'Mầm 1',
            period: '2026-12',
            tuitionBase: 4000000,
            mealFee: 0,
            busFee: 0,
            extraFee: 0,
            additionalItems: [],
            discount: 0,
            totalAmount: 4000000,
            paidAmount: 0,
            status: 'unpaid',
            note: '',
            cancelReason: '',
          );

          when(() => repo.getInvoicePayments('inv-1', cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.failure(NetworkFailure()));
          when(() => repo.getInvoiceAdjustments('inv-1', cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success([]));

          bloc.add(const TuitionDetailStarted(invoiceId: 'inv-1', initialInvoice: ownInvoice, studentId: 'stu-a01'));
          await Future<void>.delayed(const Duration(milliseconds: 25));

          expect(bloc.state.paymentsFailure, isA<NetworkFailure>());
          expect(bloc.state.lastUpdated, isNull);

          // Truyền initialInvoice của stu-stranger trong khi đang chọn stu-a01 -> phải tải lại theo stu-a01 và báo NotFound!
          when(() => repo.getStudentInvoices('stu-a01', cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success([ownInvoice]));
          const strangerInvoice = TuitionInvoice(
            id: 'inv-stranger',
            studentId: 'stu-stranger',
            studentName: 'Bé Lạ',
            className: 'Chồi 2',
            period: '2026-12',
            tuitionBase: 9000000,
            mealFee: 0,
            busFee: 0,
            extraFee: 0,
            additionalItems: [],
            discount: 0,
            totalAmount: 9000000,
            paidAmount: 0,
            status: 'unpaid',
            note: '',
            cancelReason: '',
          );

          bloc.add(
            const TuitionDetailStarted(
              invoiceId: 'inv-stranger',
              initialInvoice: strangerInvoice,
              studentId: 'stu-a01',
            ),
          );
          await Future<void>.delayed(const Duration(milliseconds: 25));

          expect(bloc.state.status, LoadStatus.failure);
          expect(bloc.state.invoice, isNull);
          expect(bloc.state.failure, isA<NotFoundFailure>());
          await bloc.close();
        },
      );

      testWidgets('TuitionDetailPage chặn initialInvoice không thuộc danh sách con của phụ huynh', (tester) async {
        await sl.reset();
        addTearDown(sl.reset);
        final repo = _MockTuitionRepo();
        sl.registerFactory<TuitionDetailBloc>(
          () => TuitionDetailBloc(
            getStudentInvoices: GetStudentInvoices(repo),
            getInvoicePayments: GetInvoicePayments(repo),
            getInvoiceAdjustments: GetInvoiceAdjustments(repo),
          ),
        );
        when(() => repo.getStudentInvoices('stu-a01', cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([]));

        final childBloc = _MockChildSelectorBloc();
        when(() => childBloc.state).thenReturn(
          const ChildSelectorState(
            status: LoadStatus.success,
            children: [StudentSummary(id: 'stu-a01', fullName: 'Bé A01', classroomId: 'cls-1', className: 'Mầm 1')],
            selectedId: 'stu-a01',
          ),
        );

        const strangerInvoice = TuitionInvoice(
          id: 'inv-stranger',
          studentId: 'stu-stranger',
          studentName: 'Bé Lạ Không Thuộc Quyền',
          className: 'Chồi 2',
          period: '2026-12',
          tuitionBase: 9000000,
          mealFee: 0,
          busFee: 0,
          extraFee: 0,
          additionalItems: [],
          discount: 0,
          totalAmount: 9000000,
          paidAmount: 0,
          status: 'unpaid',
          note: '',
          cancelReason: '',
        );

        await tester.pumpWidget(
          BlocProvider<ChildSelectorBloc>.value(
            value: childBloc,
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const TuitionDetailPage(invoiceId: 'inv-stranger', initialInvoice: strangerInvoice),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Bé Lạ Không Thuộc Quyền'), findsNothing);
      });
    },
  );
}
