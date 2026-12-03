import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/pages/teacher_home_page.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_home_alert_sections.dart';
import 'package:school_mobile/features/teacher_home/presentation/widgets/teacher_today_bento_grid.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherHomeBloc extends MockBloc<TeacherHomeEvent, TeacherHomeState> implements TeacherHomeBloc {}

void main() {
  testWidgets('TeacherHomeView hiển thị đầy đủ header, 6 khối độc lập, không có nút duyệt đơn và retry section lỗi', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final homeBloc = _MockTeacherHomeBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
          tenant: Tenant(id: 'tn1', code: 'HOANANG-A', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => homeBloc.state).thenReturn(
      TeacherHomeState(
        classroomId: 'c1',
        unreadCount: 5,
        classOverview: const SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Mầm 1',
            totalStudents: 20,
            present: 15,
            late: 2,
            absent: 1,
            absentPermission: 1,
          ),
        ),
        pickup: const SectionSlice(status: LoadStatus.failure, failure: NetworkFailure()),
        pendingLeaves: const SectionSlice(
          status: LoadStatus.success,
          data: [
            PendingLeaveItem(
              id: 'l1',
              studentName: 'Bé Gia Hân',
              classroomId: 'c1',
              startDate: '2026-12-01',
              endDate: '2026-12-02',
              reason: 'Sốt nhẹ',
            ),
          ],
        ),
        dietaryAlerts: const SectionSlice(
          status: LoadStatus.success,
          data: DietaryAlertsOverview(
            classroomName: 'Mầm 1',
            count: 1,
            blockedAllergens: ['Đậu phộng'],
            alerts: [
              StudentDietaryAlert(studentId: 's1', studentName: 'Bé Gia Hân', allergens: ['Đậu phộng']),
            ],
          ),
        ),
        operationalAlerts: const SectionSlice(
          status: LoadStatus.success,
          data: [OperationalAlert(key: 'k1', title: 'Còn 1 bé chưa điểm danh', message: 'Đã điểm danh 19/20 bé')],
        ),
        lastUpdated: DateTime(2026, 11, 30, 8),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
          ],
          child: const TeacherHomeView(),
        ),
      ),
    );

    expect(find.textContaining('Cô Lan'), findsOneWidget);
    expect(find.text('Mầm 1'), findsOneWidget);
    expect(find.text('Sổ chăm sóc'), findsOneWidget);
    expect(find.text('Thông báo lớp'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Sĩ số: 20'), 250);
    expect(find.text('Sĩ số: 20'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Thử lại'), 250);
    await tester.ensureVisible(find.text('Thử lại'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thử lại'));
    verify(() => homeBloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.pickup))).called(1);

    await tester.scrollUntilVisible(find.text('1 đơn chờ duyệt (chỉ xem)'), 250);
    expect(find.text('1 đơn chờ duyệt (chỉ xem)'), findsOneWidget);
    // SECURITY: giáo viên không có nút duyệt / từ chối đơn nghỉ học sinh.
    expect(find.text('Duyệt'), findsNothing);
    expect(find.text('Từ chối'), findsNothing);

    await tester.scrollUntilVisible(find.text('Còn 1 bé chưa điểm danh'), 250);
    expect(find.text('Còn 1 bé chưa điểm danh'), findsOneWidget);
  });

  testWidgets('Chạm nút tài khoản trên TeacherHomeTopBar mở menu an toàn không lỗi context.select', (tester) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final homeBloc = _MockTeacherHomeBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
          tenant: Tenant(id: 'tn1', code: 'HOANANG-A', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => homeBloc.state).thenReturn(
      const TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice(status: LoadStatus.empty),
        pickup: SectionSlice(status: LoadStatus.empty),
        pendingLeaves: SectionSlice(status: LoadStatus.empty),
        dietaryAlerts: SectionSlice(status: LoadStatus.empty),
        operationalAlerts: SectionSlice(status: LoadStatus.empty),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
          ],
          child: const TeacherHomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tài khoản'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    expect(find.text('Chấm công'), findsAtLeastNWidgets(1));
  });

  testWidgets('DietaryAlertsSection khi lỗi tải được ghim ngay đầu trang (không lặp ở đáy) và có nút Thử lại', (
    tester,
  ) async {
    final authBloc = _MockAuthBloc();
    final classBloc = _MockClassSelectorBloc();
    final homeBloc = _MockTeacherHomeBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan'),
          tenant: Tenant(id: 'tn1', code: 'HOANANG-A', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Mầm 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => homeBloc.state).thenReturn(
      const TeacherHomeState(
        classroomId: 'c1',
        classOverview: SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Mầm 1',
            totalStudents: 20,
            present: 18,
            late: 0,
            absent: 1,
            absentPermission: 1,
          ),
        ),
        pickup: SectionSlice(status: LoadStatus.empty),
        pendingLeaves: SectionSlice(status: LoadStatus.empty),
        dietaryAlerts: SectionSlice(status: LoadStatus.failure, failure: NetworkFailure()),
        operationalAlerts: SectionSlice(status: LoadStatus.empty),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ClassSelectorBloc>.value(value: classBloc),
            BlocProvider<TeacherHomeBloc>.value(value: homeBloc),
          ],
          child: const TeacherHomeView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Hiển thị ngay đầu trang (trên TeacherTodayBentoGrid, không cần cuộn) và không bị lặp ở phía dưới.
    expect(find.byType(DietaryAlertsSection), findsOneWidget);
    expect(find.text('Cảnh báo dị ứng lớp'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(DietaryAlertsSection)).dy,
      lessThan(tester.getTopLeft(find.byType(TeacherTodayBentoGrid)).dy),
    );
    expect(find.text('Thử lại'), findsOneWidget);
    await tester.tap(find.text('Thử lại'));
    verify(() => homeBloc.add(const TeacherHomeSectionRetried(TeacherHomeSection.dietaryAlerts))).called(1);
  });
}
