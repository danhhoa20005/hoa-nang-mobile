import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/parent_home/presentation/pages/parent_home_page.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_hero_quick_pills.dart';
import 'package:school_mobile/features/parent_home/presentation/widgets/parent_home_daily_sections.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentHomeBloc extends MockBloc<ParentHomeEvent, ParentHomeState> implements ParentHomeBloc {}

const _session = AuthSession(
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Mầm non Hoa Nắng A', status: 'active'),
);

const _child = StudentSummary(id: 'stu-1', fullName: 'Bé Gia Hân', className: 'Lớp Mầm 1', classroomId: 'cls-1');

Widget _wrap({required AuthBloc authBloc, required ChildSelectorBloc childBloc}) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: authBloc),
      BlocProvider<ChildSelectorBloc>.value(value: childBloc),
    ],
    child: MaterialApp(
      theme: AppTheme.build(RoleTheme.parent, Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('vi'),
      home: const ParentHomePage(),
    ),
  );
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockChildSelectorBloc childBloc;
  late _MockParentHomeBloc homeBloc;

  setUpAll(() {
    registerFallbackValue(const ParentHomeStarted(studentId: 'stu-1'));
    registerFallbackValue(const ChildSelectorStarted());
  });

  setUp(() async {
    await sl.reset();
    authBloc = _MockAuthBloc();
    childBloc = _MockChildSelectorBloc();
    homeBloc = _MockParentHomeBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _session));
    sl.registerFactory<ParentHomeBloc>(() => homeBloc);
  });

  tearDown(() async => sl.reset());

  testWidgets('hiển thị đầy đủ hero, các section độc lập và không có nút thanh toán', (tester) async {
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(() => homeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        unreadCount: 3,
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 35)),
        ),
        care: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayCareSummary(dateKey: '2026-11-30', activities: 'Vẽ tranh', privateNote: 'Bé ăn ngoan'),
        ),
        // Lỗi 1 section (menu) nhưng các section khác vẫn hiển thị bình thường.
        menu: const HomeSectionState(status: LoadStatus.failure, failure: NetworkFailure()),
        tuition: HomeSectionState(
          status: LoadStatus.success,
          data: TuitionDueSummary(
            totalRemaining: 2500000,
            unpaidCount: 1,
            totalInvoices: 1,
            nearestDueDate: DateTime.utc(2026, 12, 10),
          ),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Lịch dã ngoại tháng 12', content: 'Chuẩn bị mũ nón')],
        ),
        lastUpdated: DateTime.utc(2026, 11, 30, 4),
      ),
    );

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Chị Ngọc'), findsOneWidget);
    expect(find.text('Mầm non Hoa Nắng A'), findsOneWidget);
    expect(find.text('Bé Gia Hân'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // 2 nút thao tác nhanh Đón trẻ & Xin nghỉ hiển thị ngay trên màn hình đầu (above the fold).
    expect(find.byKey(const ValueKey('parent_hero_pill_pickup')), findsOneWidget);
    expect(find.byKey(const ValueKey('parent_hero_pill_leave')), findsOneWidget);
    // Mục Hôm nay của bé (Timeline phẳng 2D) + trạng thái điểm danh hiển thị ngay đầu trang.
    expect(find.text('Hôm nay của bé'), findsOneWidget);
    expect(find.textContaining('Có mặt'), findsWidgets);
    expect(find.textContaining('Vẽ tranh'), findsOneWidget);
    // Cuộn nhẹ xuống lưới Truy cập nhanh phẳng 2D ngay bên dưới Timeline.
    final mainScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Truy cập nhanh'), 180, scrollable: mainScroll);
    await tester.pumpAndSettle();
    expect(find.text('Xin nghỉ'), findsAtLeastNWidgets(1));
    expect(find.text('Điểm danh'), findsOneWidget);
    expect(find.text('Học phí'), findsOneWidget);
    // Cuộn xuống kiểm tra thông báo, section menu lỗi có nút Thử lại và học phí KHÔNG có nút thanh toán.
    await tester.scrollUntilVisible(find.text('Lịch dã ngoại tháng 12'), 180, scrollable: mainScroll);
    await tester.pumpAndSettle();
    expect(find.text('Lịch dã ngoại tháng 12'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Thử lại'), 180, scrollable: mainScroll);
    await tester.pumpAndSettle();
    expect(find.text('Thử lại'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('2.500.000'), 180, scrollable: mainScroll);
    await tester.pumpAndSettle();
    expect(find.textContaining('2.500.000'), findsOneWidget);
    expect(find.text('Thanh toán'), findsNothing);
  });

  testWidgets('hỗ trợ 320dp + Dark Mode + phóng chữ 200% không tràn khung', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 'stu-1'));
    when(() => homeBloc.state).thenReturn(
      ParentHomeState(
        studentId: 'stu-1',
        classroomId: 'cls-1',
        unreadCount: 2,
        attendance: HomeSectionState(
          status: LoadStatus.success,
          data: TodayAttendance(status: 'present', checkInTime: DateTime.utc(2026, 11, 30, 0, 35)),
        ),
        care: const HomeSectionState(
          status: LoadStatus.success,
          data: TodayCareSummary(
            dateKey: '2026-11-30',
            activities: 'Vẽ tranh sáng tạo',
            meals: 'Ăn hết suất',
            sleep: 'Ngủ ngon',
          ),
        ),
        announcements: const HomeSectionState(
          status: LoadStatus.success,
          data: [HomeAnnouncementItem(id: 'a1', title: 'Hội chợ xuân Hoa Nắng', content: 'Thứ Sáu tuần này')],
        ),
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('vi'),
            home: const ParentHomePage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Chị Ngọc'), findsOneWidget);
  });

  testWidgets('ChildSelectorBloc empty → hiển thị AppEmptyState studentsNoChildren', (tester) async {
    when(() => childBloc.state).thenReturn(const ChildSelectorState(status: LoadStatus.empty));
    when(() => homeBloc.state).thenReturn(const ParentHomeState());

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    expect(find.text('Tài khoản chưa được liên kết với học sinh nào. Vui lòng liên hệ nhà trường.'), findsOneWidget);
  });

  testWidgets('ChildSelectorBloc failure → hiển thị AppErrorState và thử lại gọi ChildSelectorStarted', (tester) async {
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure()));
    when(() => homeBloc.state).thenReturn(const ParentHomeState());

    await tester.pumpWidget(_wrap(authBloc: authBloc, childBloc: childBloc));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Thử lại'));
    verify(() => childBloc.add(const ChildSelectorStarted())).called(1);
  });

  testWidgets('ParentHeroQuickPills điều hướng đúng route và tôn trọng TenantModules', (tester) async {
    String? switchedTab;
    String? pushedPath;

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: ParentHeroQuickPills(
              onSwitchTab: (path) => switchedTab = path,
              onNavigate: (path) => pushedPath = path,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('parent_hero_pill_pickup')));
    await tester.tap(find.byKey(const ValueKey('parent_hero_pill_leave')));
    expect(switchedTab, AppPaths.parentPickup);
    expect(pushedPath, LeaveRequestsPaths.parentNew);

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
          tenant: Tenant(
            id: 't1',
            code: 'HOANANG-A',
            name: 'Mầm non Hoa Nắng A',
            status: 'active',
            moduleGateConfigured: true,
            enabledModules: [TenantModules.pickups],
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [BlocProvider<AuthBloc>.value(value: authBloc)],
        child: MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: ParentHeroQuickPills(
              onSwitchTab: (path) => switchedTab = path,
              onNavigate: (path) => pushedPath = path,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('parent_hero_pill_pickup')), findsOneWidget);
    expect(find.byKey(const ValueKey('parent_hero_pill_leave')), findsNothing);
  });

  testWidgets('C-04 + CA-04: MenuHomeSection tách tuần chưa công bố vs ngày rỗng và giữ nguyên thẻ khi refreshing', (
    tester,
  ) async {
    Widget wrapSection(HomeSectionState<TodayMenuSummary> section) {
      return MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Scaffold(
          body: MenuHomeSection(section: section, onTap: () {}, onRetry: () {}),
        ),
      );
    }

    // 1. Không có thực đơn công bố cho tuần này (empty / null) -> hiện rõ "Thực đơn tuần chưa được công bố".
    await tester.pumpWidget(wrapSection(const HomeSectionState(status: LoadStatus.empty)));
    await tester.pumpAndSettle();
    expect(find.text('Thực đơn tuần chưa được công bố'), findsOneWidget);

    // 2. Tuần đã công bố nhưng hôm nay rỗng món -> hiện "Chưa có thực đơn cho hôm nay.".
    await tester.pumpWidget(
      wrapSection(
        const HomeSectionState(
          status: LoadStatus.success,
          data: TodayMenuSummary(className: 'Lớp Mầm 1', isWeekPublished: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thực đơn cho hôm nay.'), findsOneWidget);

    // 3. Đang pull-to-refresh (LoadStatus.refreshing) có món -> giữ nguyên thẻ món ăn, không nhảy sang HomeSectionCard.
    await tester.pumpWidget(
      wrapSection(
        const HomeSectionState(
          status: LoadStatus.refreshing,
          data: TodayMenuSummary(breakfast: 'Phở gà', lunch: 'Cơm cá hồi', totalCalories: 720),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Phở gà'), findsOneWidget);
    expect(find.text('Cơm cá hồi'), findsOneWidget);
    expect(find.text('Xem tất cả'), findsOneWidget);
  });
}
