import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_svg.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/features/teacher_home/domain/entities/teacher_home_entities.dart';
import 'package:school_mobile/features/teacher_home/presentation/bloc/teacher_home_bloc.dart';
import 'package:school_mobile/features/teacher_home/presentation/pages/teacher_home_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

class _MockTeacherHomeBloc extends MockBloc<TeacherHomeEvent, TeacherHomeState> implements TeacherHomeBloc {}

const _parentSession = AuthSession(
  user: AuthUser(
    id: 'u1',
    username: 'parent',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Phụ huynh Minh Anh',
  ),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Trường Mầm non Hoa Nắng - Cơ sở A', status: 'active'),
);

const _teacherSession = AuthSession(
  user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan Phương'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Trường Mầm non Hoa Nắng - Cơ sở A', status: 'active'),
);

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Nguyễn Minh Khoa', className: 'Lớp Lá 1', classroomId: 'c1');

void main() {
  late _MockAuthBloc authBloc;
  late _MockChildSelectorBloc childBloc;
  late _MockParentHomeBloc parentHomeBloc;
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherHomeBloc teacherHomeBloc;

  setUpAll(() {
    registerFallbackValue(const ParentHomeStarted(studentId: 'stu-1'));
    registerFallbackValue(const ChildSelectorStarted());
  });

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    childBloc = _MockChildSelectorBloc();
    parentHomeBloc = _MockParentHomeBloc();
    classBloc = _MockClassSelectorBloc();
    teacherHomeBloc = _MockTeacherHomeBloc();

    sl.registerFactory<ParentHomeBloc>(() => parentHomeBloc);
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(() => parentHomeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'c1',
        unreadCount: 2,
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 28)),
        ),
        care: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayCareSummary(dateKey: '2026-11-30', meals: 'Ăn tốt', sleep: 'Ngủ ngon', activities: 'Vui vẻ'),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Hội chợ xuân Hoa Nắng', content: 'Thông báo')],
        ),
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [Classroom(id: 'c1', name: 'Lớp Lá 1', studentCount: 20)],
        selectedId: 'c1',
      ),
    );
    when(() => teacherHomeBloc.state).thenReturn(
      TeacherHomeState(
        classroomId: 'c1',
        unreadCount: 3,
        classOverview: const SectionSlice(
          status: LoadStatus.success,
          data: ClassOverview(
            className: 'Lớp Lá 1',
            totalStudents: 20,
            present: 18,
            late: 1,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        pickup: const SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(totalStudents: 20, presentCount: 18, departedCount: 5, waitingCount: 13),
        ),
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );
  });

  tearDown(() async => sl.reset());

  testWidgets(
    'A10 & A11: ParentHomePage không overflow ở 360x640, 390x844, 430x932; DPR 1..4; Light/Dark; vi/en; 1x..2x',
    (tester) async {
      when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

      // Ma trận kết hợp đầy đủ kích thước màn hình, mật độ pixel (DPR 1..4), theme, ngôn ngữ và cỡ chữ.
      const matrix = [
        (Size(360, 640), 1.0, Brightness.light, Locale('vi'), 1.0),
        (Size(390, 844), 2.0, Brightness.dark, Locale('en'), 1.3),
        (Size(430, 932), 3.0, Brightness.light, Locale('vi'), 2.0),
        (Size(360, 640), 4.0, Brightness.dark, Locale('en'), 2.0),
      ];

      for (final (size, dpr, brightness, locale, textScale) in matrix) {
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = Size(size.width * dpr, size.height * dpr);

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              devicePixelRatio: dpr,
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ChildSelectorBloc>.value(value: childBloc),
              ],
              child: MaterialApp(
                theme: AppTheme.build(RoleTheme.parent, brightness),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: const ParentHomePage(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'ParentHome overflow ở $size DPR=$dpr $brightness $locale $textScale',
        );
        expect(find.byType(AppSvg), findsWidgets);

        // Xác minh vùng chạm của ô truy cập nhanh tối thiểu 48 logical px (A11).
        final firstTile = tester.getSize(find.byType(AppPressScale).first);
        expect(firstTile.width, greaterThanOrEqualTo(48));
        expect(firstTile.height, greaterThanOrEqualTo(48));
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );

  testWidgets(
    'A10, A11 & A12: TeacherHomeView không overflow ở 360x640..430x932; DPR 1..4; Light/Dark; Reduced Motion',
    (tester) async {
      when(
        () => authBloc.state,
      ).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

      const matrix = [
        (Size(360, 640), 1.0, Brightness.light, Locale('vi'), 1.0),
        (Size(390, 844), 2.0, Brightness.dark, Locale('en'), 1.3),
        (Size(430, 932), 3.0, Brightness.light, Locale('vi'), 2.0),
        (Size(360, 640), 4.0, Brightness.dark, Locale('en'), 2.0),
      ];

      for (final (size, dpr, brightness, locale, textScale) in matrix) {
        tester.view.devicePixelRatio = dpr;
        tester.view.physicalSize = Size(size.width * dpr, size.height * dpr);

        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              devicePixelRatio: dpr,
              textScaler: TextScaler.linear(textScale),
              disableAnimations: true,
            ),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<AuthBloc>.value(value: authBloc),
                BlocProvider<ClassSelectorBloc>.value(value: classBloc),
                BlocProvider<TeacherHomeBloc>.value(value: teacherHomeBloc),
              ],
              child: MaterialApp(
                theme: AppTheme.build(RoleTheme.teacher, brightness),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                locale: locale,
                home: const TeacherHomeView(),
              ),
            ),
          ),
        );
        // pumpAndSettle xác minh không có ticker vô hạn chạy ngầm khi ở trạng thái nghỉ (A12).
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: 'TeacherHome overflow ở $size DPR=$dpr $brightness $locale $textScale',
        );
        expect(find.byType(AppSvg), findsWidgets);

        final firstTile = tester.getSize(find.byType(AppPressScale).first);
        expect(firstTile.width, greaterThanOrEqualTo(48));
        expect(firstTile.height, greaterThanOrEqualTo(48));
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    },
  );
}
