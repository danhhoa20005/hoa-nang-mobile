import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/features/announcements/data/repositories/announcements_repository_impl.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcements_page.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/daily_care/presentation/pages/parent_care_book_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockAnnouncementsRepo extends Mock implements AnnouncementsRepository {}

class _MockAnnouncementsBloc extends MockBloc<AnnouncementsEvent, AnnouncementsState> implements AnnouncementsBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockChildBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentCareBloc extends MockBloc<ParentCareEvent, ParentCareState> implements ParentCareBloc {}

const _child1 = StudentSummary(id: 's1', fullName: 'Bé Hân', classroomId: 'cls-1', className: 'Mầm 1');
const _child2 = StudentSummary(id: 's2', fullName: 'Bé Khôi', classroomId: 'cls-2', className: 'Chồi 1');

void main() {
  setUpAll(() {
    registerFallbackValue(const AnnouncementsStarted());
    registerFallbackValue(const AnnouncementsParentChildChanged('cls-1'));
    registerFallbackValue(const AnnouncementsParentFilterModeChanged(filterByChildClass: true));
    registerFallbackValue(const AnnouncementsLoadMoreRequested());
    registerFallbackValue(const ParentCareStudentChanged(studentId: 's1', classroomId: 'cls-1'));
    registerFallbackValue(const ParentCareFilterChanged('2026-12-05'));
  });

  group('STT 35, 36, 43 — AnnouncementsRepository & BLoC', () {
    test('getCareReportDateKeys trích tập ngày yyyy-MM-dd từ care-reports theo giờ trường', () async {
      final client = _MockApiClient();
      final repo = AnnouncementsRepositoryImpl(client);

      when(() => client.get(ApiEndpoints.careReports, query: {'classroomId': 'cls-1'}, cancellation: null)).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'r1', 'dateKey': '2026-12-05'},
            {'_id': 'r2', 'reportDate': '2026-12-03T17:00:00.000Z'},
          ],
        },
      );

      final res = await repo.getCareReportDateKeys(classroomId: 'cls-1');
      expect(res.valueOrNull, {'2026-12-05', '2026-12-04'});
    });

    blocTest<AnnouncementsBloc, AnnouncementsState>(
      'phụ huynh tải kèm careReportDateKeys, chuyển chế độ lọc và phân đoạn visibleCount',
      build: () {
        final repo = _MockAnnouncementsRepo();
        final many = [
          for (var i = 1; i <= 12; i++)
            Announcement(id: 'a$i', classroomId: 'cls-1', className: 'Mầm 1', title: 'TB $i', content: 'ND $i'),
        ];
        when(
          () => repo.getAnnouncements(
            classroomId: 'cls-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(many));
        when(
          () => repo.getAnnouncements(classroomId: null, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(many));
        when(
          () => repo.getCareReportDateKeys(
            classroomId: 'cls-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success({'2026-12-05'}));
        return AnnouncementsBloc(GetAnnouncements(repo), repository: repo);
      },
      act: (b) async {
        b.add(const AnnouncementsStarted(classroomId: 'cls-1', childClassroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        expect(b.state.visibleItems, hasLength(10));
        expect(b.state.hasMoreVisible, isTrue);
        b.add(const AnnouncementsLoadMoreRequested());
        await Future<void>.delayed(Duration.zero);
        expect(b.state.visibleItems, hasLength(12));
        b.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: false));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.filterByChildClass, isFalse);
        expect(b.state.classroomId, isNull);
        expect(b.state.careReportDateKeys, {'2026-12-05'});
      },
    );

    blocTest<AnnouncementsBloc, AnnouncementsState>(
      'P-11 & PT-02: khi module daily_care tắt -> KHÔNG gọi getCareReportDateKeys',
      build: () {
        final repo = _MockAnnouncementsRepo();
        when(
          () => repo.getAnnouncements(
            classroomId: 'cls-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => const Result.success([
            Announcement(id: 'a1', classroomId: 'cls-1', className: 'Mầm 1', title: 'TB 1', content: 'ND 1'),
          ]),
        );
        return AnnouncementsBloc(
          GetAnnouncements(repo),
          repository: repo,
          isModuleEnabled: (m) => m != TenantModules.dailyCare,
        );
      },
      act: (b) => b.add(const AnnouncementsStarted(classroomId: 'cls-1', childClassroomId: 'cls-1')),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.careReportDateKeys, isEmpty);
      },
    );
  });

  group('STT 35, 36, 43 — AnnouncementsPage & AnnouncementsView', () {
    late _MockAnnouncementsBloc listBloc;
    late _MockAuthBloc authBloc;
    late _MockChildBloc childBloc;

    setUp(() async {
      await sl.reset();
      listBloc = _MockAnnouncementsBloc();
      authBloc = _MockAuthBloc();
      childBloc = _MockChildBloc();
      sl.registerFactory<AnnouncementsBloc>(() => listBloc);
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
            tenant: Tenant(id: 't1', code: 'HN', name: 'Hoa Nắng', status: 'active'),
          ),
        ),
      );
    });

    tearDown(sl.reset);

    testWidgets('Phụ huynh có chip lọc lớp bé, nút Sổ bé cùng ngày, trao đổi giáo viên, xem thêm và đổi bé', (
      tester,
    ) async {
      whenListen(
        childBloc,
        Stream<ChildSelectorState>.fromIterable([
          const ChildSelectorState(status: LoadStatus.success, children: [_child1, _child2], selectedId: 's2'),
        ]),
        initialState: const ChildSelectorState(
          status: LoadStatus.success,
          children: [_child1, _child2],
          selectedId: 's1',
        ),
      );
      when(() => listBloc.state).thenReturn(
        AnnouncementsState(
          status: LoadStatus.success,
          classroomId: 'cls-1',
          childClassroomId: 'cls-1',
          careReportDateKeys: const {'2026-12-05'},
          visibleCount: 1,
          items: [
            Announcement(
              id: 'a1',
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              title: 'Hoạt động vẽ tranh',
              content: 'Các bé vẽ tranh mùa xuân',
              publishedAt: DateTime.utc(2026, 12, 5, 3),
            ),
            Announcement(
              id: 'a2',
              classroomId: 'cls-1',
              className: 'Lớp Mầm 1',
              title: 'Hoạt động cũ hơn',
              content: 'Chi tiết hoạt động cũ',
              publishedAt: DateTime.utc(2026, 12, 1, 3),
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<ChildSelectorBloc>.value(value: childBloc),
          ],
          child: MaterialApp(
            theme: AppTheme.build(RoleTheme.parent, Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const AnnouncementsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      verify(() => listBloc.add(const AnnouncementsParentChildChanged('cls-2'))).called(1);
      expect(find.text('Theo lớp của bé'), findsOneWidget);
      expect(find.text('Tất cả thông báo'), findsOneWidget);
      expect(find.text('Xem Sổ bé ngày này'), findsOneWidget);
      expect(find.text('Trao đổi với giáo viên'), findsOneWidget);
      final listScrollable = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Xem thêm hoạt động cũ hơn'), 150, scrollable: listScrollable);
      expect(find.text('Xem thêm hoạt động cũ hơn'), findsOneWidget);

      await tester.ensureVisible(find.text('Xem thêm hoạt động cũ hơn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xem thêm hoạt động cũ hơn'));
      verify(() => listBloc.add(const AnnouncementsLoadMoreRequested())).called(1);

      await tester.tap(find.text('Tất cả thông báo'));
      verify(() => listBloc.add(const AnnouncementsParentFilterModeChanged(filterByChildClass: false))).called(1);
    });

    testWidgets(
      'C-05: ẩn CTA Sổ bé cho thông báo lớp anh/chị/em khác và deep-link ?date=YYYY-MM-DD mở đúng ngày Sổ bé',
      (tester) async {
        final careBloc = _MockParentCareBloc();
        sl.registerFactory<ParentCareBloc>(() => careBloc);
        when(
          () => childBloc.state,
        ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child1], selectedId: 's1'));
        when(() => listBloc.state).thenReturn(
          AnnouncementsState(
            status: LoadStatus.success,
            filterByChildClass: false,
            childClassroomId: 'cls-1',
            careReportDateKeys: const {'2026-12-05'},
            items: [
              Announcement(
                id: 'a-sibling',
                classroomId: 'cls-2',
                className: 'Lớp Chồi 1',
                title: 'Thông báo lớp anh trai',
                content: 'Nội dung lớp Chồi 1',
                publishedAt: DateTime.utc(2026, 12, 5, 2),
              ),
              Announcement(
                id: 'a-mine',
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                title: 'Thông báo lớp bé Hân',
                content: 'Nội dung lớp Mầm 1',
                publishedAt: DateTime.utc(2026, 12, 5, 3),
              ),
            ],
          ),
        );
        when(() => careBloc.state).thenReturn(
          const ParentCareState(
            status: LoadStatus.success,
            studentId: 's1',
            classroomId: 'cls-1',
            filterDateKey: '2026-12-05',
            classReports: [
              ClassCareReport(
                id: 'cr1',
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                dateKey: '2026-12-05',
                content: CareContent(activities: 'Tô màu hoa hướng dương'),
              ),
            ],
          ),
        );

        String? capturedCareDate;
        final router = GoRouter(
          initialLocation: '/parent/announcements',
          routes: [
            GoRoute(path: '/parent/announcements', builder: (_, _) => const AnnouncementsPage()),
            GoRoute(
              path: AppPaths.parentCare,
              builder: (_, state) {
                capturedCareDate = state.uri.queryParameters['date'];
                return ParentCareBookPage(initialDateKey: capturedCareDate);
              },
            ),
          ],
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            ],
            child: MaterialApp.router(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Chỉ có DUY NHẤT 1 nút "Xem Sổ bé ngày này" (của cls-1), không hiện cho cls-2!
        expect(find.text('Thông báo lớp anh trai'), findsOneWidget);
        expect(find.text('Thông báo lớp bé Hân'), findsOneWidget);
        expect(find.text('Xem Sổ bé ngày này'), findsOneWidget);

        await tester.tap(find.text('Xem Sổ bé ngày này'));
        await tester.pumpAndSettle();

        expect(capturedCareDate, '2026-12-05');
        verify(
          () => careBloc.add(
            const ParentCareStudentChanged(
              studentId: 's1',
              classroomId: 'cls-1',
              studentsModuleEnabled: true,
              initialDateKey: '2026-12-05',
            ),
          ),
        ).called(1);
        expect(find.text('Tô màu hoa hướng dương'), findsOneWidget);

        // Nút xóa lọc ngày đưa về toàn bộ ngày.
        await tester.tap(find.text('Xem tất cả ngày'));
        await tester.pumpAndSettle();
        verify(() => careBloc.add(const ParentCareFilterChanged(null))).called(1);
      },
    );

    testWidgets(
      'P-11 & PT-02: nhóm thông báo theo ngày (Hôm nay/Hôm qua) và ẩn nút Trao đổi với giáo viên khi chat tắt',
      (tester) async {
        when(() => authBloc.state).thenReturn(
          const AuthState(
            status: AuthStatus.authenticated,
            session: AuthSession(
              user: AuthUser(id: 'u1', username: 'p1', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
              tenant: Tenant(
                id: 't1',
                code: 'HN',
                name: 'Hoa Nắng',
                status: 'active',
                moduleGateConfigured: true,
                enabledModules: [TenantModules.notifications],
              ),
            ),
          ),
        );
        when(
          () => childBloc.state,
        ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child1], selectedId: 's1'));
        final nowUtc = DateTime.now().toUtc();
        final yesterdayUtc = nowUtc.subtract(const Duration(days: 1));
        when(() => listBloc.state).thenReturn(
          AnnouncementsState(
            status: LoadStatus.success,
            classroomId: 'cls-1',
            childClassroomId: 'cls-1',
            careReportDateKeys: const {'2026-12-05'},
            items: [
              Announcement(
                id: 'a-today',
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                title: 'Thông báo hôm nay',
                content: 'Nội dung hôm nay',
                publishedAt: nowUtc,
              ),
              Announcement(
                id: 'a-yesterday',
                classroomId: 'cls-1',
                className: 'Lớp Mầm 1',
                title: 'Thông báo hôm qua',
                content: 'Nội dung hôm qua',
                publishedAt: yesterdayUtc,
              ),
            ],
          ),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: authBloc),
              BlocProvider<ChildSelectorBloc>.value(value: childBloc),
            ],
            child: MaterialApp(
              theme: AppTheme.build(RoleTheme.parent, Brightness.light),
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const AnnouncementsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Hôm nay'), findsOneWidget);
        expect(find.text('Hôm qua'), findsOneWidget);
        expect(find.text('Trao đổi với giáo viên'), findsNothing);
        expect(find.text('Xem Sổ bé ngày này'), findsNothing);
      },
    );
  });
}
