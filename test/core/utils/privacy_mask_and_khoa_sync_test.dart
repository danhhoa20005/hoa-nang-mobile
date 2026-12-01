import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/shell/tenant_module_gate.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/failure_mapper.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/session/tenant_modules.dart';
import 'package:school_mobile/core/utils/privacy_mask.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/staff_payroll/domain/entities/staff_payroll_entities.dart';
import 'package:school_mobile/features/staff_payroll/presentation/bloc/my_payroll_bloc.dart';
import 'package:school_mobile/features/staff_payroll/presentation/pages/payroll_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockPayrollBloc extends MockBloc<MyPayrollEvent, MyPayrollState> implements MyPayrollBloc {}

void main() {
  setUpAll(() async => initializeDateFormatting('vi'));

  group('PrivacyMask (Khoa 0d45b0d parity)', () {
    test('che tiền, SĐT, email và mã định danh mặc định; hiện đầy đủ khi revealed=true', () {
      expect(PrivacyMask.money(11230000, revealed: false), '***.***.*** ₫');
      expect(PrivacyMask.money(0, revealed: false), isNot(contains('***')));
      expect(PrivacyMask.money(11230000, revealed: true), contains('11.230.000'));

      expect(PrivacyMask.phone('0901234113', revealed: false), '090****113');
      expect(PrivacyMask.phone('0901234113', revealed: true), '0901234113');
      expect(PrivacyMask.phone('1234', revealed: false), '****');

      expect(PrivacyMask.email('domai@hoanang.edu.vn', revealed: false), 'do***@hoanang.edu.vn');
      expect(PrivacyMask.email('domai@hoanang.edu.vn', revealed: true), 'domai@hoanang.edu.vn');

      expect(PrivacyMask.code('079095001234', revealed: false), '********1234');
      expect(PrivacyMask.code('079095001234', revealed: true), '079095001234');
    });
  });

  group('Khoa FailureMapper & SessionEvents', () {
    test('410 Gone ánh xạ ModuleUnavailableFailure và 503 MAINTENANCE_MODE đánh dấu isMaintenanceMode', () {
      final gone = mapStatus(410, {'message': 'Đã ngừng hỗ trợ'});
      expect(gone, isA<ModuleUnavailableFailure>());
      expect(gone.code, 'GONE');

      final maint = mapStatus(503, {'code': 'MAINTENANCE_MODE', 'message': 'Hệ thống đang bảo trì'});
      expect(maint, isA<MaintenanceFailure>());
      expect(maint.isMaintenanceMode, isTrue);
    });

    test('SessionEvents throttle onModuleGateDesync trong 5 giây', () async {
      var now = DateTime(2026, 11, 30, 8, 0, 0);
      final events = SessionEvents(clock: () => now);
      var count = 0;
      final sub = events.onModuleGateDesync.listen((_) => count++);

      events.notifyModuleGateDesync();
      events.notifyModuleGateDesync();
      now = now.add(const Duration(seconds: 6));
      events.notifyModuleGateDesync();
      await Future<void>.delayed(Duration.zero);

      expect(count, 2);
      await sub.cancel();
      await events.dispose();
    });
  });

  group('Khoa TenantModules anyOf & PayrollView masking', () {
    testWidgets('TenantModuleGate anyOf cho phép khi 1 trong các module bật và chặn khi tất cả tắt', (tester) async {
      final authBloc = _MockAuthBloc();
      when(() => authBloc.state).thenReturn(
        const AuthState(
          status: AuthStatus.authenticated,
          session: AuthSession(
            user: AuthUser(id: 'u1', username: 'p', role: UserRole.parent, rawRole: 'parent', fullName: 'PH'),
            tenant: Tenant(
              id: 't1',
              code: 'HOANANG-A',
              name: 'Hoa Nắng',
              status: 'active',
              enabledModules: [TenantModules.pickups],
              moduleGateConfigured: true,
            ),
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AuthBloc>.value(
            value: authBloc,
            child: const Column(
              children: [
                Expanded(
                  child: TenantModuleGate(anyOf: TenantModules.profileRequestsAnyOf, child: Text('PROFILE_REQ_OK')),
                ),
                Expanded(
                  child: TenantModuleGate(
                    anyOf: TenantModules.announcementsAnyOf,
                    child: Text('ANNOUNCEMENTS_BLOCKED'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('PROFILE_REQ_OK'), findsOneWidget);
      expect(find.text('ANNOUNCEMENTS_BLOCKED'), findsNothing);
    });

    testWidgets('PayrollView ẩn lương mặc định (***) và hiện đầy đủ khi bấm nút mắt', (tester) async {
      final bloc = _MockPayrollBloc();
      when(() => bloc.state).thenReturn(
        const MyPayrollState(
          status: LoadStatus.success,
          month: 11,
          year: 2026,
          employee: StaffEmployeeInfo(id: 'e1', fullName: 'Cô Mai'),
          payroll: PayrollSlip(
            id: 'p1',
            month: 11,
            year: 2026,
            baseSalary: 9500000,
            netSalary: 11230000,
            actualWorkDays: 26,
            standardWorkDays: 26,
            status: 'paid',
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<MyPayrollBloc>.value(value: bloc, child: const PayrollView()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('***.***.*** ₫'), findsWidgets);
      expect(find.textContaining('11.230.000'), findsNothing);

      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pumpAndSettle();

      expect(find.textContaining('11.230.000'), findsOneWidget);
    });
  });
}
