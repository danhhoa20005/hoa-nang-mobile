import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/app_assets.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/theme/app_colors.dart';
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
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Ba mẹ Minh Anh'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Trường Mầm non Hoa Nắng - Cơ sở A', status: 'active'),
);

const _teacherSession = AuthSession(
  user: AuthUser(id: 't1', username: 'teacher', role: UserRole.teacher, rawRole: 'teacher', fullName: 'Cô Lan Phương'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Trường Mầm non Hoa Nắng - Cơ sở A', status: 'active'),
);

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Minh Anh', className: 'Lớp Mầm 1', classroomId: 'c1');

Future<void> _loadBundledNunito() async {
  final loader = FontLoader('Nunito');
  for (final weight in const ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    final bytes = File('assets/fonts/Nunito-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  try {
    final iconBytes = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(iconBytes))).load();
  } on Object {
    // Fallback an toàn nếu SDK test bundle không chứa MaterialIcons.
  }
}

Future<void> _precacheAllRasters(BuildContext ctx, List<String> paths) async {
  for (final p in paths) {
    await precacheImage(AssetImage(p), ctx);
  }
}

/// Bọc màn Home kèm thanh điều hướng đáy bo tròn nổi để kiểm tra trực quan toàn khung hình.
Widget _dockedFrame({
  required Widget child,
  required RoleTheme role,
  required Brightness brightness,
  required List<NavigationDestination> destinations,
}) {
  final theme = AppTheme.build(role, brightness);
  final isDark = brightness == Brightness.dark;
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.85 : 0.75)),
          ),
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.dockShadow, blurRadius: 20, offset: Offset(0, -6))],
        ),
        clipBehavior: Clip.antiAlias,
        child: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          backgroundColor: Colors.transparent,
          elevation: 0,
          destinations: destinations,
        ),
      ),
    ),
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockChildSelectorBloc childBloc;
  late _MockParentHomeBloc parentHomeBloc;
  late _MockClassSelectorBloc classBloc;
  late _MockTeacherHomeBloc teacherHomeBloc;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadBundledNunito();
    registerFallbackValue(const ParentHomeStarted(studentId: 'stu-1'));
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
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 12, 1, 0, 35)),
        ),
        care: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayCareSummary(
            dateKey: '2026-12-01',
            meals: 'Ăn tốt',
            sleep: '90 phút',
            health: 'Bình thường',
            activities: 'Vẽ tranh',
          ),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Hội chợ xuân Hoa Nắng', content: 'Thông báo')],
        ),
        menu: const HomeSectionState(status: LoadStatus.empty),
        tuition: const HomeSectionState(status: LoadStatus.empty),
        lastUpdated: DateTime.utc(2026, 12, 1, 4),
      ),
    );
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [
          Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 24),
          Classroom(id: 'c2', name: 'Lớp Chồi 2', studentCount: 22),
        ],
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
            className: 'Lớp Mầm 1',
            totalStudents: 24,
            present: 22,
            late: 1,
            absent: 1,
            absentPermission: 0,
          ),
        ),
        pickup: const SectionSlice(
          status: LoadStatus.success,
          data: PickupOverview(totalStudents: 24, presentCount: 22, departedCount: 4, waitingCount: 18),
        ),
        pendingLeaves: const SectionSlice(
          status: LoadStatus.success,
          data: [
            PendingLeaveItem(
              id: 'l1',
              studentName: 'Bé Gia Huy',
              classroomId: 'c1',
              startDate: '2026-12-01',
              endDate: '2026-12-02',
              reason: 'Sốt nhẹ',
            ),
            PendingLeaveItem(
              id: 'l2',
              studentName: 'Bé Bảo Ngọc',
              classroomId: 'c1',
              startDate: '2026-12-01',
              endDate: '2026-12-01',
              reason: 'Việc gia đình',
            ),
          ],
        ),
        dietaryAlerts: const SectionSlice(status: LoadStatus.empty),
        operationalAlerts: const SectionSlice(status: LoadStatus.empty),
        lastUpdated: DateTime.utc(2026, 12, 1, 4),
      ),
    );
  });

  tearDown(sl.reset);

  const parentDestinations = [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Trang chủ'),
    NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Sổ bé'),
    NavigationDestination(
      icon: Icon(Icons.directions_walk_outlined),
      selectedIcon: Icon(Icons.directions_walk),
      label: 'Đón trẻ',
    ),
    NavigationDestination(
      icon: Icon(Icons.chat_bubble_outline),
      selectedIcon: Icon(Icons.chat_bubble),
      label: 'Tin nhắn',
    ),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Tài khoản'),
  ];

  const teacherDestinations = [
    NavigationDestination(icon: Icon(Icons.today_outlined), selectedIcon: Icon(Icons.today_rounded), label: 'Hôm nay'),
    NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups_rounded),
      label: 'Lớp học',
    ),
    NavigationDestination(
      icon: Icon(Icons.volunteer_activism_outlined),
      selectedIcon: Icon(Icons.volunteer_activism),
      label: 'Chăm sóc',
    ),
    NavigationDestination(
      icon: Icon(Icons.chat_bubble_outline),
      selectedIcon: Icon(Icons.chat_bubble),
      label: 'Tin nhắn',
    ),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Cá nhân'),
  ];

  const parentRasters = [
    AppAssets.heroParentClay,
    AppAssets.clayBrandDaisy,
    AppAssets.childDayMascot,
    AppAssets.clayBentoMeal,
    AppAssets.clayBentoSleep,
    AppAssets.clayBentoHealth,
    AppAssets.clayBentoActivity,
    AppAssets.clayIconCareBook,
    AppAssets.clayIconAttendance,
    AppAssets.clayIconPickup,
    AppAssets.clayIconTuition,
    AppAssets.clayIconMenu,
    AppAssets.clayIconLeave,
    AppAssets.clayIconFeedback,
  ];

  const teacherRasters = [
    AppAssets.heroTeacherClay,
    AppAssets.clayBrandDaisy,
    AppAssets.clayIconAttendance,
    AppAssets.clayIconCareBook,
    AppAssets.clayIconPickup,
    AppAssets.clayIconLeave,
    AppAssets.clayIconAnnouncement,
    AppAssets.clayIconMenu,
    AppAssets.clayIconTimekeeping,
  ];

  DateTime morningClock() => DateTime.utc(2026, 12, 1, 1, 30);

  testWidgets('Golden: ParentHome 3D Clay Light mode (390x844 @2x, Nunito)', (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        ],
        child: _dockedFrame(
          child: ParentHomePage(clock: morningClock),
          role: RoleTheme.parent,
          brightness: Brightness.light,
          destinations: parentDestinations,
        ),
      ),
    );
    await tester.runAsync(() => _precacheAllRasters(tester.element(find.byType(ParentHomePage)), parentRasters));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/parent_home_light.png'));
  });

  testWidgets('Golden: ParentHome 3D Clay Dark mode (390x844 @2x, Nunito)', (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        ],
        child: _dockedFrame(
          child: ParentHomePage(clock: morningClock),
          role: RoleTheme.parent,
          brightness: Brightness.dark,
          destinations: parentDestinations,
        ),
      ),
    );
    await tester.runAsync(() => _precacheAllRasters(tester.element(find.byType(ParentHomePage)), parentRasters));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/parent_home_dark.png'));
  });

  testWidgets('Golden: TeacherHome 3D Clay Light mode (390x844 @2x, Nunito)', (tester) async {
    tester.view.devicePixelRatio = 2.0;
    tester.view.physicalSize = const Size(390 * 2, 844 * 2);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ClassSelectorBloc>.value(value: classBloc),
          BlocProvider<TeacherHomeBloc>.value(value: teacherHomeBloc),
        ],
        child: _dockedFrame(
          child: TeacherHomeView(now: DateTime(2026, 12, 1, 8, 30)),
          role: RoleTheme.teacher,
          brightness: Brightness.light,
          destinations: teacherDestinations,
        ),
      ),
    );
    await tester.runAsync(() => _precacheAllRasters(tester.element(find.byType(TeacherHomeView)), teacherRasters));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/teacher_home_light.png'));
  });
}
