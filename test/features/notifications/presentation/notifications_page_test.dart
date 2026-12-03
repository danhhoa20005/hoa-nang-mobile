import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

const _session = AuthSession(
  user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
  tenant: Tenant(id: 't1', code: 'HOANANG-A', name: 'Hoa Nắng A', status: 'active'),
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockNotificationsBloc notifBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    notifBloc = _MockNotificationsBloc();
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _session));
  });

  testWidgets('NotificationsView hiển thị chip lọc, thông báo chưa đọc và phát sự kiện khi chạm', (tester) async {
    const item = AppNotification(
      id: 'n1',
      title: 'Lịch đón mới',
      message: 'Ông nội đón bé lúc 16:30',
      link: '/pickups',
      isRead: false,
    );
    when(
      () => notifBloc.state,
    ).thenReturn(const NotificationsState(status: LoadStatus.success, items: [item], unreadCount: 2));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<NotificationsBloc>.value(value: notifBloc),
          ],
          child: const NotificationsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Thông báo'), findsOneWidget);
    expect(find.text('Chưa đọc (2)'), findsOneWidget);
    expect(find.text('Lịch đón mới'), findsOneWidget);

    await tester.tap(find.text('Lịch đón mới'));
    verify(() => notifBloc.add(const NotificationMarkedRead(item))).called(1);

    await tester.tap(find.text('Đọc tất cả'));
    verify(() => notifBloc.add(const NotificationsAllMarkedRead())).called(1);
  });

  testWidgets('NotificationsView hiện thông báo nhẹ khi chạm thông báo thuộc phân hệ đang tắt', (tester) async {
    const disabledSession = AuthSession(
      user: AuthUser(id: 'u1', username: 'parent', role: UserRole.parent, rawRole: 'parent', fullName: 'Chị Ngọc'),
      tenant: Tenant(
        id: 't1',
        code: 'HOANANG-A',
        name: 'Hoa Nắng A',
        status: 'active',
        enabledModules: ['notifications'],
        moduleGateConfigured: true,
      ),
    );
    const readItem = AppNotification(
      id: 'n2',
      title: 'Hóa đơn học phí tháng 12',
      message: 'Vui lòng kiểm tra hóa đơn',
      link: '/finance/invoices',
      isRead: true,
    );
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: disabledSession));
    when(
      () => notifBloc.state,
    ).thenReturn(const NotificationsState(status: LoadStatus.success, items: [readItem], unreadCount: 0));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<NotificationsBloc>.value(value: notifBloc),
          ],
          child: const NotificationsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hóa đơn học phí tháng 12'));
    await tester.pumpAndSettle();

    expect(find.text('Chức năng này hiện chưa được bật cho trường của bạn'), findsOneWidget);
  });
}
