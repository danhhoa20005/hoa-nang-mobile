import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:school_mobile/features/settings/presentation/pages/account_page.dart';
import 'package:school_mobile/features/settings/presentation/pages/privacy_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _MockSettingsBloc extends MockBloc<SettingsEvent, SettingsState> implements SettingsBloc {}

const _tenant = Tenant(id: 't1', code: 'HOANANG-A', name: 'Mầm non Hoa Nắng A', status: 'active');
const _parentSession = AuthSession(
  user: AuthUser(
    id: 'p1',
    username: 'parent',
    role: UserRole.parent,
    rawRole: 'parent',
    fullName: 'Chị Trần Thị Ngọc',
    phone: '0901234567',
    email: 'ngoc@example.com',
  ),
  tenant: _tenant,
);
const _teacherSession = AuthSession(
  user: AuthUser(
    id: 't1',
    username: 'teacher',
    role: UserRole.teacher,
    rawRole: 'teacher',
    fullName: 'Cô Nguyễn Thị Mai',
    phone: '0907654321',
  ),
  tenant: _tenant,
);

void main() {
  late _MockAuthBloc authBloc;
  late _MockSettingsBloc settingsBloc;

  setUp(() {
    authBloc = _MockAuthBloc();
    settingsBloc = _MockSettingsBloc();
    when(() => settingsBloc.state).thenReturn(const SettingsState());
  });

  Widget wrap(Widget child) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<SettingsBloc>.value(value: settingsBloc),
      ],
      child: child,
    ),
  );

  testWidgets('AccountPage phụ huynh hiển thị thẻ hồ sơ, đúng mục phụ huynh, hỗ trợ và xác nhận đăng xuất', (
    tester,
  ) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
    expect(find.text('parent'), findsOneWidget);
    // SECURITY (Khoa 0d45b0d): SĐT và email mặc định che, bấm nút mắt để hiện.
    expect(find.text('090****567'), findsOneWidget);
    expect(find.text('ng***@example.com'), findsOneWidget);
    expect(find.text('0901234567'), findsNothing);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();
    expect(find.text('0901234567'), findsOneWidget);
    expect(find.text('ngoc@example.com'), findsOneWidget);
    expect(find.text('Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);

    expect(find.text('Hồ sơ bé'), findsOneWidget);
    expect(find.text('Sức khỏe'), findsOneWidget);
    expect(find.text('Yêu cầu cập nhật hồ sơ'), findsOneWidget);
    expect(find.text('Góp ý nhà trường'), findsOneWidget);
    expect(find.text('Học phí'), findsOneWidget);
    expect(find.text('Thông báo'), findsOneWidget);
    // Không hiện mục của giáo viên.
    expect(find.text('Chấm công'), findsNothing);
    expect(find.text('Phiếu lương'), findsNothing);

    // Đổi giao diện & ngôn ngữ qua bottom sheet.
    await tester.scrollUntilVisible(find.text('Giao diện'), 200);
    await tester.tap(find.text('Giao diện'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tối'));
    await tester.pumpAndSettle();
    verify(() => settingsBloc.add(const SettingsThemeModeChanged(ThemeMode.dark))).called(1);

    await tester.tap(find.text('Ngôn ngữ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    verify(() => settingsBloc.add(const SettingsLocaleChanged('en'))).called(1);

    // Chạm bật/tắt rung phản hồi.
    await tester.scrollUntilVisible(find.text('Rung phản hồi'), 200);
    await tester.tap(find.text('Rung phản hồi'));
    verify(() => settingsBloc.add(const SettingsHapticsToggled(false))).called(1);

    // Mở hộp thoại hỗ trợ.
    await tester.scrollUntilVisible(find.text('Hỗ trợ & liên hệ nhà trường'), 200);
    await tester.tap(find.text('Hỗ trợ & liên hệ nhà trường'));
    await tester.pumpAndSettle();
    expect(find.text('Đơn vị: Mầm non Hoa Nắng A (HOANANG-A)'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();

    // Đăng xuất phải qua hộp thoại xác nhận.
    await tester.scrollUntilVisible(find.text('Phiên bản v0.1.0'), 200);
    expect(find.text('Phiên bản v0.1.0'), findsOneWidget);
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn có chắc muốn đăng xuất khỏi thiết bị này?'), findsOneWidget);
    verifyNever(() => authBloc.add(const AuthLogoutRequested()));

    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Đăng xuất')),
    );
    await tester.pumpAndSettle();
    verify(() => authBloc.add(const AuthLogoutRequested())).called(1);
  });

  testWidgets('AccountPage giáo viên hiển thị đúng danh sách mục công việc giáo viên', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _teacherSession));

    await tester.pumpWidget(wrap(const AccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('Cô Nguyễn Thị Mai'), findsOneWidget);
    expect(find.text('Chấm công'), findsOneWidget);
    expect(find.text('Lịch làm việc'), findsOneWidget);
    expect(find.text('Bảng công cần xác nhận'), findsOneWidget);
    expect(find.text('Phiếu lương'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Thông báo nội bộ'), 200);
    expect(find.text('Đơn nghỉ cá nhân'), findsOneWidget);
    expect(find.text('Thông báo nội bộ'), findsOneWidget);
    expect(find.text('Học phí'), findsNothing);
  });

  testWidgets('PrivacyPage hiển thị đầy đủ thông tin bảo mật trung thực', (tester) async {
    when(() => authBloc.state).thenReturn(const AuthState(status: AuthStatus.authenticated, session: _parentSession));

    await tester.pumpWidget(wrap(const PrivacyPage()));
    await tester.pumpAndSettle();

    expect(find.text('Quyền riêng tư'), findsOneWidget);
    expect(find.text('Dữ liệu lưu trên thiết bị'), findsOneWidget);
    expect(find.text('Dữ liệu nhạy cảm không lưu xuống đĩa'), findsOneWidget);
    expect(find.text('Kiểm soát quyền truy cập'), findsOneWidget);
  });
}
