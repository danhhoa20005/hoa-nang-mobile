import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/health/presentation/pages/student_profile_page.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/create_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/tuition/domain/entities/tuition_entities.dart';
import 'package:school_mobile/features/tuition/domain/repositories/tuition_repository.dart';
import 'package:school_mobile/features/tuition/domain/usecases/tuition_usecases.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_detail_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_list_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/bloc/tuition_receipt_bloc.dart';
import 'package:school_mobile/features/tuition/presentation/pages/tuition_list_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockParentHomeRepo extends Mock implements ParentHomeRepository {}

class _MockCareRepo extends Mock implements DailyCareRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockTuitionRepo extends Mock implements TuitionRepository {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockHealthBloc extends MockBloc<StudentHealthEvent, StudentHealthState> implements StudentHealthBloc {}

class _MockTuitionListBloc extends MockBloc<TuitionListEvent, TuitionListState> implements TuitionListBloc {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreatePickupParams(
        studentId: 's1',
        pickerId: 'p1',
        pickupDate: '2026-12-05',
        expectedPickupTime: '16:30',
        note: '',
      ),
    );
  });

  group('STT 91: Chuyển nhanh A -> B -> C -> A khi request đang bay', () {
    test('ParentHomeBloc hủy kết quả trễ của bé B, C và chỉ giữ dữ liệu cuối của bé A', () async {
      final repo = _MockParentHomeRepo();
      final gateB = Completer<Result<TodayAttendance?>>();
      final gateC = Completer<Result<TodayAttendance?>>();

      when(
        () => repo.getUnreadNotifications(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(2));
      when(
        () => repo.getTodayPersonalCare(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) async {
        final sid = inv.namedArguments[#studentId] as String;
        return Result.success(TodayPersonalCare(dateKey: '2026-12-05', meals: 'Meal-$sid'));
      });
      when(
        () => repo.getTodayClassCare(
          studentId: any(named: 'studentId'),
          classroomId: any(named: 'classroomId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) async {
        final sid = inv.namedArguments[#studentId] as String;
        return Result.success(TodayClassCare(dateKey: '2026-12-05', privateNote: 'Note-$sid'));
      });
      when(
        () => repo.getTodayPickup(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => repo.getTodayMenu(
          classroomId: any(named: 'classroomId'),
          today: any(named: 'today'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(TodayMenuSummary(lunch: 'Cơm cá hồi')));
      when(
        () => repo.getTuitionDue(
          studentId: any(named: 'studentId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(TuitionDueSummary(totalRemaining: 0, unpaidCount: 0, totalInvoices: 1)),
      );
      when(
        () => repo.getRecentAnnouncements(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([]));
      when(
        () => repo.getTodayAttendance(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) {
        final sid = inv.namedArguments[#studentId] as String;
        if (sid == 'stu-B') return gateB.future;
        if (sid == 'stu-C') return gateC.future;
        return Future.value(const Result.success(TodayAttendance(status: 'present', note: 'Bé A đi học đúng giờ')));
      });

      final bloc = ParentHomeBloc(repository: repo, clock: () => DateTime.utc(2026, 12, 5, 2));
      bloc
        ..add(const ParentHomeStarted(studentId: 'stu-A', classroomId: 'cls-1'))
        ..add(const ParentHomeChildChanged(studentId: 'stu-B', classroomId: 'cls-2'))
        ..add(const ParentHomeChildChanged(studentId: 'stu-C', classroomId: 'cls-3'))
        ..add(const ParentHomeChildChanged(studentId: 'stu-A', classroomId: 'cls-1'));

      await Future<void>.delayed(const Duration(milliseconds: 25));
      gateB.complete(const Result.success(TodayAttendance(status: 'absent', note: 'Dữ liệu cũ của B')));
      gateC.complete(const Result.success(TodayAttendance(status: 'late', note: 'Dữ liệu cũ của C')));
      await Future<void>.delayed(const Duration(milliseconds: 25));

      expect(bloc.state.studentId, 'stu-A');
      expect(bloc.state.attendance.data?.note, 'Bé A đi học đúng giờ');
      expect(bloc.state.personalCare.data?.meals, 'Meal-stu-A');
      expect(bloc.state.classCare.data?.privateNote, 'Note-stu-A');
      await bloc.close();
    });

    test('ParentCareBloc đổi nhanh sang bé khác không bao giờ lộ nhật ký riêng của bé cũ', () async {
      final repo = _MockCareRepo();
      final slowOldChild = Completer<Result<List<StudentDailyReport>>>();

      when(
        () => repo.getClassCareReports(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));
      when(() => repo.getStudentDailyReports('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer((_) {
        return slowOldChild.future;
      });
      when(() => repo.getStudentDailyReports('stu-2', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success([
          StudentDailyReport(
            id: 'dr-2',
            dateKey: '2026-12-05',
            content: CareContent(health: 'Sức khỏe của bé 2'),
          ),
        ]),
      );

      final bloc = ParentCareBloc(
        getClassReports: GetClassCareReports(repo),
        getDailyReports: GetStudentDailyReports(repo),
      );
      bloc
        ..add(const ParentCareStudentChanged(studentId: 'stu-1', classroomId: 'cls-1'))
        ..add(const ParentCareStudentChanged(studentId: 'stu-2', classroomId: 'cls-1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      slowOldChild.complete(
        const Result.success([
          StudentDailyReport(
            id: 'dr-1',
            dateKey: '2026-12-05',
            content: CareContent(health: 'BÍ MẬT CỦA BÉ 1'),
          ),
        ]),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.studentId, 'stu-2');
      expect(bloc.state.personalReports.map((r) => r.content.health).toList(), ['Sức khỏe của bé 2']);
      await bloc.close();
    });
  });

  group('STT 92, 95, 96: Khả năng tiếp cận 320dp/Dark/200%, đón trả timeout & học phí 403/404', () {
    tearDown(sl.reset);

    testWidgets('StudentProfileView & TuitionListPage ở 320x640 Dark + 200% font không tràn khung', (tester) async {
      await sl.reset();
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final authBloc = _MockAuthBloc();
      final childBloc = _MockChildBloc();
      final healthBloc = _MockHealthBloc();
      final tuitionBloc = _MockTuitionListBloc();
      sl.registerFactory<TuitionListBloc>(() => tuitionBloc);

      const child = StudentSummary(id: 's1', fullName: 'Nguyễn Minh Anh', studentCode: '26270001', className: 'MGB3C');
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.unauthenticated));
      when(
        () => childBloc.state,
      ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [child], selectedId: 's1'));
      when(() => healthBloc.state).thenReturn(
        const StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: StudentDetail(summary: child, schoolYear: '2026-2027', bloodType: 'O+'),
          transferHistoryStatus: LoadStatus.empty,
        ),
      );
      when(() => tuitionBloc.state).thenReturn(
        const TuitionListState(
          status: LoadStatus.success,
          studentId: 's1',
          invoices: [
            TuitionInvoice(
              id: 'inv-1',
              studentId: 's1',
              period: '12-2026',
              totalAmount: 3500000,
              paidAmount: 0,
              status: 'unpaid',
            ),
          ],
        ),
      );

      Widget wrapDark200(Widget page) => MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            BlocProvider<StudentHealthBloc>.value(value: healthBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: page,
          ),
        ),
      );

      await tester.pumpWidget(wrapDark200(const StudentProfileView()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(wrapDark200(const TuitionListPage()));
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('STT 95: CreatePickupBloc giữ nguyên dữ liệu đã nhập khi mất mạng/timeout và chặn bấm đúp', () async {
      final studentRepo = _MockStudentRepo();
      final pickupRepo = _MockPickupRepo();
      final pendingCreate = Completer<Result<PickupRecord>>();
      var createCalls = 0;

      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          StudentDetail(
            summary: StudentSummary(id: 's1', fullName: 'Bé Minh Anh'),
            authorizedPickers: [AuthorizedPicker(id: 'pk-1', fullName: 'Bố Minh', phone: '0912000001')],
          ),
        ),
      );
      when(() => pickupRepo.createPickup(any())).thenAnswer((_) {
        createCalls++;
        return pendingCreate.future;
      });

      final bloc = CreatePickupBloc(
        getStudentDetail: GetStudentDetail(studentRepo),
        createPickup: CreatePickup(pickupRepo, today: () => '2026-12-05'),
        today: () => '2026-12-05',
      );

      bloc.add(const CreatePickupStarted(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      bloc
        ..add(const CreatePickupTimeChanged('16:45'))
        ..add(const CreatePickupNoteChanged('Ông ngoại đón sớm 15 phút'))
        ..add(const CreatePickupSubmitted())
        ..add(const CreatePickupSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(createCalls, 1);

      pendingCreate.complete(const Result.failure(TimeoutFailure()));
      await Future<void>.delayed(const Duration(milliseconds: 15));

      expect(bloc.state.submitStatus, SubmitStatus.failure);
      expect(bloc.state.selectedPickerId, 'pk-1');
      expect(bloc.state.expectedPickupTime, '16:45');
      expect(bloc.state.note, 'Ông ngoại đón sớm 15 phút');
      await bloc.close();
    });

    test(
      'STT 96: TuitionDetailBloc & TuitionReceiptBloc báo lỗi chuẩn khi truy cập biên lai/hóa đơn 403/404',
      () async {
        final repo = _MockTuitionRepo();
        when(
          () => repo.getStudentInvoices('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ForbiddenFailure(message: 'Hóa đơn không thuộc con của bạn')));
        when(
          () => repo.getPaymentReceipt('pay-other', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NotFoundFailure(message: 'Không tìm thấy biên lai')));

        final detailBloc = TuitionDetailBloc(
          getStudentInvoices: GetStudentInvoices(repo),
          getInvoicePayments: GetInvoicePayments(repo),
          getInvoiceAdjustments: GetInvoiceAdjustments(repo),
        )..add(const TuitionDetailStarted(invoiceId: 'inv-other', studentId: 's1'));

        final receiptBloc = TuitionReceiptBloc(GetPaymentReceipt(repo))..add(const TuitionReceiptStarted('pay-other'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(detailBloc.state.status, LoadStatus.failure);
        expect(detailBloc.state.failure, isA<ForbiddenFailure>());
        expect(detailBloc.state.invoice, isNull);
        expect(receiptBloc.state.status, LoadStatus.failure);
        expect(receiptBloc.state.failure, isA<NotFoundFailure>());
        await detailBloc.close();
        await receiptBloc.close();
      },
    );
  });
}
