import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/notifications/domain/entities/notification_item.dart';
import 'package:school_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:school_mobile/features/notifications/presentation/pages/notifications_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockNotificationsBloc extends MockBloc<NotificationsEvent, NotificationsState> implements NotificationsBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  testWidgets('C06: NotificationsView nhóm thông báo theo Hôm nay, Hôm qua và dd/MM/yyyy', (tester) async {
    final notifBloc = _MockNotificationsBloc();
    final authBloc = _MockAuthBloc();
    final now = SchoolTime.now();
    final today = DateTime.utc(now.year, now.month, now.day, 2, 0);
    final yesterday = today.subtract(const Duration(days: 1));
    final older = DateTime.utc(2026, 11, 15, 2, 0);

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'ph1', role: UserRole.parent, rawRole: 'parent', fullName: 'Phụ huynh'),
          tenant: Tenant(id: 't1', code: 'HN01', name: 'Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(() => notifBloc.state).thenReturn(
      NotificationsState(
        status: LoadStatus.success,
        items: [
          AppNotification(
            id: '1',
            title: 'Tin hôm nay',
            message: 'Nội dung 1',
            type: 'general',
            isRead: false,
            createdAt: today,
          ),
          AppNotification(
            id: '2',
            title: 'Tin hôm qua',
            message: 'Nội dung 2',
            type: 'general',
            isRead: true,
            createdAt: yesterday,
          ),
          AppNotification(
            id: '3',
            title: 'Tin cũ',
            message: 'Nội dung 3',
            type: 'general',
            isRead: true,
            createdAt: older,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.parent, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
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

    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Hôm qua'), findsOneWidget);
    expect(find.text('15/11/2026'), findsOneWidget);
  });
}
